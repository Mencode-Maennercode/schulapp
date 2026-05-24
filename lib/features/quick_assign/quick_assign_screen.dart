import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/german_strings.dart';
import '../../core/providers/school_provider.dart';
import '../../core/services/firestore_service.dart';
import '../../core/services/rtdb_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/confetti_overlay.dart';
import '../../core/widgets/points_badge.dart';
import '../../models/reward_action.dart';
import '../../models/class_group.dart';
import '../../models/point_transaction.dart';

class QuickAssignScreen extends ConsumerStatefulWidget {
  const QuickAssignScreen({super.key});

  @override
  ConsumerState<QuickAssignScreen> createState() => _QuickAssignScreenState();
}

class _QuickAssignScreenState extends ConsumerState<QuickAssignScreen> with TickerProviderStateMixin {
  RewardAction? _selectedAction;
  bool _showConfetti = false;
  String? _lastTransactionId;
  final _commentController = TextEditingController();
  final _searchController = TextEditingController();
  late TabController _tabController;
  String _searchQuery = '';
  bool _seedingInProgress = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  List<RewardAction> _filterActions(List<RewardAction> actions) {
    if (_searchQuery.isEmpty) return actions;
    
    return actions.where((action) {
      final label = action.label.toLowerCase();
      final query = _searchQuery;
      
      // Exact match or contains
      if (label.contains(query)) return true;
      
      // Fuzzy matching - check if all characters of query appear in order
      int queryIndex = 0;
      for (int i = 0; i < label.length && queryIndex < query.length; i++) {
        if (label[i] == query[queryIndex]) {
          queryIndex++;
        }
      }
      if (queryIndex == query.length) return true;
      
      // Word-based matching (e.g., "aufräumen" matches "müll aufräumen")
      final words = label.split(' ');
      for (final word in words) {
        if (word.startsWith(query) || word.contains(query)) return true;
      }
      
      return false;
    }).toList();
  }

  void _selectAction(RewardAction action) {
    setState(() => _selectedAction = action);
  }

  void _clearSelection() {
    setState(() {
      _selectedAction = null;
      _commentController.clear();
      _tabController.animateTo(0);
    });
  }

  Future<void> _showCommentAndAssign(ClassGroup classGroup) async {
    _commentController.clear();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _selectedAction!.isPositive ? Icons.star_rounded : Icons.warning_amber_rounded,
              color: _selectedAction!.isPositive ? AppColors.success : AppColors.error,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(_selectedAction!.label, overflow: TextOverflow.ellipsis)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Klasse ${classGroup.displayName} • ${_selectedAction!.points > 0 ? "+" : ""}${_selectedAction!.points} Punkte',
              style: TextStyle(
                color: _selectedAction!.isPositive ? AppColors.success : AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Kommentar (optional)', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            TextField(
              controller: _commentController,
              maxLines: 3,
              maxLength: 200,
              decoration: const InputDecoration(
                hintText: 'z.B. Hat anderen Kindern geholfen...',
                border: OutlineInputBorder(),
              ),
              autofocus: false,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _selectedAction!.isPositive ? AppColors.success : AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Punkte vergeben'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _assignPoints(classGroup, comment: _commentController.text.trim());
    }
  }

