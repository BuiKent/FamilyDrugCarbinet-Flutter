import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/session_state.dart';
import '../../theme/app_colors.dart';

/// Stage 4: Rate & Support Screen
/// Matches Kotlin layout: Ready title, description, Rate App button + Get Started button
class RateScreen extends StatelessWidget {
  const RateScreen({super.key});

  static const routeName = '/rate';

  Future<void> _openPlayStoreAndComplete(BuildContext context) async {
    const url = 'https://play.google.com/store/apps/details?id=com.superkent.familydrugcarbinet';
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      // Ignore
    }
    // Complete onboarding after opening Play Store
    if (context.mounted) {
      final session = SessionStateScope.of(context);
      await session.completeOnboarding();
    }
  }

  Future<void> _completeOnboarding(BuildContext context) async {
    final session = SessionStateScope.of(context);
    await session.completeOnboarding();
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
              
              // Content in GlassCard (matching Kotlin)
              GlassCard(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Text(
                      copy.onboardingReadyTitle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: electricCyan,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    
                    // Description
                    Text(
                      copy.onboardingReadyDesc,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: subtextColor,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              // Buttons (matching Kotlin layout)
              Column(
                children: [
                  // Rate App - OutlinedButton (cyan border)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => _openPlayStoreAndComplete(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: electricCyan,
                        side: const BorderSide(color: electricCyan),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(copy.rateApp),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Get Started - FilledButton (orange background)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => _completeOnboarding(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: electricOrange,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(copy.onboardingAction),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
