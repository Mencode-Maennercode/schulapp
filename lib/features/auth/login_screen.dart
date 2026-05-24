import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/german_strings.dart';
import '../../core/services/auth_service.dart';
import '../../core/providers/school_provider.dart';
import '../../core/widgets/gradient_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String? schoolId;

  const LoginScreen({super.key, this.schoolId});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _schoolIdController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.schoolId != null) {
      _schoolIdController.text = widget.schoolId!;
    }
  }

  @override
  void dispose() {
    _schoolIdController.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    final schoolId = _schoolIdController.text.trim();
    if (schoolId.isEmpty) {
      setState(() => _error = 'Bitte geben Sie Ihre Schul-ID ein.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = ref.read(authServiceProvider);
      final result = await authService.signInWithGoogle(schoolId);

      if (result != null && mounted) {
        await ref.read(currentSchoolIdProvider.notifier).setSchoolId(schoolId);
        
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
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = getFirebaseErrorMessage(e, isRegister: false));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 800;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF0F9FF), Color(0xFFFFF7ED), Color(0xFFF5F3FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: isWide ? _buildWideLayout() : _buildNarrowLayout(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWideLayout() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: _buildBranding(),
        ),
        const SizedBox(width: 80),
        _buildLoginCard(),
      ],
    );
  }

  Widget _buildNarrowLayout() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildBranding(),
        const SizedBox(height: 40),
        _buildLoginCard(),
      ],
    );
  }

  Widget _buildBranding() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Animated logo/icon
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.emoji_events_rounded,
            color: Colors.white,
            size: 36,
          ),
        )
            .animate()
            .fadeIn(duration: 600.ms)
            .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1), duration: 600.ms, curve: Curves.elasticOut),
        const SizedBox(height: 24),
        Text(
          S.appName,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
        )
            .animate()
            .fadeIn(duration: 600.ms, delay: 200.ms)
            .slideX(begin: -0.1, end: 0, duration: 600.ms, delay: 200.ms),
        const SizedBox(height: 12),
        Text(
          S.appTagline,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
        )
            .animate()
            .fadeIn(duration: 600.ms, delay: 400.ms)
            .slideX(begin: -0.1, end: 0, duration: 600.ms, delay: 400.ms),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            S.loginTitle,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 8),
          Text(
            S.loginSubtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 32),

          // School ID field
          Text(
            'Schul-ID',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _schoolIdController,
            decoration: const InputDecoration(
              hintText: 'z.B. grundschule-musterstadt',
              prefixIcon: Icon(Icons.school_outlined),
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _handleGoogleSignIn(),
          ),
          const SizedBox(height: 24),

          // Error message
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(color: AppColors.error, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Google Sign-In button
          GradientButton(
            label: S.loginWithGoogle,
            icon: Icons.login_rounded,
            onPressed: _isLoading ? null : _handleGoogleSignIn,
            isLoading: _isLoading,
            width: double.infinity,
          ),

          const SizedBox(height: 16),
          Text(
            'Nur freigeschaltete E-Mail-Adressen können sich anmelden.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 800.ms, delay: 300.ms)
        .slideY(begin: 0.1, end: 0, duration: 800.ms, delay: 300.ms, curve: Curves.easeOutCubic);
  }
}
