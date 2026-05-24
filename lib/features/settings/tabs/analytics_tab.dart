import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/school_types.dart';
import '../../../core/providers/school_provider.dart';

class AnalyticsTab extends ConsumerWidget {
  const AnalyticsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final school = ref.watch(schoolConfigProvider).valueOrNull;

    final allowCustomPoints = school?.allowCustomPoints ?? true;
    final analyticsEnabled = school?.analyticsEnabled ?? false;
    final featureUnlocked = school?.analyticsFeatureUnlocked ?? false;
    final federalState = school?.federalState ?? '';

    final canJoin = !allowCustomPoints;
    final schoolYearEnd = federalState.isNotEmpty
        ? SchoolTypes.getSchoolYearEnd(federalState)
        : null;
    final schoolYearLabel = federalState.isNotEmpty
        ? SchoolTypes.getSchoolYearLabel(federalState)
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Info
          _buildInfoHeader(context, featureUnlocked),
          const SizedBox(height: 24),

          // Conditions Card
          _buildConditionsCard(context, allowCustomPoints, federalState, schoolYearEnd, schoolYearLabel),
          const SizedBox(height: 20),

          // Main Registration Card (grayed out or active)
          _buildRegistrationCard(
            context,
            ref,
            featureUnlocked: featureUnlocked,
            canJoin: canJoin,
            analyticsEnabled: analyticsEnabled,
            schoolYearEnd: schoolYearEnd,
            schoolYearLabel: schoolYearLabel,
          ),

          const SizedBox(height: 20),

          // DSGVO Info
          _buildDsgvoCard(context),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildInfoHeader(BuildContext context, bool featureUnlocked) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: featureUnlocked
              ? [const Color(0xFF3B82F6).withOpacity(0.12), const Color(0xFF06B6D4).withOpacity(0.08)]
              : [Colors.grey.withOpacity(0.08), Colors.grey.withOpacity(0.04)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: featureUnlocked
              ? const Color(0xFF3B82F6).withOpacity(0.3)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: featureUnlocked
                  ? const Color(0xFF3B82F6).withOpacity(0.15)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              featureUnlocked ? Icons.bar_chart_rounded : Icons.lock_outline_rounded,
              color: featureUnlocked ? const Color(0xFF3B82F6) : AppColors.textTertiary,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  featureUnlocked ? 'Überregionaler Schulvergleich' : 'Schulvergleich (demnächst)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: featureUnlocked ? AppColors.textPrimary : AppColors.textTertiary,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  featureUnlocked
                      ? 'Vergleiche anonymisiert Punktedaten über Schulen hinweg.'
                      : 'Dieses Feature wird bald freigeschaltet.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textTertiary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildConditionsCard(
    BuildContext context,
    bool allowCustomPoints,
    String federalState,
    DateTime? schoolYearEnd,
    String? schoolYearLabel,
  ) {
    final dateFormat = DateFormat('dd. MMMM yyyy', 'de_DE');

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Voraussetzungen für die Teilnahme',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 14),
            _buildConditionRow(
              context,
              met: federalState.isNotEmpty,
              label: 'Bundesland konfiguriert',
              detail: federalState.isNotEmpty
                  ? SchoolTypes.federalStates[federalState] ?? federalState
                  : 'Bitte in Schulkonfiguration eintragen',
            ),
            const Divider(height: 20),
            _buildConditionRow(
              context,
              met: !allowCustomPoints,
              label: 'Keine eigenen Punktarten',
              detail: allowCustomPoints
                  ? '⚠️ Solange eigene Punktarten erlaubt sind, ist ein Vergleich nicht möglich – die Punktwerte wären nicht vergleichbar.'
                  : 'Eigene Punktarten sind deaktiviert ✓',
              isWarning: allowCustomPoints,
            ),
            if (schoolYearEnd != null) ...[
              const Divider(height: 20),
              _buildConditionRow(
                context,
                met: true,
                label: 'Schuljahr $schoolYearLabel',
                detail: 'Vergleich läuft bis ${dateFormat.format(schoolYearEnd)}',
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 100.ms);
  }

  Widget _buildConditionRow(
    BuildContext context, {
    required bool met,
    required String label,
    required String detail,
    bool isWarning = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: met
                ? AppColors.success.withOpacity(0.15)
                : isWarning
                    ? AppColors.error.withOpacity(0.12)
                    : AppColors.textTertiary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            met ? Icons.check_rounded : (isWarning ? Icons.close_rounded : Icons.remove_rounded),
            size: 14,
            color: met ? AppColors.success : (isWarning ? AppColors.error : AppColors.textTertiary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: met ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isWarning && !met ? AppColors.error : AppColors.textTertiary,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegistrationCard(
    BuildContext context,
    WidgetRef ref, {
    required bool featureUnlocked,
    required bool canJoin,
    required bool analyticsEnabled,
    DateTime? schoolYearEnd,
    String? schoolYearLabel,
  }) {
    final isDisabled = !featureUnlocked || !canJoin;
    final dateFormat = DateFormat('dd.MM.yyyy', 'de_DE');

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: isDisabled ? 0.55 : 1.0,
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: analyticsEnabled
                ? AppColors.success.withOpacity(0.5)
                : isDisabled
                    ? AppColors.border
                    : const Color(0xFF3B82F6).withOpacity(0.4),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    analyticsEnabled ? Icons.check_circle_rounded : Icons.school_outlined,
                    color: analyticsEnabled
                        ? AppColors.success
                        : isDisabled
                            ? AppColors.textTertiary
                            : const Color(0xFF3B82F6),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      analyticsEnabled
                          ? 'Schule ist angemeldet'
                          : 'Schule zum Vergleich anmelden',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDisabled ? AppColors.textTertiary : AppColors.textPrimary,
                          ),
                    ),
                  ),
                  if (!featureUnlocked)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'Demnächst',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                analyticsEnabled
                    ? 'Ihre Schule nimmt am überregionalen Schulvergleich für das Schuljahr ${schoolYearLabel ?? ''} teil. Der Vergleich endet automatisch am ${schoolYearEnd != null ? dateFormat.format(schoolYearEnd) : "Schuljahresende"}.'
                    : 'Mit der Anmeldung nehmen Ihre anonymisierten Klassen-Punktedaten an bundesland- und schulformübergreifenden Vergleichen teil. Läuft für ein Schuljahr.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              if (!featureUnlocked) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, size: 16, color: AppColors.textTertiary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Diese Funktion wird vom System-Administrator freigeschaltet.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textTertiary,
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (featureUnlocked && !canJoin) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.error.withOpacity(0.2)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Solange eigene Punktarten erlaubt sind, ist eine Teilnahme nicht möglich. '
                          'Eigene Punktwerte machen schulübergreifende Vergleiche unbrauchbar. '
                          'Bitte deaktivieren Sie "Eigene Punktarten" im Mega-Admin.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 200.ms);
  }

  Widget _buildDsgvoCard(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shield_outlined, size: 18, color: AppColors.textTertiary),
                const SizedBox(width: 8),
                Text(
                  'Datenschutz-Hinweise',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...[
              '✓ Nur anonymisierte Punktzahlen werden geteilt',
              '✓ Keine Kommentare, Lehrernamen oder Schülerinfos',
              '✓ Schulname bleibt intern – nur Bundesland & Schulform werden genutzt',
              '✓ Vergleich endet automatisch zum Schuljahresende',
              '✓ Jederzeit abmeldbar über den Mega-Admin',
            ].map((text) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textTertiary,
                        ),
                  ),
                )),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 300.ms);
  }
}