  Future<void> _assignPoints(ClassGroup classGroup, {String? comment}) async {
    if (_selectedAction == null) return;

    final schoolId = ref.read(currentSchoolIdProvider);
    final teacher = ref.read(currentTeacherProvider).valueOrNull;
    if (schoolId == null || teacher == null) return;

    final action = _selectedAction!;

    try {
      // Create transaction record in Firestore
      final transaction = PointTransaction(
        id: '',
        teacherId: teacher.id,
        teacherName: teacher.name,
        classId: classGroup.id,
        className: classGroup.displayName,
        actionId: action.id,
        actionLabel: action.label,
        points: action.points,
        timestamp: DateTime.now(),
        comment: comment,
      );

      final txId = await ref
          .read(firestoreServiceProvider)
          .addTransaction(schoolId, transaction);

      // Update RTDB leaderboard
      await ref.read(rtdbServiceProvider).addPoints(
            schoolId: schoolId,
            classId: classGroup.id,
            points: action.points,
            actionLabel: action.label,
            teacherName: teacher.name,
          );

      setState(() {
        _showConfetti = action.isPositive;
        _lastTransactionId = txId;
        _selectedAction = null;
      });

      // Reset confetti
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) setState(() => _showConfetti = false);
      });

      // Show undo snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${action.points > 0 ? "+" : ""}${action.points} ${S.points} für Klasse ${classGroup.displayName}',
            ),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: S.undo,
              onPressed: () => _undoTransaction(
                  schoolId, txId, classGroup.id, action.points),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(getFirebaseErrorMessage(e, isRegister: false))),
        );
      }
    }
  }

  Future<void> _undoTransaction(
      String schoolId, String txId, String classId, int points) async {
    try {
      await ref.read(firestoreServiceProvider).deleteTransaction(schoolId, txId);
      await ref.read(rtdbServiceProvider).removePoints(
            schoolId: schoolId,
            classId: classId,
            points: points,
          );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(activeRewardActionsProvider);
    final classes = ref.watch(activeClassesProvider);
    
    // Auto-seed defaults if no actions exist (guard against multiple calls)
    if (actions.isEmpty && !_seedingInProgress) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _seedDefaultsIfNeeded();
      });
    }

    return ConfettiOverlay(
      trigger: _showConfetti,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(context),
            ),
            if (_selectedAction == null)
              _buildActionGrid(actions)
            else
              _buildClassGrid(classes),
          ],
        ),
      ),
    );
  }

  Future<void> _seedDefaultsIfNeeded() async {
    if (_seedingInProgress) return;
    setState(() => _seedingInProgress = true);
    
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null) {
      setState(() => _seedingInProgress = false);
      return;
    }
    
    // Double-check directly from Firestore to avoid race conditions with stream
    final existingActions = await ref.read(firestoreServiceProvider).getRewardActions(schoolId);
    if (existingActions.isEmpty) {
      await ref.read(firestoreServiceProvider).seedDefaultRewardActions(schoolId);
    }
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 24,
        right: 24,
        bottom: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF97316), Color(0xFFFBBF24)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.quickAssign,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ).animate().fadeIn(duration: 400.ms),
                    const SizedBox(height: 4),
                    Text(
                      _selectedAction == null ? S.selectAction : S.selectClass,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                    ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                  ],
                ),
              ),
              if (_selectedAction != null)
                IconButton(
                  onPressed: _clearSelection,
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                  ),
                ).animate().fadeIn(duration: 300.ms).scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1, 1),
                    duration: 300.ms),
            ],
          ),
          if (_selectedAction != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${_selectedAction!.label} (${_selectedAction!.points > 0 ? "+" : ""}${_selectedAction!.points})',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.05, end: 0, duration: 300.ms),
          ],
        ],
      ),
    );
  }

  Widget _buildActionGrid(List<RewardAction> actions) {
    final positiveActions = _filterActions(actions.where((a) => a.isPositive).toList());
    final negativeActions = _filterActions(actions.where((a) => a.isNegative).toList());

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search field
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Aktion suchen...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
            ).animate().fadeIn(duration: 300.ms),
            const SizedBox(height: 16),
            // Tab bar
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: [
                  Tab(
                    icon: const Icon(Icons.star_rounded, size: 20),
                    text: 'Positive (${positiveActions.length})',
                  ),
                  Tab(
                    icon: const Icon(Icons.warning_amber_rounded, size: 20),
                    text: 'Negative (${negativeActions.length})',
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms),
            const SizedBox(height: 16),
            // Tab content
            SizedBox(
              height: MediaQuery.of(context).size.height - 300,
              child: TabBarView(
                controller: _tabController,
                children: [
                  SingleChildScrollView(
                    child: _buildActionButtonGrid(positiveActions, true),
                  ),
                  SingleChildScrollView(
                    child: _buildActionButtonGrid(negativeActions, false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtonGrid(List<RewardAction> actions, bool isPositive) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Better responsive logic for different screen sizes
        int crossAxisCount;
        double childAspectRatio;
        
        if (constraints.maxWidth > 1200) {
          crossAxisCount = 5;
          childAspectRatio = 1.4;
        } else if (constraints.maxWidth > 900) {
          crossAxisCount = 4;
          childAspectRatio = 1.5;
        } else if (constraints.maxWidth > 600) {
          crossAxisCount = 3;
          childAspectRatio = 1.6;
        } else {
          crossAxisCount = 2;
          childAspectRatio = 1.7;
        }
        
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return _ActionButton(
              action: action,
              isPositive: isPositive,
              index: index,
              onTap: () => _selectAction(action),
            );
          },
        );
      },
    );
  }

  Widget _buildClassGrid(List<ClassGroup> classes) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 160,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final classGroup = classes[index];
            return _ClassButton(
              classGroup: classGroup,
              index: index,
              onTap: () => _showCommentAndAssign(classGroup),
            );
          },
          childCount: classes.length,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final RewardAction action;
  final bool isPositive;
  final int index;
  final VoidCallback onTap;

  const _ActionButton({
    required this.action,
    required this.isPositive,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isPositive ? AppColors.success : AppColors.error;
    final bgColor = isPositive ? AppColors.successLight : AppColors.errorLight;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  action.label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
              PointsBadge(points: action.points, fontSize: 18),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms, delay: (index * 50).ms)
        .scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1, 1),
          duration: 300.ms,
          delay: (index * 50).ms,
          curve: Curves.easeOutBack,
        );
  }
}

class _ClassButton extends StatelessWidget {
  final ClassGroup classGroup;
  final int index;
  final VoidCallback onTap;

  const _ClassButton({
    required this.classGroup,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                classGroup.displayName,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Klasse',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms, delay: (index * 40).ms)
        .scale(
          begin: const Offset(0.85, 0.85),
          end: const Offset(1, 1),
          duration: 400.ms,
          delay: (index * 40).ms,
          curve: Curves.elasticOut,
        );
  }
}
