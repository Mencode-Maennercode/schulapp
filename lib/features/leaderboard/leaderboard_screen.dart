import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'dart:html' as html;
import '../../core/theme/app_colors.dart';
import '../../core/constants/german_strings.dart';
import '../../core/providers/school_provider.dart';
import '../../core/config/app_config.dart';
import '../../core/widgets/animated_card.dart';
import '../../core/widgets/points_badge.dart';
import '../../models/leaderboard_entry.dart';
import '../../models/class_group.dart';
import '../history/class_history_screen.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final school = ref.watch(schoolConfigProvider).valueOrNull;
    final schoolId = ref.watch(currentSchoolIdProvider);
    final classesAsync = ref.watch(classesProvider);
    
    // Debug output for school ID
    print('LeaderboardScreen - School ID: $schoolId');
    print('LeaderboardScreen - School Name: ${school?.name}');

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: _buildHeader(context, school?.name ?? S.appName, schoolId),
          ),
          // Leaderboard content
          classesAsync.when(
            data: (classes) {
              final activeClasses = classes.where((c) => c.active).toList();
              
              if (activeClasses.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.emoji_events_outlined,
                              size: 64, color: AppColors.primary),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Keine Klassen vorhanden',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Legen Sie zuerst Klassen an, um die Bestenliste zu nutzen.',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ).animate().fadeIn(duration: 600.ms),
                  ),
                );
              }

              // Watch leaderboard only after we have classes
              final leaderboard = ref.watch(leaderboardProvider);
              
              return leaderboard.when(
                data: (rtdbEntries) {
                  // Merge RTDB entries with all classes from Firestore
                  final allEntries = <LeaderboardEntry>[];
                  
                  for (final classGroup in activeClasses) {
                    final existingEntry = rtdbEntries.firstWhere(
                      (e) => e.classId == classGroup.id,
                      orElse: () => LeaderboardEntry(
                        classId: classGroup.id,
                        name: classGroup.displayName,
                        totalPoints: 0,
                        lastAction: '',
                        lastPoints: 0,
                        lastTeacher: '',
                        lastTimestamp: 0,
                      ),
                    );
                    allEntries.add(existingEntry);
                  }
                  
                  // Sort by points descending
                  allEntries.sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
                  
                  return SliverPadding(
                    padding: const EdgeInsets.only(bottom: 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final entry = allEntries[index];
                          final classGroup = activeClasses.firstWhere(
                            (c) => c.id == entry.classId,
                            orElse: () => activeClasses.first,
                          );
                          return _LeaderboardRow(
                            entry: entry,
                            rank: index + 1,
                            index: index,
                            isTop: index < 3,
                            classGroup: classGroup,
                          );
                        },
                        childCount: allEntries.length,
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

  Widget _buildHeader(BuildContext context, String schoolName, String? schoolId) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 24,
        right: 24,
        bottom: 24,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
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
                      schoolName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                    ).animate().fadeIn(duration: 400.ms),
                    const SizedBox(height: 4),
                    Text(
                      S.leaderboardTitle,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(
                        begin: -0.05, end: 0, duration: 400.ms, delay: 100.ms),
                    const SizedBox(height: 4),
                    Text(
                      S.schoolCompetition,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.7),
                          ),
                    ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                  ],
                ),
              ),
              // Public view button
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: IconButton(
                  onPressed: () {
                    // Get school ID from provider - this should always be available in dashboard
                    String? effectiveSchoolId = schoolId;
                    
                    // Debug output
                    print('Current school ID from provider: $effectiveSchoolId');
                    
                    if (effectiveSchoolId == null || effectiveSchoolId.isEmpty) {
                      print('School ID is null or empty, showing error');
                      // Show error message
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Keine Schul-ID verfügbar. Bitte melden Sie sich erneut an.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    
                    // Get current URL and extract base URL
                    final currentUrl = html.window.location.href;
                    final uri = Uri.parse(currentUrl);
                    final scheme = uri.scheme;
                    final host = uri.host;
                    final port = uri.port;
                    
                    final publicViewUrl = AppConfig.getPublicLeaderboardUrl(host, scheme, effectiveSchoolId);
                    
                    print('Opening public view with school ID: $effectiveSchoolId');
                    print('Public view URL: $publicViewUrl');
                    
                    // Open in new tab
                    html.window.open(publicViewUrl, '_blank');
                  },
                  icon: const Icon(
                    Icons.public,
                    color: Colors.white,
                    size: 20,
                  ),
                  tooltip: 'Öffentliche Ansicht öffnen',
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
            ],
          ),
        ],
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final int index;
  final bool isTop;
  final ClassGroup? classGroup;

  const _LeaderboardRow({
    required this.entry,
    required this.rank,
    required this.index,
    required this.isTop,
    this.classGroup,
  });

  Color get _rankColor {
    switch (rank) {
      case 1:
        return AppColors.gold;
      case 2:
        return AppColors.silver;
      case 3:
        return AppColors.bronze;
      default:
        return AppColors.textTertiary;
    }
  }

  IconData get _rankIcon {
    if (rank <= 3) return Icons.emoji_events_rounded;
    return Icons.circle;
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('dd.MM.yyyy HH:mm');

    return AnimatedCard(
      animationIndex: index,
      gradient: isTop
          ? LinearGradient(
              colors: [
                _rankColor.withOpacity(0.08),
                _rankColor.withOpacity(0.02),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            )
          : null,
      onTap: classGroup != null
          ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ClassHistoryScreen(classGroup: classGroup!),
                ),
              )
          : null,
      child: Row(
        children: [
          // Rank badge
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _rankColor.withOpacity(isTop ? 0.2 : 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isTop
                  ? Icon(_rankIcon, color: _rankColor, size: 24)
                  : Text(
                      '$rank',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 16),
          // Class info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Klasse ${entry.name}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: isTop ? 18 : 16,
                      ),
                ),
                if (entry.lastAction.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${entry.lastAction} • ${entry.lastTeacher}',
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (entry.lastTimestamp > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      timeFormat.format(entry.lastActionTime),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          // Points
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.totalPoints}',
                style: TextStyle(
                  fontSize: isTop ? 28 : 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              Text(
                S.points,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
