import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../home/home_shell.dart';

/// Stage 5: Final Onboarding Screen
/// Matching Kotlin Page 3: Ready to Start, Legal Links, Rate UI, and Orange CTA
class OnboardingFinalScreen extends StatelessWidget {
  const OnboardingFinalScreen({super.key});

  static const routeName = '/onboarding/final';

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      // Could not launch URL
    }
  }

  Future<void> _finishOnboarding(BuildContext context) async {
    final appState = AppStateScope.of(context);
    await appState.setPermissionsCompleted(); // Catch-all if coming from notification
    await appState.setOnboardingCompleted();
    if (context.mounted) {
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
              
              // App Icon with Glow
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: electricCyan.withValues(alpha: 0.1),
                  boxShadow: [
                    BoxShadow(
                      color: electricCyan.withValues(alpha: 0.2),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 64,
                  color: electricCyan,
                ),
              ),
              const SizedBox(height: 32),
              
              // Title
              Text(
                copy.onboardingReadyTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              
              // Description
              Text(
                copy.onboardingReadyDesc,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: subtextColor,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              const Spacer(),
              
              // Legal Agreement Text (Clickable)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _buildLegalAgreement(context, copy, subtextColor),
              ),
              
              const SizedBox(height: 12),
              
              // Action buttons (Match Kotlin)
              Column(
                children: [
                  // Rate App button (Outlined)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        // Rate app logic would go here, for now just finish and go home
                        _finishOnboarding(context);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: electricCyan),
                        foregroundColor: electricCyan,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(copy.rateApp),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Get Started button (Orange Filled)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => _finishOnboarding(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: electricOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                      ),
                      child: Text(
                        copy.onboardingGetStarted,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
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

  Widget _buildLegalAgreement(BuildContext context, AppLocalizations copy, Color subtextColor) {
    // String template: "By continuing, you agree to our {privacyPolicy} and {termsOfService}"
    final fullText = copy.onboardingLegalAgreement(copy.privacyPolicy, copy.termsOfService);
    final privacyText = copy.privacyPolicy;
    final termsText = copy.termsOfService;
    
    final privacyIndex = fullText.indexOf(privacyText);
    final termsIndex = fullText.indexOf(termsText);
    
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: TextStyle(
          color: subtextColor.withValues(alpha: 0.8),
          fontSize: 12,
          height: 1.4,
        ),
        children: [
          TextSpan(text: fullText.substring(0, privacyIndex)),
          TextSpan(
            text: privacyText,
            style: const TextStyle(color: electricCyan, fontWeight: FontWeight.w500),
            recognizer: TapGestureRecognizer()
              ..onTap = () => _launchUrl(copy.privacyPolicyUrl),
          ),
          TextSpan(text: fullText.substring(privacyIndex + privacyText.length, termsIndex)),
          TextSpan(
            text: termsText,
            style: const TextStyle(color: electricCyan, fontWeight: FontWeight.w500),
            recognizer: TapGestureRecognizer()
              ..onTap = () => _launchUrl(copy.termsOfServiceUrl),
          ),
          TextSpan(text: fullText.substring(termsIndex + termsText.length)),
        ],
      ),
    );
  }
}
