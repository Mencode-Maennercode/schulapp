import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import '../../core/theme/app_colors.dart';
import '../../core/constants/german_strings.dart';
import '../../core/services/public_auth_service.dart';
import '../../core/services/rtdb_service.dart';
import '../../models/leaderboard_entry.dart';
import 'leaderboard_login_screen.dart';

class PublicLeaderboardScreen extends ConsumerStatefulWidget {
  final String schoolId;

  const PublicLeaderboardScreen({super.key, required this.schoolId});

  @override
  ConsumerState<PublicLeaderboardScreen> createState() =>
      _PublicLeaderboardScreenState();
}

class _PublicLeaderboardScreenState
    extends ConsumerState<PublicLeaderboardScreen> {
  String _schoolName = '';
  String _logoUrl = '';
  bool _isLoading = true;
  String? _accessMode;

  @override
  void initState() {
    super.initState();
    // Check access mode first, then load school meta data
    _checkAccessModeAndInitialize();
  }

  Future<void> _checkAccessModeAndInitialize() async {
    final authService = ref.read(publicAuthProvider);
    
    print('=== Public Leaderboard Debug ===');
    print('School ID: ${widget.schoolId}');
    print('Checking access mode...');
    
    // Get access mode, default to 'public' if null
    final accessMode = await authService.getAccessMode(widget.schoolId);
    final effectiveAccessMode = accessMode ?? 'public';
    
    // Debug output
    print('Raw access mode from Firestore: $accessMode');
    print('Effective access mode: $effectiveAccessMode');
    print('Is authenticated: ${authService.isAuthenticated(widget.schoolId)}');

    // Set access mode and start loading school meta data
    if (mounted) {
      setState(() {
        _accessMode = effectiveAccessMode;
        _isLoading = false;
      });
      _loadSchoolMeta();
    }

    // If private mode and not authenticated, show login dialog
    if (effectiveAccessMode == 'private' && !authService.isAuthenticated(widget.schoolId)) {
      print('Showing login dialog - private mode and not authenticated');
      if (mounted) {
        _showLoginDialog();
      }
      return;
    }

    print('Access granted - public access or authenticated');
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) => Stack(
        children: [
          // Blur backdrop
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              color: Colors.transparent,
            ),
          ),
          // Dialog content
          _LoginDialog(
            schoolId: widget.schoolId,
            onLoginSuccess: () {
              // Reload the screen after successful login
              setState(() {
                _isLoading = true;
              });
              _checkAccessModeAndInitialize();
            },
          ),
        ],
      ),
    );
  }

  void _loadSchoolMeta() {
    FirebaseDatabase.instance
        .ref('leaderboards/${widget.schoolId}/meta')
        .onValue
        .listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null && mounted) {
        setState(() {
          _schoolName = data['schoolName']?.toString() ?? '';
          _logoUrl = data['logoUrl']?.toString() ?? '';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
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
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
      );
    }

    final size = MediaQuery.of(context).size;
    final isLargeScreen = size.width > 1200;
    final isMediumScreen = size.width > 800;
    final authService = ref.read(publicAuthProvider);
    final isAuthenticated = authService.isAuthenticated(widget.schoolId);
    final username = authService.getCurrentUsername(widget.schoolId);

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
          child: Column(
            children: [
              _buildPublicHeader(context, isLargeScreen, isAuthenticated, username),
              Expanded(
                child: _buildLeaderboardStream(
                    context, isLargeScreen, isMediumScreen),
              ),
              _buildFooter(context, isAuthenticated),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPublicHeader(BuildContext context, bool isLarge, bool isAuthenticated, String? username) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 60 : 24,
        vertical: isLarge ? 32 : 20,
      ),
      child: Row(
        children: [
          // Logo or icon
          Container(
            width: isLarge ? 64 : 48,
            height: isLarge ? 64 : 48,
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(isLarge ? 18 : 14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              Icons.emoji_events_rounded,
              color: Colors.white,
              size: isLarge ? 32 : 24,
            ),
          ).animate().fadeIn(duration: 600.ms).scale(
              begin: const Offset(0.5, 0.5),
              end: const Offset(1, 1),
              duration: 600.ms,
              curve: Curves.elasticOut),
          SizedBox(width: isLarge ? 24 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _schoolName.isNotEmpty ? _schoolName : S.appName,
                  style: TextStyle(
                    fontSize: isLarge ? 28 : 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                const SizedBox(height: 2),
                ShaderMask(
                  shaderCallback: (bounds) =>
                      AppColors.heroGradient.createShader(bounds),
                  child: Text(
                    S.schoolCompetition,
                    style: TextStyle(
                      fontSize: isLarge ? 16 : 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
              ],
            ),
          ),
          // Right side content
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Live indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.success.withOpacity(0.3), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .fadeIn(duration: 800.ms)
                        .then()
                        .fadeOut(duration: 800.ms),
                    const SizedBox(width: 8),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: AppColors.success,
                        fontSize: isLarge ? 13 : 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 600.ms, delay: 500.ms),
              
              // Auth info and logout
              if (isAuthenticated && username != null) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Angemeldet als $username',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: isLarge ? 12 : 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {
                        ref.read(publicAuthProvider).clearSession();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => LeaderboardLoginScreen(schoolId: widget.schoolId),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.logout,
                        color: Colors.white.withOpacity(0.7),
                        size: isLarge ? 20 : 16,
                      ),
                      tooltip: 'Abmelden',
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms, delay: 600.ms),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardStream(
      BuildContext context, bool isLarge, bool isMedium) {
    // Use the same leaderboard service as the internal leaderboard
    return StreamBuilder<List<LeaderboardEntry>>(
      stream: ref.read(rtdbServiceProvider).leaderboardStream(widget.schoolId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  size: 64,
                  color: Colors.white.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Noch keine Daten vorhanden',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Die Bestenliste wird aktualisiert, sobald Punkte vergeben werden.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        final entries = snapshot.data!;

        if (isLarge) {
          return _buildLargeLeaderboard(context, entries);
        } else if (isMedium) {
          return _buildMediumLeaderboard(context, entries);
        }
        return _buildCompactLeaderboard(context, entries);
      },
    );
  }

  Widget _buildLargeLeaderboard(
      BuildContext context, List<LeaderboardEntry> entries) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60),
      child: ListView.builder(
        itemCount: entries.length,
        itemBuilder: (context, index) {
          return _PublicLeaderboardRow(
            entry: entries[index],
            rank: index + 1,
            index: index,
            isLarge: true,
          );
        },
      ),
    );
  }

  Widget _buildMediumLeaderboard(
      BuildContext context, List<LeaderboardEntry> entries) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ListView.builder(
        itemCount: entries.length,
        itemBuilder: (context, index) {
          return _PublicLeaderboardRow(
            entry: entries[index],
            rank: index + 1,
            index: index,
            isLarge: false,
          );
        },
      ),
    );
  }

  Widget _buildCompactLeaderboard(
      BuildContext context, List<LeaderboardEntry> entries) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        itemCount: entries.length,
        itemBuilder: (context, index) {
          return _PublicLeaderboardRow(
            entry: entries[index],
            rank: index + 1,
            index: index,
            isLarge: false,
          );
        },
      ),
    );
  }

  Widget _buildFooter(BuildContext context, bool isAuthenticated) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text(
            isAuthenticated ? 'Geschützte Ansicht' : S.viewOnlyMode,
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 12,
            ),
          ),
          if (_accessMode == 'private') ...[
            const SizedBox(height: 4),
            Text(
              'Privatmodus - Anmeldung erforderlich',
              style: TextStyle(
                color: Colors.white.withOpacity(0.2),
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PublicLeaderboardRow extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final int index;
  final bool isLarge;

  const _PublicLeaderboardRow({
    required this.entry,
    required this.rank,
    required this.index,
    required this.isLarge,
  });

  Color get _rankColor {
    switch (rank) {
      case 1:
        return AppColors.gold;
      case 2:
        return AppColors.silver;
      case 3:
        return AppColors.bronze;
      default:
        return Colors.white24;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTop = rank <= 3;
    final fontSize = isLarge ? (isTop ? 24 : 18) : (isTop ? 18 : 15);
    final pointsFontSize = isLarge ? (isTop ? 40 : 30) : (isTop ? 28 : 22);
    final timeFormat = DateFormat('HH:mm');

    return Container(
      margin: EdgeInsets.symmetric(
        vertical: isLarge ? 6 : 4,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 28 : 16,
        vertical: isLarge ? 20 : 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(isTop ? 0.08 : 0.04),
        borderRadius: BorderRadius.circular(isLarge ? 20 : 14),
        border: Border.all(
          color: isTop ? _rankColor.withOpacity(0.3) : Colors.white.withOpacity(0.06),
          width: isTop ? 1.5 : 1,
        ),
        boxShadow: isTop
            ? [
                BoxShadow(
                  color: _rankColor.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // Rank
          Container(
            width: isLarge ? 52 : 40,
            height: isLarge ? 52 : 40,
            decoration: BoxDecoration(
              color: _rankColor.withOpacity(isTop ? 0.2 : 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isTop
                  ? Icon(Icons.emoji_events_rounded,
                      color: _rankColor, size: isLarge ? 28 : 22)
                  : Text(
                      '$rank',
                      style: TextStyle(
                        color: Colors.white54,
                        fontWeight: FontWeight.w700,
                        fontSize: isLarge ? 18 : 14,
                      ),
                    ),
            ),
          ),
          SizedBox(width: isLarge ? 24 : 14),
          // Class name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Klasse ${entry.name}',
                  style: TextStyle(
                    fontSize: fontSize.toDouble(),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (entry.lastAction.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${entry.lastAction} • ${entry.lastTeacher}',
                    style: TextStyle(
                      fontSize: isLarge ? 14 : 12,
                      color: Colors.white38,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          // Points
          ShaderMask(
            shaderCallback: (bounds) {
              if (isTop) {
                return LinearGradient(
                  colors: [_rankColor, _rankColor.withOpacity(0.7)],
                ).createShader(bounds);
              }
              return AppColors.primaryGradient.createShader(bounds);
            },
            child: Text(
              '${entry.totalPoints}',
              style: TextStyle(
                fontSize: pointsFontSize.toDouble(),
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms, delay: (index * 80).ms)
        .slideX(
          begin: 0.05,
          end: 0,
          duration: 500.ms,
          delay: (index * 80).ms,
          curve: Curves.easeOutCubic,
        );
  }
}

class _LoginDialog extends ConsumerStatefulWidget {
  final String schoolId;
  final VoidCallback onLoginSuccess;

  const _LoginDialog({
    required this.schoolId,
    required this.onLoginSuccess,
  });

  @override
  ConsumerState<_LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends ConsumerState<_LoginDialog> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_usernameController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Bitte alle Felder ausfüllen';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = ref.read(publicAuthProvider);
      final username = _usernameController.text.trim();
      final password = _passwordController.text.trim();

      final success = await authService.authenticate(widget.schoolId, username, password);
      
      if (success) {
        if (mounted) {
          Navigator.of(context).pop();
          widget.onLoginSuccess();
        }
      } else {
        setState(() {
          _errorMessage = 'Benutzername oder Passwort falsch';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Fehler bei der Anmeldung: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.lock_outline,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(height: 24),
            
            // Title
            const Text(
              'Geschützte Bestenliste',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            
            // Subtitle
            Text(
              'Bitte melden Sie sich an, um die Bestenliste zu sehen.',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            
            // Username field
            TextField(
              controller: _usernameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Benutzername',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Password field
            TextField(
              controller: _passwordController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Passwort',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
              onSubmitted: (_) => _login(),
            ),
            
            // Error message
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 24),
            
            // Login button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Anmelden',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
