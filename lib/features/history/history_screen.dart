import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/german_strings.dart';
import '../../core/providers/school_provider.dart';
import '../../core/widgets/animated_card.dart';
import '../../core/widgets/points_badge.dart';
import '../../models/point_transaction.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyProvider);
    final teachers = ref.watch(teachersProvider).valueOrNull ?? [];
    final classes = ref.watch(classesProvider).valueOrNull ?? [];
    final filters = ref.watch(historyFiltersProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: _buildHeader(context),
          ),
          // Filters
          SliverToBoxAdapter(
            child: _buildFilterBar(context, filters, teachers, classes),
          ),
          // History list
          history.when(
            data: (transactions) {
              if (transactions.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.history_outlined,
                            size: 64, color: AppColors.textTertiary),
                        const SizedBox(height: 16),
                        Text(S.noEntries,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppColors.textTertiary)),
                      ],
                    ).animate().fadeIn(duration: 600.ms),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.only(bottom: 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return _TransactionRow(
                        transaction: transactions[index],
                        index: index,
                      );
                    },
                    childCount: transactions.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('${S.error}: $e')),
            ),
          ),
        ],
      ),
    );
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
          colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.historyTitle,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ).animate().fadeIn(duration: 400.ms),
                const SizedBox(height: 4),
                Text(
                  'Alle Punkteänderungen im Überblick',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
              ],
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _showFilters = !_showFilters),
            icon: Icon(
              _showFilters ? Icons.filter_list_off : Icons.filter_list,
              color: Colors.white,
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context, HistoryFilters filters,
      List teachers, List classes) {
    if (!_showFilters) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          // Teacher filter
          FilterChip(
            label: Text(filters.teacherId != null
                ? teachers
                    .firstWhere((t) => t.id == filters.teacherId,
                        orElse: () => teachers.first)
                    .name
                : S.allTeachers),
            selected: filters.teacherId != null,
            onSelected: (_) => _showTeacherPicker(teachers),
            avatar: const Icon(Icons.person_outline, size: 18),
          ),
          // Class filter
          FilterChip(
            label: Text(filters.classId != null
                ? classes
                    .firstWhere((c) => c.id == filters.classId,
                        orElse: () => classes.first)
                    .displayName
                : S.allClasses),
            selected: filters.classId != null,
            onSelected: (_) => _showClassPicker(classes),
            avatar: const Icon(Icons.school_outlined, size: 18),
          ),
          // Date filter
          FilterChip(
            label: Text(filters.startDate != null
                ? '${DateFormat('dd.MM').format(filters.startDate!)} - ${DateFormat('dd.MM').format(filters.endDate ?? DateTime.now())}'
                : S.filterByDate),
            selected: filters.startDate != null,
            onSelected: (_) => _showDatePicker(),
            avatar: const Icon(Icons.calendar_today_outlined, size: 18),
          ),
          // Clear all
          if (filters.teacherId != null ||
              filters.classId != null ||
              filters.startDate != null)
            ActionChip(
              label: const Text('Filter löschen'),
              avatar: const Icon(Icons.clear, size: 18),
              onPressed: () {
                ref.read(historyFiltersProvider.notifier).state = HistoryFilters();
              },
            ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0, duration: 300.ms);
  }

  void _showTeacherPicker(List teachers) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text(S.allTeachers),
            onTap: () {
              ref.read(historyFiltersProvider.notifier).state =
                  ref.read(historyFiltersProvider).copyWith(clearTeacher: true);
              Navigator.pop(context);
            },
          ),
          ...teachers.map((t) => ListTile(
                title: Text(t.name),
                subtitle: Text(t.email),
                onTap: () {
                  ref.read(historyFiltersProvider.notifier).state =
                      ref.read(historyFiltersProvider).copyWith(teacherId: t.id);
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    );
  }

  void _showClassPicker(List classes) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text(S.allClasses),
            onTap: () {
              ref.read(historyFiltersProvider.notifier).state =
                  ref.read(historyFiltersProvider).copyWith(clearClass: true);
              Navigator.pop(context);
            },
          ),
          ...classes.map((c) => ListTile(
                title: Text('Klasse ${c.displayName}'),
                onTap: () {
                  ref.read(historyFiltersProvider.notifier).state =
                      ref.read(historyFiltersProvider).copyWith(classId: c.id);
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    );
  }

  Future<void> _showDatePicker() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      locale: const Locale('de', 'DE'),
    );

    if (range != null) {
      ref.read(historyFiltersProvider.notifier).state =
          ref.read(historyFiltersProvider).copyWith(
                startDate: range.start,
                endDate: range.end,
              );
    }
  }
}

class _TransactionRow extends StatelessWidget {
  final PointTransaction transaction;
  final int index;

  const _TransactionRow({required this.transaction, required this.index});

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('dd.MM.yyyy HH:mm');
    final isPositive = transaction.isPositive;

    return AnimatedCard(
      animationIndex: index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isPositive ? AppColors.successLight : AppColors.errorLight,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    isPositive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                    color: isPositive ? AppColors.success : AppColors.error,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.actionLabel,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.school_outlined, size: 13, color: AppColors.textTertiary),
                        const SizedBox(width: 3),
                        Text(
                          'Klasse ${transaction.className}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.person_outline, size: 13, color: AppColors.textTertiary),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            transaction.teacherName,
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timeFormat.format(transaction.timestamp),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                    ),
                  ],
                ),
              ),
              PointsBadge(points: transaction.points),
            ],
          ),
          if (transaction.hasComment) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isPositive
                    ? AppColors.successLight.withOpacity(0.5)
                    : AppColors.errorLight.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isPositive
                      ? AppColors.success.withOpacity(0.2)
                      : AppColors.error.withOpacity(0.2),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 14,
                    color: isPositive ? AppColors.success : AppColors.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      transaction.comment!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
