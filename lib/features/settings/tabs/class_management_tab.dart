import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/german_strings.dart';
import '../../../core/providers/school_provider.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/rtdb_service.dart';
import '../../../core/widgets/animated_card.dart';
import '../../../models/class_group.dart';

class ClassManagementTab extends ConsumerStatefulWidget {
  const ClassManagementTab({super.key});

  @override
  ConsumerState<ClassManagementTab> createState() => _ClassManagementTabState();
}

class _ClassManagementTabState extends ConsumerState<ClassManagementTab> {
  @override
  Widget build(BuildContext context) {
    final classes = ref.watch(classesProvider);

    return classes.when(
      data: (classList) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAddClassButton(),
          const SizedBox(height: 16),
          ...classList.asMap().entries.map((entry) {
            return _ClassCard(
              classGroup: entry.value,
              index: entry.key,
              onToggleActive: () => _toggleActive(entry.value),
              onEdit: () => _showEditDialog(entry.value),
              onDelete: () => _deleteClass(entry.value),
            );
          }),
          const SizedBox(height: 100),
        ],
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('${S.error}: $e')),
    );
  }

  Widget _buildAddClassButton() {
    return Material(
      color: AppColors.primary.withOpacity(0.08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: _showAddClassDialog,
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
                S.addClass,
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

  void _showAddClassDialog() {
    _showClassDialog(null);
  }

  void _showEditDialog(ClassGroup classGroup) {
    _showClassDialog(classGroup);
  }

  void _showClassDialog(ClassGroup? existing) {
    if (existing != null) {
      _showEditSingleClassDialog(existing);
    } else {
      _showBulkClassCreationDialog();
    }
  }

  void _showEditSingleClassDialog(ClassGroup existing) {
    final gradeController = TextEditingController(text: existing.grade.toString());
    final suffixController = TextEditingController(text: existing.suffix);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Klasse bearbeiten'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: gradeController,
              decoration: const InputDecoration(
                labelText: S.grade,
                hintText: '1-13',
                prefixIcon: Icon(Icons.numbers),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: suffixController,
              decoration: const InputDecoration(
                labelText: '${S.suffix} (optional)',
                hintText: 'z.B. A, B, C',
                prefixIcon: Icon(Icons.abc),
              ),
              textCapitalization: TextCapitalization.characters,
              maxLength: 2,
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
              final grade = int.tryParse(gradeController.text.trim());
              if (grade == null || grade < 1 || grade > 13) return;

              final suffix = suffixController.text.trim().toUpperCase();
              final name = '$grade$suffix';
              final schoolId = ref.read(currentSchoolIdProvider);
              if (schoolId == null) return;

              await ref.read(firestoreServiceProvider).updateClass(
                schoolId,
                existing.id,
                {'name': name, 'grade': grade, 'suffix': suffix},
              );

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text(S.save),
          ),
        ],
      ),
    );
  }

  void _showBulkClassCreationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _BulkClassCreationDialog(
        onCreateClasses: (classes) async {
          final schoolId = ref.read(currentSchoolIdProvider);
          if (schoolId == null) {
            throw Exception('Schul-ID nicht gefunden');
          }

          int createdCount = 0;
          for (final classData in classes) {
            try {
              final classGroup = ClassGroup(
                id: '',
                name: classData['name'],
                grade: classData['grade'],
                suffix: classData['suffix'],
                active: true,
                createdAt: DateTime.now(),
              );
              
              final classId = await ref
                  .read(firestoreServiceProvider)
                  .addClass(schoolId, classGroup);

              await ref
                  .read(rtdbServiceProvider)
                  .initClassOnLeaderboard(schoolId, classId, classData['name']);
              
              createdCount++;
            } catch (e) {
              // Log error but continue with other classes
              print('Fehler beim Erstellen von Klasse ${classData['name']}: $e');
              throw Exception('Fehler beim Erstellen von Klasse ${classData['name']}: $e');
            }
          }
          
          if (createdCount != classes.length) {
            throw Exception('Nicht alle Klassen konnten erstellt werden ($createdCount/${classes.length})');
          }
        },
        onClassesCreated: () {
          // Refresh the classes list after successful creation
          ref.invalidate(classesProvider);
        },
      ),
    );
  }

  Future<void> _toggleActive(ClassGroup classGroup) async {
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null) return;

    await ref.read(firestoreServiceProvider).updateClass(
      schoolId,
      classGroup.id,
      {'active': !classGroup.active},
    );
  }

  Future<void> _deleteClass(ClassGroup classGroup) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Klasse löschen'),
        content: Text(
            'Möchten Sie Klasse ${classGroup.displayName} wirklich löschen? Alle zugehörigen Daten gehen verloren.'),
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

      await ref.read(firestoreServiceProvider).deleteClass(schoolId, classGroup.id);
      await ref
          .read(rtdbServiceProvider)
          .removeClassFromLeaderboard(schoolId, classGroup.id);
    }
  }
}

