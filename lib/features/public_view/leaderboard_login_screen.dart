import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/public_auth_service.dart';
import '../../core/widgets/gradient_button.dart';
import 'public_leaderboard_screen.dart';

class LeaderboardLoginScreen extends ConsumerStatefulWidget {
  final String schoolId;

  const LeaderboardLoginScreen({super.key, required this.schoolId});

  @override
  ConsumerState<LeaderboardLoginScreen> createState() => _LeaderboardLoginScreenState();
}

class _LeaderboardLoginScreenState extends ConsumerState<LeaderboardLoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _showError = false;
  String _errorMessage = '';

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0F172A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo/Icon
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ).animate().fadeIn(duration: 600.ms).scale(
                      begin: const Offset(0.5, 0.5),
                      end: const Offset(1, 1),
                      duration: 600.ms,
                      curve: Curves.elasticOut,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Title
                    Text(
                      'Bestenliste',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      'Anmeldung erforderlich',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
                    
                    const SizedBox(height: 48),
                    
                    // Login form
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: _usernameController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'Benutzername',
                              hintText: 'Benutzername eingeben',
                              prefixIcon: const Icon(Icons.person_outline, color: Colors.white70),
                              labelStyle: const TextStyle(color: Colors.white70),
                              hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppColors.primary),
                              ),
                            ),
                          ).animate().fadeIn(duration: 400.ms, delay: 400.ms),
                          
                          const SizedBox(height: 20),
                          
                          TextField(
                            controller: _passwordController,
                            style: const TextStyle(color: Colors.white),
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: 'Passwort',
                              hintText: 'Passwort eingeben',
                              prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
                              labelStyle: const TextStyle(color: Colors.white70),
                              hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppColors.primary),
                              ),
                            ),
                          ).animate().fadeIn(duration: 400.ms, delay: 500.ms),
                          
                          if (_showError) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.error.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.error_outline, color: AppColors.error, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage,
                                      style: TextStyle(
                                        color: AppColors.error,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ).animate().fadeIn(duration: 300.ms),
                          ],
                          
                          const SizedBox(height: 32),
                          
                          GradientButton(
                            label: 'Anmelden',
                            icon: Icons.login_rounded,
                            isLoading: _isLoading,
                            onPressed: _isLoading ? null : _login,
                          ).animate().fadeIn(duration: 400.ms, delay: 600.ms),
                        ],
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 350.ms),
                    
                    const SizedBox(height: 32),
                    
                    // Info text
                    Text(
                      'Bitte melden Sie sich an, um die Bestenliste zu sehen.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withOpacity(0.5),
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(duration: 400.ms, delay: 700.ms),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _showError = true;
        _errorMessage = 'Bitte füllen Sie alle Felder aus';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _showError = false;
    });

    try {
      final success = await ref.read(publicAuthProvider).authenticate(
        widget.schoolId,
        username,
        password,
      );

      if (success) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => PublicLeaderboardScreen(schoolId: widget.schoolId),
            ),
          );
        }
      } else {
        setState(() {
          _showError = true;
          _errorMessage = 'Benutzername oder Passwort falsch';
        });
      }
    } catch (e) {
      setState(() {
        _showError = true;
        _errorMessage = 'Ein Fehler ist aufgetreten. Bitte versuchen Sie es erneut.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
