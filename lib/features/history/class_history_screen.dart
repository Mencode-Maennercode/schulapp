import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/school_provider.dart';
import '../../core/widgets/animated_card.dart';
import '../../core/widgets/points_badge.dart';
import '../../models/class_group.dart';
import '../../models/point_transaction.dart';

class ClassHistoryScreen extends ConsumerStatefulWidget {
  final ClassGroup classGroup;

  const ClassHistoryScreen({super.key, required this.classGroup});

  @override
  ConsumerState<ClassHistoryScreen> createState() => _ClassHistoryScreenState();
}

class _ClassHistoryScreenState extends ConsumerState<ClassHistoryScreen> {
  String _sortOrder = 'desc';

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(context)),
          history.when(
            data: (allTransactions) {
              final transactions = allTransactions
                  .where((t) => t.classId == widget.classGroup.id)
                  .toList();

              if (_sortOrder == 'asc') {
                transactions.sort((a, b) => a.timestamp.compareTo(b.timestamp));
              }

              if (transactions.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inbox_outlined, size: 64, color: AppColors.textTertiary),
                        const SizedBox(height: 12),
                        Text(
                          'Noch keine Einträge für Klasse ${widget.classGroup.displayName}',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppColors.textTertiary,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ).animate().fadeIn(),
                  ),
                );
              }

              // Running total
              int runningTotal = 0;
              final txWithTotal = transactions.map((t) {
                runningTotal += t.points;
                return (t, runningTotal);
              }).toList();

              return SliverPadding(
                padding: const EdgeInsets.only(bottom: 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final (tx, total) = txWithTotal[index];
                      return _ClassTransactionRow(
                        transaction: tx,
                        runningTotal: total,
                        index: index,
                      );
                    },
                    childCount: txWithTotal.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('Fehler: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final history = ref.watch(historyProvider);
    final totalPoints = history.valueOrNull
            ?.where((t) => t.classId == widget.classGroup.id)
            .fold<int>(0, (sum, t) => sum + t.points) ??
        0;
    final txCount = history.valueOrNull
            ?.where((t) => t.classId == widget.classGroup.id)
            .length ??
        0;

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 24,
        right: 24,
        bottom: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF06B6D4)],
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
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Klasse ${widget.classGroup.displayName}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ).animate().fadeIn(duration: 400.ms),
                    Text(
                      'Punkteverlauf',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                    ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() {
                  _sortOrder = _sortOrder == 'desc' ? 'asc' : 'desc';
                }),
                icon: Icon(
                  _sortOrder == 'desc'
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  color: Colors.white,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                ),
                tooltip: _sortOrder == 'desc' ? 'Neueste zuerst' : 'Älteste zuerst',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatChip(
                icon: Icons.stars_rounded,
                label: 'Gesamt',
                value: '${totalPoints > 0 ? "+" : ""}$totalPoints',
                color: totalPoints >= 0 ? AppColors.success : AppColors.error,
              ),
              const SizedBox(width: 12),
              _StatChip(
                icon: Icons.receipt_long_outlined,
                label: 'Aktionen',
                value: txCount.toString(),
                color: Colors.white,
              ),
            ],
          ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 10),
              ),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClassTransactionRow extends StatelessWidget {
  final PointTransaction transaction;
  final int runningTotal;
  final int index;

  const _ClassTransactionRow({
    required this.transaction,
    required this.runningTotal,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('dd.MM.yy HH:mm');
    final isPositive = transaction.isPositive;

    return AnimatedCard(
      animationIndex: index,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isPositive ? AppColors.successLight : AppColors.errorLight,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isPositive ? AppColors.success : AppColors.error,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Icon(
                    isPositive ? Icons.add_rounded : Icons.remove_rounded,
                    color: isPositive ? AppColors.success : AppColors.error,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        transaction.actionLabel,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    PointsBadge(points: transaction.points),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 12, color: AppColors.textTertiary),
                    const SizedBox(width: 3),
                    Text(
                      transaction.teacherName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      timeFormat.format(transaction.timestamp),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                            color: AppColors.textTertiary,
                          ),
                    ),
                  ],
                ),
                if (transaction.hasComment) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isPositive
                          ? AppColors.successLight.withOpacity(0.5)
                          : AppColors.errorLight.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 12,
                          color: isPositive ? AppColors.success : AppColors.error,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            transaction.comment!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Running total indicator
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'Stand: $runningTotal Pkt.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                            color: AppColors.textTertiary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
