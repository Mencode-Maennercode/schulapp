import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/german_strings.dart';
import '../../../core/constants/school_types.dart';
import '../../../core/providers/school_provider.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/rtdb_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/widgets/gradient_button.dart';

class SchoolConfigTab extends ConsumerStatefulWidget {
  const SchoolConfigTab({super.key});

  @override
  ConsumerState<SchoolConfigTab> createState() => _SchoolConfigTabState();
}

class _SchoolConfigTabState extends ConsumerState<SchoolConfigTab> {
  final _nameController = TextEditingController();
  final _streetController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _cityController = TextEditingController();
  String? _selectedState;
  String? _selectedSchoolForm;
  bool _isLoading = false;
  bool _isSaved = false;
  bool _isUploading = false;
  String _leaderboardAccessMode = 'public';
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _streetController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final school = ref.watch(schoolConfigProvider).valueOrNull;

    // Populate fields from existing data
    if (school != null && _nameController.text.isEmpty) {
      _nameController.text = school.name;
      
      // Use separate postalCode/city fields if available (set by MegaAdmin)
      if (school.postalCode.isNotEmpty) {
        _postalCodeController.text = school.postalCode;
      }
      if (school.city.isNotEmpty) {
        _cityController.text = school.city;
      }
      
      // Parse address field for street (format: "Street, PostalCode City" or just street)
      if (school.address.isNotEmpty) {
        final parts = school.address.split(',');
        if (parts.length >= 2) {
          _streetController.text = parts[0].trim();
          // Only parse PLZ/city from combined address if not already set from separate fields
          if (_postalCodeController.text.isEmpty && _cityController.text.isEmpty) {
            final cityParts = parts[1].trim().split(' ');
            if (cityParts.length >= 2) {
              _postalCodeController.text = cityParts[0];
              _cityController.text = cityParts.sublist(1).join(' ');
            }
          }
        } else {
          _streetController.text = school.address;
        }
      }
      
      _selectedState = school.federalState.isNotEmpty ? school.federalState : null;
      _selectedSchoolForm = school.schoolForm.isNotEmpty ? school.schoolForm : null;
      _leaderboardAccessMode = school.leaderboardAccessMode.isNotEmpty ? school.leaderboardAccessMode : 'public';
      
      // Initialize credentials if they exist
      if (school.leaderboardCredentials != null) {
        _usernameController.text = school.leaderboardCredentials!['username'] ?? '';
        _passwordController.text = school.leaderboardCredentials!['password'] ?? '';
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo section
          _buildLogoSection(school?.logoUrl),
          const SizedBox(height: 32),

          // School name
          Text(S.schoolName, style: Theme.of(context).textTheme.titleMedium)
              .animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'z.B. Grundschule Musterstadt',
              prefixIcon: Icon(Icons.school_outlined),
            ),
          ).animate().fadeIn(duration: 300.ms, delay: 50.ms),
          const SizedBox(height: 24),

