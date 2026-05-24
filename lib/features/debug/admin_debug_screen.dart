import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/school_provider.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/firestore_service.dart';
import '../../models/teacher.dart';

class AdminDebugScreen extends ConsumerWidget {
  const AdminDebugScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schoolId = ref.watch(currentSchoolIdProvider);
    final currentTeacher = ref.watch(currentTeacherProvider).valueOrNull;
    final isAdmin = ref.watch(isAdminProvider);
    final authState = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Debug Info'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('School ID: ${schoolId ?? "null"}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Auth State UID: ${authState?.uid ?? "null"}'),
            const SizedBox(height: 8),
            Text('Auth Email: ${authState?.email ?? "null"}'),
            const SizedBox(height: 16),
            Text('Is Admin (Provider): $isAdmin', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Teacher Name: ${currentTeacher?.name ?? "null"}'),
            const SizedBox(height: 8),
            Text('Teacher Email: ${currentTeacher?.email ?? "null"}'),
            const SizedBox(height: 8),
            Text('Teacher isAdmin: ${currentTeacher?.isAdmin ?? "null"}'),
            const SizedBox(height: 8),
            Text('Teacher ID: ${currentTeacher?.id ?? "null"}'),
            const SizedBox(height: 8),
            Text('Has Registered: ${currentTeacher?.hasRegistered ?? "null"}'),
            const SizedBox(height: 24),
            if (currentTeacher != null && !currentTeacher.isAdmin) ...[
              ElevatedButton(
                onPressed: () => _makeAdmin(context, ref, currentTeacher),
                child: const Text('Make Me Admin (DEBUG)'),
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _makeAdmin(BuildContext context, WidgetRef ref, Teacher teacher) async {
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null) return;

    try {
      await ref.read(firestoreServiceProvider).updateTeacher(
        schoolId,
        teacher.id,
        {'isAdmin': true},
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Admin rights granted!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
