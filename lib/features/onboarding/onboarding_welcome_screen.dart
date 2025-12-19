import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../theme/app_colors.dart';

/// Stage 1: Welcome Intro Screen
/// Simple welcome message, no consent required - just introduces the app
class OnboardingWelcomeScreen extends StatelessWidget {
  const OnboardingWelcomeScreen({super.key});

  static const routeName = '/onboarding/welcome';

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;
    final subtextColor = isDark ? textGray : lightTextSecondary;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) SystemNavigator.pop();
      },
      child: GlassScaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Spacer(flex: 2),
                
                // App Icon with pill design
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        electricCyan.withValues(alpha: 0.3),
                        electricCyan.withValues(alpha: 0.1),
                      ],
                    ),
                    border: Border.all(
                      color: electricCyan.withValues(alpha: 0.6),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.medical_services_rounded,
                    size: 48,
                    color: electricCyan,
                  ),
                ),
                const SizedBox(height: 28),
                
                // Welcome Title
                Text(
                  copy.appTitle,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                
                // Tagline
                Text(
                  copy.onboardingWelcomeDesc,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: subtextColor,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Feature highlights
                _buildFeatureItem(
                  icon: Icons.inventory_2_outlined,
                  text: copy.onboardingFeature1,
                  textColor: subtextColor,
                ),
                const SizedBox(height: 12),
                _buildFeatureItem(
                  icon: Icons.family_restroom,
                  text: copy.onboardingFeature2,
                  textColor: subtextColor,
                ),
                const SizedBox(height: 12),
                _buildFeatureItem(
                  icon: Icons.notifications_active_outlined,
                  text: copy.onboardingFeature3,
                  textColor: subtextColor,
                ),
                
                const Spacer(flex: 3),
                
                // Get Started Button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed('/onboarding/disclaimer');
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: electricCyan,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      copy.onboardingGetStarted,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String text,
    required Color textColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: electricCyan.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: electricCyan),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 13, color: textColor),
          ),
        ),
      ],
    );
  }
}
