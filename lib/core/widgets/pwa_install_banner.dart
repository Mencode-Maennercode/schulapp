import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../services/pwa_service.dart';
import '../utils/pwa_detector.dart';

/// Smart PWA install banner that shows only for eligible users
class PWAInstallBanner extends StatefulWidget {
  const PWAInstallBanner({super.key});

  @override
  State<PWAInstallBanner> createState() => _PWAInstallBannerState();
}

class _PWAInstallBannerState extends State<PWAInstallBanner> {
  final PWAService _pwaService = PWAService();
  bool _isVisible = false;
  bool _isInstalling = false;
  bool _showInstructions = false;

  @override
  void initState() {
    super.initState();
    _checkVisibility();
  }

  Future<void> _checkVisibility() async {
    if (PWADetector.shouldShowInstallBanner) {
      await _pwaService.trackBannerInteraction('show');
      setState(() {
        _isVisible = true;
      });
    }
  }

  Future<void> _handleInstall() async {
    setState(() {
      _isInstalling = true;
    });

    try {
      final status = _pwaService.installStatus;
      
      if (status == PWAInstallStatus.canInstall) {
        // Try native install prompt
        final success = await _pwaService.showInstallPrompt();
        if (success) {
          await _handleDismiss();
        }
      } else if (status == PWAInstallStatus.manualInstall) {
        // Show manual install instructions
        await _pwaService.trackManualInstallAttempt();
        setState(() {
          _showInstructions = true;
        });
      }
    } catch (e) {
      debugPrint('PWA install error: $e');
    } finally {
      setState(() {
        _isInstalling = false;
      });
    }
  }

  Future<void> _handleDismiss() async {
    await _pwaService.trackBannerInteraction('dismiss');
    PWADetector.dismissBanner();
    setState(() {
      _isVisible = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.1),
            ],
          ),
        ),
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: Colors.grey.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: _showInstructions ? _buildInstructions() : _buildBanner(),
        ),
      ).animate()
        .slideY(begin: 1, end: 0, duration: 400.ms, curve: Curves.easeOutCubic)
        .fadeIn(duration: 400.ms),
    );
  }

  Widget _buildBanner() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            // App icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0891b2), Color(0xFF0e7490)],
                ),
              ),
              child: const Icon(
                LucideIcons.trophy,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Schulbelohnung installieren',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[900],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Schneller Start • Offline-Nutzung • App-Erfahrung',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            
            // Install button
            if (!_isInstalling)
              ElevatedButton(
                onPressed: _handleInstall,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0891b2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text('Installieren'),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.grey[600]!,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Installieren...',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        
        // Dismiss button
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _handleDismiss,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Später',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInstructions() {
    final instructions = PWADetector.getInstallInstructions();
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                instructions['title']!,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[900],
                ),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _showInstructions = false),
              icon: Icon(LucideIcons.x, color: Colors.grey[600]),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Instructions steps
        ...(instructions['steps'] as List<String>).map<Widget>((step) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0891b2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${instructions['steps']!.indexOf(step) + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    step,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        
        const SizedBox(height: 16),
        
        // Quick shortcut
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.zap, color: Colors.amber[600], size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kurzformel: ${instructions['shortcut']}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Action buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _handleDismiss,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey[300]!),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text('Schließen', style: TextStyle(color: Colors.grey[700])),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _handleDismiss,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0891b2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Verstanden'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// PWA install button for use in other parts of the app
class PWAInstallButton extends StatelessWidget {
  const PWAInstallButton({
    super.key,
    this.style,
    this.child,
  });

  final ButtonStyle? style;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final pwaService = PWAService();
    final status = pwaService.installStatus;

    if (status == PWAInstallStatus.installed) {
      return const SizedBox.shrink();
    }

    if (status == PWAInstallStatus.notSupported) {
      return const SizedBox.shrink();
    }

    return ElevatedButton.icon(
      onPressed: () => _showInstallDialog(context, pwaService),
      icon: const Icon(LucideIcons.download),
      label: child ?? const Text('App installieren'),
      style: style ?? ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0891b2),
        foregroundColor: Colors.white,
      ),
    );
  }

  void _showInstallDialog(BuildContext context, PWAService pwaService) {
    showDialog(
      context: context,
      builder: (context) => PWAInstallDialog(pwaService: pwaService),
    );
  }
}

/// Dialog for PWA installation
class PWAInstallDialog extends StatefulWidget {
  const PWAInstallDialog({
    super.key,
    required this.pwaService,
  });

  final PWAService pwaService;

  @override
  State<PWAInstallDialog> createState() => _PWAInstallDialogState();
}

class _PWAInstallDialogState extends State<PWAInstallDialog> {
  bool _isInstalling = false;

  @override
  Widget build(BuildContext context) {
    final status = widget.pwaService.installStatus;
    final instructions = PWADetector.getInstallInstructions();

    return AlertDialog(
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0891b2), Color(0xFF0e7490)],
              ),
            ),
            child: const Icon(
              LucideIcons.download,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              instructions['title']!,
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            status.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (status == PWAInstallStatus.manualInstall) ...[
            const SizedBox(height: 16),
            ...(instructions['steps'] as List<String>).map<Widget>((step) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      margin: const EdgeInsets.only(right: 8, top: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0891b2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          '${instructions['steps']!.indexOf(step) + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        step,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        if (status == PWAInstallStatus.canInstall)
          ElevatedButton(
            onPressed: _isInstalling ? null : _handleNativeInstall,
            child: _isInstalling
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Installieren'),
          ),
      ],
    );
  }

  Future<void> _handleNativeInstall() async {
    setState(() => _isInstalling = true);
    
    try {
      await widget.pwaService.showInstallPrompt();
      Navigator.of(context).pop();
    } catch (e) {
      debugPrint('Install error: $e');
    } finally {
      setState(() => _isInstalling = false);
    }
  }
}
