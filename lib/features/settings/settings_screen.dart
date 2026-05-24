import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/german_strings.dart';
import '../../core/providers/school_provider.dart';
import '../profile/teacher_profile_screen.dart';
import 'tabs/school_config_tab.dart';
import 'tabs/user_management_tab.dart';
import 'tabs/class_management_tab.dart';
import 'tabs/reward_actions_tab.dart';
import 'tabs/analytics_tab.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final isAdmin = ref.read(isAdminProvider);
    _tabController = TabController(length: isAdmin ? 6 : 1, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isAdminProvider);

    // Non-admin users only see their profile
    if (!isAdmin) {
      return const TeacherProfileScreen();
    }

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(
            child: _buildHeader(context),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.person_outline, size: 20),
                    text: 'Mein Profil',
                  ),
                  Tab(
                    icon: Icon(Icons.school_outlined, size: 20),
                    text: S.schoolConfig,
                  ),
                  Tab(
                    icon: Icon(Icons.people_outline, size: 20),
                    text: S.userManagement,
                  ),
                  Tab(
                    icon: Icon(Icons.class_outlined, size: 20),
                    text: S.classManagement,
                  ),
                  Tab(
                    icon: Icon(Icons.stars_outlined, size: 20),
                    text: S.rewardActions,
                  ),
                  Tab(
                    icon: Icon(Icons.bar_chart_rounded, size: 20),
                    text: 'Schulvergleich',
                  ),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: const [
            TeacherProfileScreen(),
            SchoolConfigTab(),
            UserManagementTab(),
            ClassManagementTab(),
            RewardActionsTab(),
            AnalyticsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 24,
        right: 24,
        bottom: 16,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.settings,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 4),
          Text(
            'Schule konfigurieren und verwalten',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
          ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
        ],
      ),
    );
  }
}
