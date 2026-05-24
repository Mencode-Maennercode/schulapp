import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/school.dart';
import '../../models/teacher.dart';
import '../../models/class_group.dart';
import '../../models/reward_action.dart';
import '../../models/point_transaction.dart';
import '../../models/leaderboard_entry.dart';
import '../services/firestore_service.dart';
import '../services/rtdb_service.dart';
import '../services/auth_service.dart';
import '../services/device_detection_service.dart';

// Persistent current school ID provider with device-specific persistence
class CurrentSchoolIdNotifier extends StateNotifier<String?> {
  static const _key = 'current_school_id';
  static const _mobileKey = 'current_school_id_mobile';
  static const _desktopKey = 'current_school_id_desktop';
  
  CurrentSchoolIdNotifier() : super(null) {
    _loadSchoolId();
  }
  
  Future<void> _loadSchoolId() async {
    final prefs = await SharedPreferences.getInstance();
    // Try device-specific keys first, then fallback to general key
    state = prefs.getString(_mobileKey) ?? 
            prefs.getString(_desktopKey) ?? 
            prefs.getString(_key);
  }
  
  Future<void> setSchoolId(String? schoolId, {DeviceType? deviceType}) async {
    final prefs = await SharedPreferences.getInstance();
    
    if (schoolId == null) {
      // Clear all school ID keys
      await prefs.remove(_key);
      await prefs.remove(_mobileKey);
      await prefs.remove(_desktopKey);
    } else {
      // Store based on device type
      if (deviceType == DeviceType.mobile) {
        await prefs.setString(_mobileKey, schoolId);
        // Clear desktop key to prevent cross-device login
        await prefs.remove(_desktopKey);
      } else if (deviceType == DeviceType.desktop) {
        // Desktop: Use session-only storage (don't persist)
        // Just keep in memory, will be cleared on app restart
        state = schoolId;
        return;
      } else {
        // Fallback to general storage
        await prefs.setString(_key, schoolId);
      }
    }
    state = schoolId;
  }
  
  Future<void> setSchoolIdForDevice(String? schoolId, DeviceType deviceType) async {
    await setSchoolId(schoolId, deviceType: deviceType);
  }
  
  Future<void> clearSchoolId() async {
    await setSchoolId(null);
  }
  
  Future<bool> hasPersistedSchoolId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_mobileKey) || 
           prefs.containsKey(_desktopKey) || 
           prefs.containsKey(_key);
  }
}

final currentSchoolIdProvider = StateNotifierProvider<CurrentSchoolIdNotifier, String?>((ref) {
  return CurrentSchoolIdNotifier();
});

// Provider for device-aware auth state checks
final shouldAutoLoginProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  final schoolId = ref.watch(currentSchoolIdProvider);
  final deviceType = ref.watch(deviceTypeProvider);
  
  // Auto-login only for mobile devices with existing auth and school ID
  if (deviceType != DeviceType.mobile) return false;
  
  return authState.valueOrNull != null && schoolId != null;
});

// Provider to check if user should be forced to login (desktop behavior)
final shouldForceLoginProvider = Provider<bool>((ref) {
  final deviceType = ref.watch(deviceTypeProvider);
  final authState = ref.watch(authStateProvider);
  
  // Desktop devices always require login
  if (deviceType == DeviceType.desktop) return true;
  
  // Mobile devices only require login if not authenticated
  return authState.valueOrNull == null;
});

// Current teacher profile
final currentTeacherProvider = StreamProvider<Teacher?>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  final authService = ref.watch(authServiceProvider);
  if (schoolId == null) return Stream.value(null);
  return authService.teacherStream(schoolId);
});

// Is current user admin?
final isAdminProvider = Provider<bool>((ref) {
  final teacher = ref.watch(currentTeacherProvider).valueOrNull;
  return teacher?.isAdmin ?? false;
});

// School config stream
final schoolConfigProvider = StreamProvider<School?>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value(null);
  return ref.watch(firestoreServiceProvider).schoolStream(schoolId);
});

// Teachers list stream
final teachersProvider = StreamProvider<List<Teacher>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).teachersStream(schoolId);
});

// Classes list stream
final classesProvider = StreamProvider<List<ClassGroup>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).classesStream(schoolId);
});

// Active classes only
final activeClassesProvider = Provider<List<ClassGroup>>((ref) {
  final classes = ref.watch(classesProvider).valueOrNull ?? [];
  return classes.where((c) => c.active).toList();
});

// Reward actions stream
final rewardActionsProvider = StreamProvider<List<RewardAction>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).rewardActionsStream(schoolId);
});

// Active, visible reward actions
final activeRewardActionsProvider = Provider<List<RewardAction>>((ref) {
  final actions = ref.watch(rewardActionsProvider).valueOrNull ?? [];
  return actions.where((a) => a.active && !a.hidden).toList();
});

// Leaderboard stream (from RTDB)
final leaderboardProvider = StreamProvider<List<LeaderboardEntry>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(rtdbServiceProvider).leaderboardStream(schoolId);
});

// History stream with filters
final historyFiltersProvider = StateProvider<HistoryFilters>((ref) {
  return HistoryFilters();
});

final historyProvider = StreamProvider<List<PointTransaction>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);

  final filters = ref.watch(historyFiltersProvider);
  return ref.watch(firestoreServiceProvider).historyStream(
    schoolId,
    teacherId: filters.teacherId,
    classId: filters.classId,
    actionId: filters.actionId,
    startDate: filters.startDate,
    endDate: filters.endDate,
  );
});

class HistoryFilters {
  final String? teacherId;
  final String? classId;
  final String? actionId;
  final DateTime? startDate;
  final DateTime? endDate;

  HistoryFilters({
    this.teacherId,
    this.classId,
    this.actionId,
    this.startDate,
    this.endDate,
  });

  HistoryFilters copyWith({
    String? teacherId,
    String? classId,
    String? actionId,
    DateTime? startDate,
    DateTime? endDate,
    bool clearTeacher = false,
    bool clearClass = false,
    bool clearAction = false,
    bool clearDates = false,
  }) {
    return HistoryFilters(
      teacherId: clearTeacher ? null : (teacherId ?? this.teacherId),
      classId: clearClass ? null : (classId ?? this.classId),
      actionId: clearAction ? null : (actionId ?? this.actionId),
      startDate: clearDates ? null : (startDate ?? this.startDate),
      endDate: clearDates ? null : (endDate ?? this.endDate),
    );
  }
}
