import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/german_strings.dart';
import '../../../core/providers/school_provider.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/widgets/animated_card.dart';
import '../../../core/widgets/points_badge.dart';
import '../../../models/reward_action.dart';

class RewardActionsTab extends ConsumerStatefulWidget {
  const RewardActionsTab({super.key});

  @override
  ConsumerState<RewardActionsTab> createState() => _RewardActionsTabState();
}

class _RewardActionsTabState extends ConsumerState<RewardActionsTab> {
  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(rewardActionsProvider);

    return actions.when(
      data: (actionList) {
        if (actionList.isEmpty) {
          return _buildEmptyState();
        }

        final positiveActions = actionList.where((a) => a.isPositive).toList();
        final negativeActions = actionList.where((a) => a.isNegative).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildAddActionButton(),
            const SizedBox(height: 20),

            
            // Positive actions
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Text(
                '✨ Positive Aktionen',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.success,
                    ),
              ),
            ).animate().fadeIn(duration: 300.ms),
            ...positiveActions.asMap().entries.map((entry) {
              return _ActionCard(
                action: entry.value,
                index: entry.key,
                onToggleActive: () => _toggleActive(entry.value),
                onToggleHidden: () => _toggleHidden(entry.value),
                onEdit: () => _showEditDialog(entry.value),
              );
            }),

            const SizedBox(height: 20),

            // Negative actions
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Text(
                '⚠️ Negative Aktionen',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.error,
                    ),
              ),
            ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
            ...negativeActions.asMap().entries.map((entry) {
              return _ActionCard(
                action: entry.value,
                index: entry.key + positiveActions.length,
                onToggleActive: () => _toggleActive(entry.value),
                onToggleHidden: () => _toggleHidden(entry.value),
                onEdit: () => _showEditDialog(entry.value),
              );
            }),
            const SizedBox(height: 100),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('${S.error}: $e')),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.stars_outlined, size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text(
            'Noch keine Aktionen konfiguriert',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 24),
          _buildAddActionButton(),
        ],
      ).animate().fadeIn(duration: 600.ms),
    );
  }

  Widget _buildAddActionButton() {
    return Material(
      color: AppColors.primary.withOpacity(0.08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _showEditDialog(null),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, color: AppColors.primary),
              const SizedBox(width: 12),
              Text(
                S.addAction,
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  void _showEditDialog(RewardAction? existing) {
    final labelController =
        TextEditingController(text: existing?.label ?? '');
    final pointsController =
        TextEditingController(text: existing?.points.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? S.addAction : 'Aktion bearbeiten'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: labelController,
              decoration: const InputDecoration(
                labelText: S.actionName,
                prefixIcon: Icon(Icons.label_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: pointsController,
              decoration: const InputDecoration(
                labelText: '${S.points} (positiv oder negativ)',
                hintText: 'z.B. 5 oder -3',
                prefixIcon: Icon(Icons.control_point),
              ),
              keyboardType: const TextInputType.numberWithOptions(signed: true),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(S.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final label = labelController.text.trim();
              final points = int.tryParse(pointsController.text.trim());
              if (label.isEmpty || points == null || points == 0) return;

              final schoolId = ref.read(currentSchoolIdProvider);
              if (schoolId == null) return;

              if (existing == null) {
                final action = RewardAction(
                  id: '',
                  label: label,
                  points: points,
                  icon: 'circle',
                  active: true,
                  hidden: false,
                  order: 99,
                );
                await ref
                    .read(firestoreServiceProvider)
                    .addRewardAction(schoolId, action);
              } else {
                await ref.read(firestoreServiceProvider).updateRewardAction(
                  schoolId,
                  existing.id,
                  {'label': label, 'points': points},
                );
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: Text(existing == null ? S.add : S.save),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleActive(RewardAction action) async {
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null) return;

    await ref.read(firestoreServiceProvider).updateRewardAction(
      schoolId,
      action.id,
      {'active': !action.active},
    );
  }

  Future<void> _toggleHidden(RewardAction action) async {
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null) return;

    await ref.read(firestoreServiceProvider).updateRewardAction(
      schoolId,
      action.id,
      {'hidden': !action.hidden},
    );
  }
}

class _ActionCard extends StatelessWidget {
  final RewardAction action;
  final int index;
  final VoidCallback onToggleActive;
  final VoidCallback onToggleHidden;
  final VoidCallback onEdit;

  const _ActionCard({
    required this.action,
    required this.index,
    required this.onToggleActive,
    required this.onToggleHidden,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final opacity = action.active ? 1.0 : 0.5;

    return Opacity(
      opacity: opacity,
      child: AnimatedCard(
        animationIndex: index,
        onTap: onEdit,
        child: Row(
          children: [
            // Points badge
            PointsBadge(points: action.points, fontSize: 16),
            const SizedBox(width: 14),
            // Label
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    action.label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (action.hidden)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.warningLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            S.hidden,
                            style: TextStyle(
                                fontSize: 10, color: AppColors.warning),
                          ),
                        ),
                      if (!action.active) ...[
                        if (action.hidden) const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.errorLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Deaktiviert',
                            style:
                                TextStyle(fontSize: 10, color: AppColors.error),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Toggle buttons
            IconButton(
              icon: Icon(
                action.hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: AppColors.textSecondary,
              ),
              onPressed: onToggleHidden,
              tooltip: action.hidden ? 'Einblenden' : 'Ausblenden',
            ),
            Switch(
              value: action.active,
              onChanged: (_) => onToggleActive(),
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
