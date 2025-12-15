import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/session_state.dart';
import '../../theme/app_colors.dart';

/// Stage 1: Welcome Screen
/// Next → Stage 2, Back → Exit app
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const routeName = '/welcome';

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;
    final subtextColor = isDark ? textGray : lightTextSecondary;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          // System back → minimize app
          SystemNavigator.pop();
        }
      },
      child: GlassScaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                
                // App Icon/Logo
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: electricCyan.withValues(alpha: 0.15),
                    border: Border.all(
                      color: electricCyan.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.temple_buddhist,
                    size: 64,
                    color: electricCyan,
                  ),
                ),
                const SizedBox(height: 32),
                
                // Welcome Title
                Text(
                  copy.onboardingWelcome,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                
                // App Description
                Text(
                  copy.onboardingWelcomeDesc,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: subtextColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const Spacer(),
                
                // Features list
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _FeatureItem(
                        icon: Icons.explore,
                        text: copy.onboardingFeature1,
                        textColor: textColor,
                      ),
                      const SizedBox(height: 12),
                      _FeatureItem(
                        icon: Icons.history,
                        text: copy.onboardingFeature2,
                        textColor: textColor,
                      ),
                      const SizedBox(height: 12),
                      _FeatureItem(
                        icon: Icons.favorite,
                        text: copy.onboardingFeature3,
                        textColor: textColor,
                      ),
                    ],
                  ),
                ),
                
                const Spacer(),
                
                // Next Button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final session = SessionStateScope.of(context);
                      session.completeWelcome();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: electricCyan,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(copy.commonNext),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.text,
    required this.textColor,
  });

  final IconData icon;
  final String text;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: electricCyan, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: textColor),
          ),
        ),
      ],
    );
  }
}