class _ClassCard extends StatelessWidget {
  final ClassGroup classGroup;
  final int index;
  final VoidCallback onToggleActive;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ClassCard({
    required this.classGroup,
    required this.index,
    required this.onToggleActive,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCard(
      animationIndex: index,
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: classGroup.active
                  ? AppColors.primaryGradient
                  : null,
              color: classGroup.active ? null : AppColors.inputFill,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                classGroup.displayName,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: classGroup.active ? Colors.white : AppColors.textTertiary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Klasse ${classGroup.displayName}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: classGroup.active
                            ? AppColors.success
                            : AppColors.textTertiary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      classGroup.active ? S.active : S.inactive,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Switch(
            value: classGroup.active,
            onChanged: (_) => onToggleActive(),
            activeColor: AppColors.primary,
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: onEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                size: 20, color: AppColors.error),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _BulkClassCreationDialog extends StatefulWidget {
  final Future<void> Function(List<Map<String, dynamic>>) onCreateClasses;
  final VoidCallback? onClassesCreated;

  const _BulkClassCreationDialog({
    required this.onCreateClasses,
    this.onClassesCreated,
  });

  @override
  State<_BulkClassCreationDialog> createState() => _BulkClassCreationDialogState();
}

class _BulkClassCreationDialogState extends State<_BulkClassCreationDialog> {
  int _startGrade = 1;
  int _endGrade = 4;
  String _suffixes = 'A,B,C';
  bool _isCreating = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Klassen anlegen'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Erstellen Sie mehrere Klassen auf einmal',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _startGrade,
                    decoration: const InputDecoration(
                      labelText: 'Von Klasse',
                      prefixIcon: Icon(Icons.arrow_downward),
                    ),
                    items: List.generate(13, (i) => i + 1)
                        .map((grade) => DropdownMenuItem(
                              value: grade,
                              child: Text('$grade'),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _startGrade = value;
                          if (_endGrade < _startGrade) _endGrade = _startGrade;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _endGrade,
                    decoration: const InputDecoration(
                      labelText: 'Bis Klasse',
                      prefixIcon: Icon(Icons.arrow_upward),
                    ),
                    items: List.generate(13, (i) => i + 1)
                        .where((grade) => grade >= _startGrade)
                        .map((grade) => DropdownMenuItem(
                              value: grade,
                              child: Text('$grade'),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _endGrade = value);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Klassensuffixe (durch Komma getrennt)',
                hintText: 'z.B. A,B,C oder leer lassen',
                prefixIcon: Icon(Icons.abc),
                helperText: 'Leer lassen für Klassen ohne Suffix (1, 2, 3...)',
              ),
              textCapitalization: TextCapitalization.characters,
              onChanged: (value) => setState(() => _suffixes = value),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.preview, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Vorschau',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _getPreviewClasses()
                        .map((className) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                className,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_getPreviewClasses().length} Klassen werden erstellt',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              'Schnellauswahl',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickPresetButton(
                  label: 'Grundschule (1-4)',
                  icon: Icons.school,
                  onTap: () => setState(() {
                    _startGrade = 1;
                    _endGrade = 4;
                    _suffixes = 'A,B,C';
                  }),
                ),
                _QuickPresetButton(
                  label: 'Grundschule (1-6)',
                  icon: Icons.school,
                  onTap: () => setState(() {
                    _startGrade = 1;
                    _endGrade = 6;
                    _suffixes = 'A,B,C';
                  }),
                ),
                _QuickPresetButton(
                  label: 'Gymnasium (5-12)',
                  icon: Icons.account_balance,
                  onTap: () => setState(() {
                    _startGrade = 5;
                    _endGrade = 12;
                    _suffixes = 'A,B,C';
                  }),
                ),
                _QuickPresetButton(
                  label: 'Gymnasium (5-13)',
                  icon: Icons.account_balance,
                  onTap: () => setState(() {
                    _startGrade = 5;
                    _endGrade = 13;
                    _suffixes = 'A,B,C';
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isCreating ? null : () => Navigator.pop(context),
          child: const Text(S.cancel),
        ),
        ElevatedButton(
          onPressed: _isCreating || _getPreviewClasses().isEmpty
              ? null
              : () async {
                  setState(() => _isCreating = true);
                  try {
                    final classes = _getClassesToCreate();
                    if (classes.isEmpty) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Keine gültigen Klassen zum Erstellen'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                      return;
                    }
                    
                    await widget.onCreateClasses(classes);
                    
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${classes.length} Klassen erfolgreich erstellt'),
                          backgroundColor: AppColors.success,
                          action: SnackBarAction(
                            label: 'OK',
                            textColor: Colors.white,
                            onPressed: () {},
                          ),
                        ),
                      );
                      
                      // Call the callback to refresh the classes list
                      widget.onClassesCreated?.call();
                      
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Fehler beim Erstellen der Klassen: $e'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => _isCreating = false);
                  }
                },
          child: _isCreating
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Klassen erstellen'),
        ),
      ],
    );
  }

  List<String> _getPreviewClasses() {
    final classes = <String>[];
    final suffixList = _suffixes.trim().isEmpty
        ? ['']
        : _suffixes.split(',').map((s) => s.trim().toUpperCase()).where((s) => s.isNotEmpty).toList();

    // Apply same validation as _getClassesToCreate
    if (_startGrade < 1 || _startGrade > 13 || _endGrade < 1 || _endGrade > 13) {
      return [];
    }
    
    if (_startGrade > _endGrade) {
      return [];
    }

    for (int grade = _startGrade; grade <= _endGrade; grade++) {
      if (suffixList.isEmpty || (suffixList.length == 1 && suffixList[0].isEmpty)) {
        classes.add('$grade');
      } else {
        for (final suffix in suffixList) {
          if (suffix.length <= 2) { // Validate suffix length
            classes.add('$grade$suffix');
          }
        }
      }
    }
    return classes;
  }

  List<Map<String, dynamic>> _getClassesToCreate() {
    final classes = <Map<String, dynamic>>[];
    final suffixList = _suffixes.trim().isEmpty
        ? ['']
        : _suffixes.split(',').map((s) => s.trim().toUpperCase()).where((s) => s.isNotEmpty).toList();

    // Validate input
    if (_startGrade < 1 || _startGrade > 13 || _endGrade < 1 || _endGrade > 13) {
      return [];
    }
    
    if (_startGrade > _endGrade) {
      return [];
    }

    for (int grade = _startGrade; grade <= _endGrade; grade++) {
      if (suffixList.isEmpty || (suffixList.length == 1 && suffixList[0].isEmpty)) {
        final className = '$grade';
        classes.add({
          'name': className,
          'grade': grade,
          'suffix': '',
        });
      } else {
        for (final suffix in suffixList) {
          if (suffix.length <= 2) { // Validate suffix length
            final className = '$grade$suffix';
            classes.add({
              'name': className,
              'grade': grade,
              'suffix': suffix,
            });
          }
        }
      }
    }
    return classes;
  }
}

class _QuickPresetButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickPresetButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
