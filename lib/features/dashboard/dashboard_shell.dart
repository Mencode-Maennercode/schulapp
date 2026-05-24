import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/german_strings.dart';
import '../../core/providers/school_provider.dart';
import '../../core/services/device_detection_service.dart';
import '../../core/services/auth_service.dart';

class DashboardShell extends ConsumerWidget {
  final Widget child;

  const DashboardShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/assign')) return 0;
    if (location.startsWith('/dashboard')) return 1;
    if (location.startsWith('/history')) return 2;
    if (location.startsWith('/settings')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider);
    final currentIndex = _currentIndex(context);
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 900;

    if (isWide) {
      return _buildWideLayout(context, ref, isAdmin, currentIndex);
    }
    return _buildNarrowLayout(context, ref, isAdmin, currentIndex);
  }

  Widget _buildWideLayout(
      BuildContext context, WidgetRef ref, bool isAdmin, int currentIndex) {
    return Scaffold(
      body: Row(
        children: [
          // Side rail
          _buildSideRail(context, ref, isAdmin, currentIndex),
          // Content
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildSideRail(
      BuildContext context, WidgetRef ref, bool isAdmin, int currentIndex) {
    final school = ref.watch(schoolConfigProvider).valueOrNull;

    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          right: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          // School branding
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    school?.name ?? S.appName,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Nav items
          _buildNavItem(context, 0, currentIndex, Icons.add_circle_rounded,
              S.quickAssign, '/assign'),
          _buildNavItem(context, 1, currentIndex, Icons.leaderboard_rounded,
              S.leaderboard, '/dashboard'),
          _buildNavItem(context, 2, currentIndex, Icons.history_rounded,
              S.history, '/history'),
          if (isAdmin)
            _buildNavItem(context, 3, currentIndex, Icons.settings_rounded,
                S.settings, '/settings'),
          const Spacer(),
          // Logout
          Padding(
            padding: const EdgeInsets.all(16),
            child: ListTile(
              leading: const Icon(Icons.logout_rounded, size: 22),
              title: Text(S.logout, style: Theme.of(context).textTheme.bodyMedium),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onTap: () => _handleLogout(context, ref),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.05, end: 0, duration: 300.ms);
  }

  Widget _buildNavItem(BuildContext context, int index, int currentIndex,
      IconData icon, String label, String route) {
    final isSelected = index == currentIndex;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: isSelected
            ? AppColors.primary.withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.go(route),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? AppColors.primary : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNarrowLayout(
      BuildContext context, WidgetRef ref, bool isAdmin, int currentIndex) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) {
            switch (index) {
              case 0:
                context.go('/assign');
                break;
              case 1:
                context.go('/dashboard');
                break;
              case 2:
                context.go('/history');
                break;
              case 3:
                context.go('/settings');
                break;
            }
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          indicatorColor: AppColors.primary.withOpacity(0.15),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle_rounded),
              label: 'Punkte',
            ),
            const NavigationDestination(
              icon: Icon(Icons.leaderboard_outlined),
              selectedIcon: Icon(Icons.leaderboard_rounded),
              label: 'Bestenliste',
            ),
            const NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'Verlauf',
            ),
            if (isAdmin)
              const NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'Einstellungen',
              ),
          ],
        ),
      ),
    );
  }

  void _handleLogout(BuildContext context, WidgetRef ref) async {
    final deviceType = DeviceDetectionService.getDeviceTypeFromContext(context);
    final isMobile = deviceType == DeviceType.mobile;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abmelden'),
        content: Text(
          isMobile 
            ? 'Möchten Sie sich wirklich abmelden? Sie müssen sich beim nächsten Mal erneut anmelden.'
            : 'Möchten Sie sich wirklich abmelden?'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(S.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(S.logout),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Sign out from Firebase Auth
        await ref.read(authServiceProvider).signOut();
        
        // Clear school ID with device-specific logic
        await ref.read(currentSchoolIdProvider.notifier).setSchoolIdForDevice(null, deviceType);
        
        if (context.mounted) {
          context.go('/login');
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Fehler beim Abmelden: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}
