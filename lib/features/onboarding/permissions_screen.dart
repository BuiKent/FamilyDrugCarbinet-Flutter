import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../home/home_shell.dart';

/// Stage 2: Permissions Screen with notification permission request
/// Simplified to just notification permission for medication reminders
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  static const routeName = '/permissions';

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  bool _notificationGranted = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final status = await Permission.notification.status;
    setState(() => _notificationGranted = status.isGranted);
  }

  Future<void> _requestPermission() async {
    final status = await Permission.notification.request();
    setState(() => _notificationGranted = status.isGranted);
  }

  Future<void> _finishOnboarding() async {
    final appState = AppStateScope.of(context);
    await appState.setPermissionsCompleted();
    await appState.setOnboardingCompleted();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed(HomeShell.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;
    final subtextColor = isDark ? textGray : lightTextSecondary;

    return GlassScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              
              // Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: electricOrange.withValues(alpha: 0.15),
                  border: Border.all(color: electricOrange.withValues(alpha: 0.5), width: 2),
                ),
                child: const Icon(Icons.notifications_active, size: 48, color: electricOrange),
              ),
              const SizedBox(height: 32),
              
              // Title
              Text(
                copy.onboardingNotificationsTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              
              // Description
              Text(
                copy.onboardingNotificationsDesc,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: subtextColor,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              const Spacer(),
              
              // Status card
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      _notificationGranted ? Icons.check_circle : Icons.info_outline,
                      color: _notificationGranted ? Colors.green : electricCyan,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _notificationGranted
                            ? copy.permissionsGranted
                            : copy.permissionsOptional,
                        style: TextStyle(color: textColor),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Action buttons
              Row(
                children: [
                  if (!_notificationGranted)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _requestPermission,
                        child: Text(copy.permissionsEnable),
                      ),
                    ),
                  if (!_notificationGranted) const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _finishOnboarding,
                      style: FilledButton.styleFrom(
                        backgroundColor: electricCyan,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(_notificationGranted ? copy.commonContinue : copy.permissionsSkip),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