          // Street and house number
          Text('Straße und Hausnummer', style: Theme.of(context).textTheme.titleMedium)
              .animate().fadeIn(duration: 300.ms, delay: 100.ms),
          const SizedBox(height: 8),
          TextField(
            controller: _streetController,
            decoration: const InputDecoration(
              hintText: 'z.B. Hauptstraße 12',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ).animate().fadeIn(duration: 300.ms, delay: 150.ms),
          const SizedBox(height: 24),

          // Postal code and city
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PLZ', style: Theme.of(context).textTheme.titleMedium)
                        .animate().fadeIn(duration: 300.ms, delay: 200.ms),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _postalCodeController,
                      decoration: const InputDecoration(
                        hintText: '12345',
                        prefixIcon: Icon(Icons.markunread_mailbox_outlined),
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 5,
                    ).animate().fadeIn(duration: 300.ms, delay: 250.ms),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Stadt', style: Theme.of(context).textTheme.titleMedium)
                        .animate().fadeIn(duration: 300.ms, delay: 200.ms),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _cityController,
                      decoration: const InputDecoration(
                        hintText: 'z.B. Berlin',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                    ).animate().fadeIn(duration: 300.ms, delay: 250.ms),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Federal state
          Text(S.federalState, style: Theme.of(context).textTheme.titleMedium)
              .animate().fadeIn(duration: 300.ms, delay: 200.ms),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedState,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.map_outlined),
            ),
            items: S.federalStates.entries
                .map((e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() => _selectedState = value);
            },
          ).animate().fadeIn(duration: 300.ms, delay: 250.ms),
          const SizedBox(height: 24),

          // School form
          Text('Schulform', style: Theme.of(context).textTheme.titleMedium)
              .animate().fadeIn(duration: 300.ms, delay: 300.ms),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedSchoolForm,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.account_balance_outlined),
            ),
            items: SchoolTypes.schoolForms.entries
                .map((e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() => _selectedSchoolForm = value);
            },
          ).animate().fadeIn(duration: 300.ms, delay: 350.ms),
          const SizedBox(height: 40),

          // Leaderboard Access Control Section
          _buildAccessControlSection(),
          const SizedBox(height: 40),

          // Save button
          Center(
            child: GradientButton(
              label: _isSaved ? S.saved : S.save,
              icon: _isSaved ? Icons.check_circle : Icons.save_rounded,
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _saveConfig,
            ),
          ).animate().fadeIn(duration: 300.ms, delay: 300.ms),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildLogoSection(String? logoUrl) {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickAndUploadLogo,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: _isUploading
                    ? const Center(child: CircularProgressIndicator())
                    : logoUrl != null
                        ? CachedNetworkImage(
                            imageUrl: logoUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) =>
                                const Center(child: CircularProgressIndicator()),
                            errorWidget: (_, __, ___) =>
                                const Icon(Icons.school, size: 48, color: AppColors.textTertiary),
                          )
                        : const Icon(Icons.add_photo_alternate_outlined,
                            size: 48, color: AppColors.textTertiary),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            S.uploadLogo,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(
        begin: const Offset(0.9, 0.9),
        end: const Offset(1, 1),
        duration: 400.ms,
        curve: Curves.easeOutBack);
  }

  Widget _buildAccessControlSection() {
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
              Icon(Icons.security_outlined, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Bestenliste-Zugriff',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          
          Text(
            'Legen Sie fest, ob die Bestenliste öffentlich zugänglich ist oder eine Anmeldung erforderlich ist.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ).animate().fadeIn(duration: 300.ms, delay: 100.ms),
          
          const SizedBox(height: 20),
          
          // Access mode selection
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Zugriffsmodus',
                style: Theme.of(context).textTheme.titleMedium,
              ).animate().fadeIn(duration: 300.ms, delay: 150.ms),
              const SizedBox(height: 12),
              
              RadioListTile<String>(
                title: const Text('Öffentlich'),
                subtitle: const Text('Jeder kann die Bestenliste ohne Anmeldung einsehen'),
                value: 'public',
                groupValue: _leaderboardAccessMode,
                onChanged: (value) {
                  setState(() => _leaderboardAccessMode = value!);
                },
                activeColor: AppColors.primary,
              ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
              
              RadioListTile<String>(
                title: const Text('Privat'),
                subtitle: const Text('Anmeldung mit Benutzername und Passwort erforderlich'),
                value: 'private',
                groupValue: _leaderboardAccessMode,
                onChanged: (value) {
                  setState(() => _leaderboardAccessMode = value!);
                },
                activeColor: AppColors.primary,
              ).animate().fadeIn(duration: 300.ms, delay: 250.ms),
            ],
          ),
          
          // Credentials section for private mode
          if (_leaderboardAccessMode == 'private') ...[
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            
            Text(
              'Zugangsdaten',
              style: Theme.of(context).textTheme.titleMedium,
            ).animate().fadeIn(duration: 300.ms, delay: 300.ms),
            const SizedBox(height: 12),
            
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Benutzername',
                hintText: 'z.B. schule2024',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ).animate().fadeIn(duration: 300.ms, delay: 350.ms),
            const SizedBox(height: 16),
            
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Passwort',
                hintText: 'Sicheres Passwort festlegen',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              obscureText: true,
            ).animate().fadeIn(duration: 300.ms, delay: 400.ms),
            
            const SizedBox(height: 12),
            
            Text(
              '⚠️ Wichtig: Diese Zugangsdaten werden nicht verschlüsselt gespeichert. Verwenden Sie ein einzigartiges Passwort.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.error,
                fontSize: 11,
              ),
            ).animate().fadeIn(duration: 300.ms, delay: 450.ms),
          ],
        ],
      ),
    );
  }

  Future<void> _pickAndUploadLogo() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (image == null) return;

    setState(() => _isUploading = true);

    try {
      final schoolId = ref.read(currentSchoolIdProvider);
      if (schoolId == null) return;

      final bytes = await image.readAsBytes();
      final url = await ref.read(storageServiceProvider).uploadSchoolLogo(
            schoolId,
            bytes,
            image.name,
          );

      await ref.read(firestoreServiceProvider).updateSchool(schoolId, {
        'logoUrl': url,
      });

      await ref.read(rtdbServiceProvider).updateSchoolMeta(
            schoolId,
            logoUrl: url,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(getFirebaseErrorMessage(e, isRegister: false))),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _saveConfig() async {
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null) return;

    setState(() {
      _isLoading = true;
      _isSaved = false;
    });

    try {
      // Combine address fields
      final street = _streetController.text.trim();
      final postalCode = _postalCodeController.text.trim();
      final city = _cityController.text.trim();
      final fullAddress = street.isNotEmpty && postalCode.isNotEmpty && city.isNotEmpty
          ? '$street, $postalCode $city'
          : '';
      
      final data = {
        'name': _nameController.text.trim(),
        'address': fullAddress,
        'postalCode': postalCode,
        'city': city,
        'federalState': _selectedState ?? '',
        'schoolForm': _selectedSchoolForm ?? 'sonstige',
        'leaderboardAccessMode': _leaderboardAccessMode,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      };

      await ref.read(firestoreServiceProvider).updateSchool(schoolId, data);

      // Handle leaderboard credentials
      if (_leaderboardAccessMode == 'private') {
        final username = _usernameController.text.trim();
        final password = _passwordController.text.trim();
        
        if (username.isNotEmpty && password.isNotEmpty) {
          await ref.read(firestoreServiceProvider).updateLeaderboardCredentials(
            schoolId, 
            username, 
            password,
          );
        } else {
          throw Exception('Für den privaten Modus werden Benutzername und Passwort benötigt');
        }
      } else {
        // Clear credentials when switching to public mode
        await ref.read(firestoreServiceProvider).clearLeaderboardCredentials(schoolId);
      }
      await ref.read(rtdbServiceProvider).updateSchoolMeta(
            schoolId,
            schoolName: _nameController.text.trim(),
          );

      setState(() => _isSaved = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _isSaved = false);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(getFirebaseErrorMessage(e, isRegister: false))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
