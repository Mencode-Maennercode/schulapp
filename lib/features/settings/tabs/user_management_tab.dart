import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/german_strings.dart';
import '../../../core/providers/school_provider.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/widgets/animated_card.dart';
import '../../../models/teacher.dart';
import '../../../models/class_group.dart';

class UserManagementTab extends ConsumerStatefulWidget {
  const UserManagementTab({super.key});

  @override
  ConsumerState<UserManagementTab> createState() => _UserManagementTabState();
}

class _UserManagementTabState extends ConsumerState<UserManagementTab> {
  bool _isValidEmail(String email) {
    if (email.isEmpty) return false;
    
    // Basic email validation regex
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );
    
    if (!emailRegex.hasMatch(email)) return false;
    
    // Additional validation checks
    final parts = email.split('@');
    if (parts.length != 2) return false;
    
    final localPart = parts[0];
    final domainPart = parts[1];
    
    // Local part should not start or end with dot
    if (localPart.startsWith('.') || localPart.endsWith('.')) return false;
    
    // Domain should have at least one dot
    if (!domainPart.contains('.')) return false;
    
    // No consecutive dots
    if (email.contains('..')) return false;
    
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final teachers = ref.watch(teachersProvider);
    final classes = ref.watch(classesProvider).valueOrNull ?? [];

