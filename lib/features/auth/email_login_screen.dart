import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/german_strings.dart';
import '../../core/services/auth_service.dart';
import '../../core/providers/school_provider.dart';
import '../../core/services/device_detection_service.dart';
import '../../core/widgets/gradient_button.dart';

class EmailLoginScreen extends ConsumerStatefulWidget {
  final String? schoolId;

  const EmailLoginScreen({super.key, this.schoolId});

  @override
  ConsumerState<EmailLoginScreen> createState() => _EmailLoginScreenState();
}

class _EmailLoginScreenState extends ConsumerState<EmailLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  
  bool _isLoading = false;
  bool _isRegisterMode = false;
  String? _error;
  bool _obscurePassword = true;
  bool _isAutoLoginAttempt = false;

  @override
  void initState() {
    super.initState();
    _checkForAutoLogin();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _checkForAutoLogin() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final deviceType = DeviceDetectionService.getDeviceTypeFromContext(context);
      final authState = ref.read(authStateProvider);
      final schoolId = ref.read(currentSchoolIdProvider);
      
      // Only attempt auto-login on mobile devices
      if (deviceType == DeviceType.mobile && 
          authState.valueOrNull != null && 
          schoolId != null &&
          !_isAutoLoginAttempt) {
        _isAutoLoginAttempt = true;
        _navigateToDashboard();
      }
    });
  }

  void _navigateToDashboard() {
    if (mounted) {
      // Check for redirect parameter from URL
      final redirectParam = GoRouterState.of(context).uri.queryParameters['redirect'];
      if (redirectParam != null && redirectParam.isNotEmpty) {
        try {
          final decodedPath = Uri.decodeComponent(redirectParam);
          // Validate that the path is safe to redirect to
          if (decodedPath.startsWith('/') || decodedPath.startsWith('/view/')) {
            context.go(decodedPath);
            return;
          }
        } catch (e) {
          // If decoding fails, fall back to default
        }
      }
      // Default redirect after successful auto-login
      context.go('/dashboard');
    }
  }

  Future<void> _handleSubmit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty) {
      setState(() => _error = 'Bitte geben Sie Ihre E-Mail-Adresse ein.');
      return;
    }

    if (password.isEmpty) {
      setState(() => _error = 'Bitte geben Sie Ihr Passwort ein.');
      return;
    }

    if (_isRegisterMode) {
      if (password.length < 6) {
        setState(() => _error = 'Passwort muss mindestens 6 Zeichen lang sein.');
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = ref.read(authServiceProvider);
      String schoolId;

      if (_isRegisterMode) {
        final name = _nameController.text.trim();
        final result = await authService.registerWithEmail(
          email,
          password,
          name.isEmpty ? null : name,
        );
        schoolId = result.schoolId;
      } else {
        final result = await authService.signInWithEmail(email, password);
        schoolId = result.schoolId;
      }

      // Set schoolId BEFORE navigation to prevent redirect loop
      if (mounted) {
        final deviceType = DeviceDetectionService.getDeviceTypeFromContext(context);
        await ref.read(currentSchoolIdProvider.notifier).setSchoolIdForDevice(schoolId, deviceType);
      }
      
      // Small delay to ensure state is updated
      await Future.delayed(const Duration(milliseconds: 100));

      if (mounted) {
        // Check for redirect parameter from URL
        final redirectParam = GoRouterState.of(context).uri.queryParameters['redirect'];
        if (redirectParam != null && redirectParam.isNotEmpty) {
          try {
            final decodedPath = Uri.decodeComponent(redirectParam);
            // Validate that the path is safe to redirect to
            if (decodedPath.startsWith('/') || decodedPath.startsWith('/view/')) {
              context.go(decodedPath);
              return;
            }
          } catch (e) {
            // If decoding fails, fall back to default
          }
        }
        // Default redirect after successful login
        context.go('/dashboard');
      }
    } on WhitelistException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = getFirebaseErrorMessage(e, isRegister: _isRegisterMode);
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Bitte geben Sie Ihre E-Mail-Adresse ein.');
      return;
    }

    try {
      await ref.read(authServiceProvider).resetPassword(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Passwort-Reset-Link wurde an Ihre E-Mail gesendet.'),
          ),
        );
      }
    } catch (e) {
      setState(() => _error = getFirebaseErrorMessage(e, isRegister: false));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withOpacity(0.1),
              AppColors.secondary.withOpacity(0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLogo(),
                    const SizedBox(height: 48),
                    _buildLoginCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.school_rounded,
            size: 56,
            color: Colors.white,
          ),
        )
            .animate()
            .scale(duration: 600.ms, curve: Curves.elasticOut)
            .fadeIn(),
        const SizedBox(height: 24),
        Text(
          S.appTitle,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3, end: 0),
        const SizedBox(height: 8),
        Text(
          'Mit Lehrern & Pädagogen entwickelt',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary,
                fontStyle: FontStyle.italic,
              ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: 300.ms),
      ],
    );
  }

  Widget _buildLoginCard() {
    final deviceType = DeviceDetectionService.getDeviceTypeFromContext(context);
    final isDesktop = deviceType == DeviceType.desktop;
    
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Device-specific header
            if (isDesktop) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.computer_rounded, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Desktop-Gerät erkannt - Anmeldung ist aus Sicherheitsgründen erforderlich',
                        style: TextStyle(color: AppColors.primary, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              _isRegisterMode ? 'Registrieren' : 'Anmelden',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _isRegisterMode
                  ? 'Erstellen Sie Ihr Konto'
                  : isDesktop 
                      ? 'Bitte melden Sie sich an'
                      : 'Willkommen zurück',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (_isRegisterMode) ...[
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Name (optional)',
                  hintText: 'Wird automatisch vom Administrator gesetzt',
                  prefixIcon: const Icon(Icons.person_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: S.email,
                hintText: 'ihre.email@schule.de',
                prefixIcon: const Icon(Icons.email_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Passwort',
                hintText: _isRegisterMode ? 'Mindestens 6 Zeichen' : '••••••••',
                prefixIcon: const Icon(Icons.lock_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _isLoading ? null : _handleSubmit(),
              enabled: !_isLoading,
            ),
            if (!_isRegisterMode) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isLoading ? null : _handleForgotPassword,
                  child: const Text('Passwort vergessen?'),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: AppColors.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            GradientButton(
              onPressed: _isLoading ? null : _handleSubmit,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Text(
                      _isRegisterMode ? 'Registrieren' : 'Anmelden',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isRegisterMode
                      ? 'Haben Sie bereits ein Konto?'
                      : 'Noch kein Konto?',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          setState(() {
                            _isRegisterMode = !_isRegisterMode;
                            _error = null;
                          });
                        },
                  child: Text(
                    _isRegisterMode ? 'Anmelden' : 'Registrieren',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: 400.ms)
        .slideY(begin: 0.2, end: 0, curve: Curves.easeOut);
  }
}
