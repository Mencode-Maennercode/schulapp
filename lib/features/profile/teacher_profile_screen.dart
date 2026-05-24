import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/german_strings.dart';
import '../../core/providers/school_provider.dart';
import '../../core/services/firestore_service.dart';
import '../../core/services/auth_service.dart';
import '../../models/class_group.dart';
import '../../models/teacher.dart';

class TeacherProfileScreen extends ConsumerStatefulWidget {
  const TeacherProfileScreen({super.key});

  @override
  ConsumerState<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends ConsumerState<TeacherProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  List<String> _selectedClassIds = [];
  bool _isSaving = false;
  bool _isSaved = false;
  bool _hasChanges = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teacherAsync = ref.watch(currentTeacherProvider);
    final classesAsync = ref.watch(classesProvider);

    return Scaffold(
      body: teacherAsync.when(
        data: (teacher) {
          if (teacher == null) {
            return const Center(child: Text('Kein Lehrerprofil gefunden'));
          }

          // Initialize controllers and selections if not already done
          if (_nameController.text.isEmpty) {
            _resetEditMode(teacher);
          } else {
            // Check for changes
            _hasChanges = _checkForChanges(teacher);
          }

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileCard(teacher),
                      const SizedBox(height: 24),
                      classesAsync.when(
                        data: (classes) => _buildClassAssignment(classes, teacher),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (_, __) => const SizedBox(),
                      ),
                      const SizedBox(height: 24),
                      _buildPasswordSection(),
                      const SizedBox(height: 24),
                      _buildSaveButton(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Fehler: $e')),
      ),
    );
  }

  Widget _buildProfileCard(teacher) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline, color: AppColors.primary),
              const SizedBox(width: 12),
              const Text(
                'Persönliche Informationen',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              prefixIcon: Icon(Icons.person),
            ),
            onChanged: (_) => setState(() => _hasChanges = _checkForChanges(teacher)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            enabled: false,
            decoration: const InputDecoration(
              labelText: 'E-Mail',
              prefixIcon: Icon(Icons.email),
              helperText: 'E-Mail kann nicht geändert werden',
            ),
          ),
          if (teacher.isAdmin) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.admin_panel_settings, color: AppColors.accent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Administrator',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildClassAssignment(List<ClassGroup> classes, Teacher teacher) {
    final activeClasses = classes.where((c) => c.active).toList();
    final inactiveClasses = classes.where((c) => !c.active).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.class_outlined, color: AppColors.primary),
              const SizedBox(width: 12),
              const Text(
                'Meine Klassen',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (activeClasses.isEmpty && inactiveClasses.isEmpty)
            const Text(
              'Keine Klassen verfügbar',
              style: TextStyle(color: AppColors.textSecondary),
            )
          else ...[
            if (activeClasses.isNotEmpty) ...[
              const Text(
                'Aktive Klassen',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: activeClasses.map((classGroup) {
                  final isSelected = _selectedClassIds.contains(classGroup.id);
                  return FilterChip(
                    label: Text(classGroup.displayName),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedClassIds.add(classGroup.id);
                        } else {
                          _selectedClassIds.remove(classGroup.id);
                        }
                        _hasChanges = _checkForChanges(teacher);
                      });
                    },
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    checkmarkColor: AppColors.primary,
                  );
                }).toList(),
              ),
            ],
            if (inactiveClasses.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Inaktive Klassen',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: inactiveClasses.map((classGroup) {
                  final isSelected = _selectedClassIds.contains(classGroup.id);
                  return FilterChip(
                    label: Text(classGroup.displayName),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedClassIds.add(classGroup.id);
                        } else {
                          _selectedClassIds.remove(classGroup.id);
                        }
                        _hasChanges = _checkForChanges(teacher);
                      });
                    },
                    selectedColor: AppColors.textSecondary.withOpacity(0.2),
                    checkmarkColor: AppColors.textSecondary,
                    disabledColor: AppColors.surface,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.textSecondary : AppColors.textTertiary,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Text(
                'Hinweis: Inaktive Klassen können nicht für Punktevergaben verwendet werden',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
          const SizedBox(height: 12),
          Text(
            'Wählen Sie die Klassen aus, die Sie betreuen. Sie können auch inaktive Klassen auswählen.',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 100.ms);
  }

  Widget _buildPasswordSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lock_outline, color: AppColors.primary),
              const SizedBox(width: 12),
              const Text(
                'Sicherheit',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.key),
            title: const Text('Passwort ändern'),
            subtitle: const Text('Setzen Sie ein neues Passwort'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _changePassword,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 200.ms);
  }

  Widget _buildSaveButton() {
    return Center(
      child: ElevatedButton.icon(
        onPressed: _hasChanges && !_isSaving ? _saveProfile : null,
        icon: _isSaving 
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Icon(_isSaved ? Icons.check_circle : Icons.save_rounded),
        label: Text(_isSaved ? 'Gespeichert' : 'Speichern'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _isSaved ? AppColors.success : AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);

    try {
      final schoolId = ref.read(currentSchoolIdProvider);
      final teacher = ref.read(currentTeacherProvider).valueOrNull;
      if (schoolId == null || teacher == null) return;

      // Validate name
      final name = _nameController.text.trim();
      if (name.isEmpty) {
        setState(() => _isSaving = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Name darf nicht leer sein'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }

      // Check if class assignments changed
      final classesChanged = !_listsEqual(teacher.assignedClassIds, _selectedClassIds);
      final nameChanged = teacher.name != name;

      if (!classesChanged && !nameChanged) {
        setState(() {
          _isSaving = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Keine Änderungen gespeichert')),
          );
        }
        return;
      }

      final updates = <String, dynamic>{
        'name': name,
        'assignedClassIds': _selectedClassIds,
      };

      await ref.read(firestoreServiceProvider).updateTeacher(
            schoolId,
            teacher.id,
            updates,
          );

      // Also update Firebase Auth display name
      await ref.read(authServiceProvider).currentUser?.updateDisplayName(name);

      setState(() {
        _isSaved = true;
        _isSaving = false;
        _hasChanges = false;
      });

      // Reset saved state after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => _isSaved = false);
        }
      });

      if (mounted) {
        String message = 'Profil erfolgreich aktualisiert';
        if (classesChanged) {
          final classCount = _selectedClassIds.length;
          message = 'Profil und $classCount Klassenzuweisung(en) aktualisiert';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Speichern: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _resetEditMode(Teacher teacher) {
    _nameController.text = teacher.name;
    _emailController.text = teacher.email;
    _selectedClassIds = List.from(teacher.assignedClassIds);
  }

  bool _checkForChanges(Teacher teacher) {
    final nameChanged = teacher.name != _nameController.text.trim();
    final classesChanged = !_listsEqual(teacher.assignedClassIds, _selectedClassIds);
    return nameChanged || classesChanged;
  }

  bool _listsEqual<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<void> _changePassword() async {
    final teacher = ref.read(currentTeacherProvider).valueOrNull;
    if (teacher == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Passwort zurücksetzen'),
        content: Text(
          'Wir senden Ihnen eine E-Mail an ${teacher.email} mit einem Link zum Zurücksetzen Ihres Passworts.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(S.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('E-Mail senden'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(authServiceProvider).resetPassword(teacher.email);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Passwort-Reset-E-Mail wurde gesendet'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Fehler: $e')),
          );
        }
      }
    }
  }
}