    return teachers.when(
      data: (teacherList) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Add teacher button
          _buildAddTeacherButton(),
          const SizedBox(height: 16),
          // Teacher list
          ...teacherList.asMap().entries.map((entry) {
            final index = entry.key;
            final teacher = entry.value;
            return _TeacherCard(
              teacher: teacher,
              index: index,
              classes: classes,
              onToggleAdmin: () => _toggleAdmin(teacher),
              onEdit: () => _editTeacher(teacher),
              onDelete: () => _deleteTeacher(teacher),
            );
          }),
          const SizedBox(height: 100),
        ],
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('${S.error}: $e')),
    );
  }

  Widget _buildAddTeacherButton() {
    return Material(
      color: AppColors.primary.withOpacity(0.08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: _showAddTeacherDialog,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.2),
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_add_rounded, color: AppColors.primary),
              const SizedBox(width: 12),
              Text(
                S.addTeacher,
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

  void _showAddTeacherDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    List<String> selectedClassIds = [];
    bool makeAdmin = false;
    String? emailError;
    String? nameError;

    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final classes = ref.watch(classesProvider).valueOrNull ?? [];
          
          return AlertDialog(
            title: const Text(S.addTeacher),
            content: StatefulBuilder(
              builder: (context, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: S.teacherName,
                      prefixIcon: const Icon(Icons.person_outline),
                      errorText: nameError,
                    ),
                    onChanged: (value) {
                      setState(() {
                        if (value.trim().isEmpty) {
                          nameError = 'Name ist erforderlich';
                        } else {
                          nameError = null;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: S.email,
                      prefixIcon: const Icon(Icons.email_outlined),
                      helperText: S.whitelistInfo,
                      errorText: emailError,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (value) {
                      final trimmedValue = value.trim();
                      setState(() {
                        if (trimmedValue.isEmpty) {
                          emailError = null;
                        } else if (!_isValidEmail(trimmedValue)) {
                          emailError = 'Bitte geben Sie eine gültige E-Mail-Adresse ein';
                        } else {
                          emailError = null;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    value: makeAdmin,
                    onChanged: (value) {
                      setState(() {
                        makeAdmin = value ?? false;
                      });
                    },
                    title: const Text('Als Admin erstellen'),
                    subtitle: const Text('Admins haben volle Systemzugriff'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 16),
                  if (classes.isNotEmpty) ...[
                    const Text('Klassen zuweisen:', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: classes.map((ClassGroup classGroup) {
                        final isSelected = selectedClassIds.contains(classGroup.id);
                        return FilterChip(
                          label: Text(classGroup.displayName),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                selectedClassIds.add(classGroup.id);
                              } else {
                                selectedClassIds.remove(classGroup.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(S.cancel),
              ),
              ElevatedButton(
                onPressed: () async {
                  final email = emailController.text.trim().toLowerCase();
                  final name = nameController.text.trim();
                  
                  // Reset errors
                  setState(() {
                    emailError = null;
                    nameError = null;
                  });
                  
                  // Validate inputs
                  bool hasError = false;
                  
                  if (email.isEmpty) {
                    setState(() {
                      emailError = 'E-Mail ist erforderlich';
                    });
                    hasError = true;
                  } else if (!_isValidEmail(email)) {
                    setState(() {
                      emailError = 'Bitte geben Sie eine gültige E-Mail-Adresse ein';
                    });
                    hasError = true;
                  }
                  
                  if (name.isEmpty) {
                    setState(() {
                      nameError = 'Name ist erforderlich';
                    });
                    hasError = true;
                  }
                  
                  if (hasError) {
                    return;
                  }

                  final schoolId = ref.read(currentSchoolIdProvider);
                  if (schoolId == null) return;

                  // Check for duplicate email
                  final teachers = ref.read(teachersProvider).valueOrNull ?? [];
                  final emailExists = teachers.any((teacher) => teacher.email.toLowerCase() == email);
                  if (emailExists) {
                    setState(() {
                      emailError = 'Diese E-Mail-Adresse wird bereits verwendet';
                    });
                    return;
                  }

                  final currentTeacher =
                      ref.read(currentTeacherProvider).valueOrNull;

                  // Create teacher record
                  final teacher = Teacher(
                    id: '', // Will be set by Firestore
                    name: name,
                    email: email,
                    isAdmin: makeAdmin,
                    assignedClassIds: selectedClassIds,
                    createdAt: DateTime.now(),
                  );

                  try {
                    await ref.read(firestoreServiceProvider).addTeacher(schoolId, teacher);

                    // Add to whitelist
                    await ref.read(firestoreServiceProvider).addToWhitelist(
                          schoolId,
                          email,
                          currentTeacher?.name ?? 'Admin',
                        );

                    if (context.mounted) Navigator.pop(context);

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$name wurde erfolgreich hinzugefügt.'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Fehler beim Erstellen des Lehrers: $e'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  }
                },
                child: const Text(S.add),
              ),
            ],
          );
        },
      ),
    );
  }

  void _editTeacher(Teacher teacher) {
    final nameController = TextEditingController(text: teacher.name);
    List<String> selectedClassIds = List.from(teacher.assignedClassIds);

    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final classes = ref.watch(classesProvider).valueOrNull ?? [];
          
          return AlertDialog(
            title: const Text('Lehrkraft bearbeiten'),
            content: StatefulBuilder(
              builder: (context, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: S.teacherName,
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (classes.isNotEmpty) ...[
                    const Text('Klassen zuweisen:', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: classes.map((ClassGroup classGroup) {
                        final isSelected = selectedClassIds.contains(classGroup.id);
                        return FilterChip(
                          label: Text(classGroup.displayName),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                selectedClassIds.add(classGroup.id);
                              } else {
                                selectedClassIds.remove(classGroup.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(S.cancel),
              ),
              ElevatedButton(
                onPressed: () async {
                  final name = nameController.text.trim();
                  if (name.isEmpty) return;

                  final schoolId = ref.read(currentSchoolIdProvider);
                  if (schoolId == null) return;

                  await ref.read(firestoreServiceProvider).updateTeacher(
                    schoolId,
                    teacher.id,
                    {
                      'name': name,
                      'assignedClassIds': selectedClassIds,
                    },
                  );

                  if (context.mounted) Navigator.pop(context);

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Lehrkraft wurde aktualisiert.'),
                      ),
                    );
                  }
                },
                child: const Text('Speichern'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleAdmin(Teacher teacher) async {
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null) return;

    await ref.read(firestoreServiceProvider).updateTeacher(
      schoolId,
      teacher.id,
      {'isAdmin': !teacher.isAdmin},
    );
  }

  Future<void> _deleteTeacher(Teacher teacher) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lehrkraft entfernen'),
        content: Text(
            'Möchten Sie ${teacher.name} wirklich entfernen? Der Zugang wird gesperrt.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(S.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(S.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final schoolId = ref.read(currentSchoolIdProvider);
      if (schoolId == null) return;

      await ref.read(firestoreServiceProvider).deleteTeacher(schoolId, teacher.id);
      await ref
          .read(firestoreServiceProvider)
          .removeFromWhitelist(schoolId, teacher.email);
    }
  }
}

class _TeacherCard extends StatelessWidget {
  final Teacher teacher;
  final int index;
  final List<ClassGroup> classes;
  final VoidCallback onToggleAdmin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TeacherCard({
    required this.teacher,
    required this.index,
    required this.classes,
    required this.onToggleAdmin,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCard(
      animationIndex: index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: teacher.hasRegistered 
                    ? AppColors.accent.withOpacity(0.1)
                    : AppColors.primary.withOpacity(0.1),
                child: Text(
                  teacher.name.isNotEmpty ? teacher.name[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: teacher.hasRegistered ? AppColors.accent : AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          teacher.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: teacher.hasRegistered
                                ? AppColors.accent.withOpacity(0.1)
                                : AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            teacher.hasRegistered ? 'Registriert' : 'Nicht registriert',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: teacher.hasRegistered ? AppColors.accent : AppColors.error,
                            ),
                          ),
                        ),
                        if (teacher.isAdmin) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              S.admin,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      teacher.email,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit();
                      break;
                    case 'admin':
                      onToggleAdmin();
                      break;
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 20),
                        SizedBox(width: 8),
                        Text('Bearbeiten'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'admin',
                    child: Row(
                      children: [
                        Icon(
                          teacher.isAdmin
                              ? Icons.admin_panel_settings
                              : Icons.admin_panel_settings_outlined,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(teacher.isAdmin
                            ? 'Admin-Rechte entziehen'
                            : 'Zum Admin machen'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline,
                            size: 20, color: AppColors.error),
                        SizedBox(width: 8),
                        Text('Entfernen',
                            style: TextStyle(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (teacher.assignedClassIds.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: teacher.assignedClassIds.map((classId) {
                final classGroup = classes.where((c) => c.id == classId).firstOrNull;
                return Chip(
                  label: Text(
                    classGroup?.displayName ?? classId,
                    style: const TextStyle(fontSize: 12),
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
