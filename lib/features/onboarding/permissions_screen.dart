import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/session_state.dart';
import '../../theme/app_colors.dart';

/// Stage 3: Permissions Screen with 3 separate pages
/// Page 0: Notification Permission
/// Page 1: Microphone Permission  
/// Page 2: Location Permission
/// 
/// UI Pattern: Just "Next" button that triggers system permission dialog
/// No separate Allow/Skip buttons - matches Kotlin implementation
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  static const routeName = '/permissions';

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _goToPage(_currentPage - 1);
    }
  }

  Future<void> _onNextPressed() async {
    // Request permission based on current page, then navigate
    switch (_currentPage) {
      case 0:
        await Permission.notification.request();
        _goToPage(1);
        break;
      case 1:
        await Permission.microphone.request();
        _goToPage(2);
        break;
      case 2:
        await Permission.location.request();
        await _finishPermissions();
        break;
    }
  }

  Future<void> _finishPermissions() async {
    final session = SessionStateScope.of(context);
    await session.completePermissions();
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
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Title
              Text(
                copy.permissionsTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                copy.permissionsDesc,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: subtextColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              
              // Page content - informational only, no buttons inside
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  physics: const NeverScrollableScrollPhysics(), // Only navigate via buttons
                  children: [
                    _PermissionInfoPage(
                      icon: Icons.notifications_active,
                      iconColor: electricOrange,
                      title: copy.onboardingNotificationsTitle,
                      description: copy.onboardingNotificationsDesc,
                      textColor: textColor,
                      subtextColor: subtextColor,
                    ),
                    _PermissionInfoPage(
                      icon: Icons.mic,
                      iconColor: electricPurple,
                      title: copy.onboardingMicrophoneTitle,
                      description: copy.onboardingMicrophoneDesc,
                      textColor: textColor,
                      subtextColor: subtextColor,
                    ),
                    _PermissionInfoPage(
                      icon: Icons.location_on,
                      iconColor: electricCyan,
                      title: copy.onboardingLocationTitle,
                      description: copy.onboardingLocationDesc,
                      textColor: textColor,
                      subtextColor: subtextColor,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Page indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) => Container(
                  width: i == _currentPage ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: i == _currentPage 
                        ? electricCyan 
                        : (isDark ? Colors.white30 : Colors.black26),
                    borderRadius: BorderRadius.circular(4),
                  ),
                )),
              ),
              
              const SizedBox(height: 16),
              
              // Navigation buttons - Next triggers permission
              Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousPage,
                        child: Text(copy.back),
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _onNextPressed,
                      child: Text(copy.next),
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

/// Information-only permission page (no buttons inside card)
class _PermissionInfoPage extends StatelessWidget {
  const _PermissionInfoPage({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.textColor,
    required this.subtextColor,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final Color textColor;
  final Color subtextColor;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 80),
          const SizedBox(height: 32),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: subtextColor,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
