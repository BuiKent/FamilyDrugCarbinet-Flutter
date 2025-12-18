import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import 'permissions_screen.dart';

/// Stage 1: Welcome Screen with Medical Disclaimer
/// This is the first screen user sees - must accept disclaimer to proceed
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  static const routeName = '/welcome';

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _hasReadDisclaimer = false;
  bool _hasAgreedToTerms = false;
  bool _hasGivenHealthConsent = false;

  bool get _canProceed => _hasReadDisclaimer && _hasAgreedToTerms && _hasGivenHealthConsent;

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
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        
                        // App Icon
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: electricCyan.withValues(alpha: 0.15),
                            border: Border.all(color: electricCyan.withValues(alpha: 0.5), width: 2),
                          ),
                          child: const Icon(Icons.medical_services, size: 40, color: electricCyan),
                        ),
                        const SizedBox(height: 20),
                        
                        // Title
                        Text(
                          copy.onboardingWelcome,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        
                        Text(
                          copy.onboardingWelcomeDesc,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: subtextColor),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),

                        // Medical Disclaimer Card (REQUIRED)
                        GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    copy.onboardingDisclaimerTitle,
                                    style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                copy.onboardingDisclaimerText,
                                style: TextStyle(fontSize: 13, color: subtextColor, height: 1.5),
                              ),
                              const SizedBox(height: 12),
                              _ConsentCheckbox(
                                value: _hasReadDisclaimer,
                                label: copy.onboardingDisclaimerCheckbox,
                                textColor: textColor,
                                onChanged: (v) => setState(() => _hasReadDisclaimer = v ?? false),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Terms & Privacy Card (REQUIRED)
                        GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.privacy_tip, color: electricCyan, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    copy.onboardingConsentTitle,
                                    style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                copy.onboardingConsentText,
                                style: TextStyle(fontSize: 13, color: subtextColor, height: 1.5),
                              ),
                              const SizedBox(height: 12),
                              _ConsentCheckbox(
                                value: _hasAgreedToTerms,
                                label: copy.onboardingTermsCheckbox,
                                textColor: textColor,
                                onChanged: (v) => setState(() => _hasAgreedToTerms = v ?? false),
                              ),
                              const SizedBox(height: 8),
                              _ConsentCheckbox(
                                value: _hasGivenHealthConsent,
                                label: copy.onboardingHealthConsentCheckbox,
                                textColor: textColor,
                                onChanged: (v) => setState(() => _hasGivenHealthConsent = v ?? false),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Next Button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _canProceed ? () async {
                      final appState = AppStateScope.of(context);
                      await appState.setDisclaimerRead();
                      await appState.setHealthDataConsent(agreedToTerms: true);
                      if (context.mounted) {
                        Navigator.of(context).pushReplacementNamed(PermissionsScreen.routeName);
                      }
                    } : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: electricCyan,
                      foregroundColor: Colors.black,
                      disabledBackgroundColor: Colors.grey.withValues(alpha: 0.3),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(copy.commonNext),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsentCheckbox extends StatelessWidget {
  const _ConsentCheckbox({
    required this.value,
    required this.label,
    required this.textColor,
    required this.onChanged,
  });

  final bool value;
  final String label;
  final Color textColor;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: electricCyan,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () => onChanged(!value),
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: textColor),
            ),
          ),
        ),
      ],
    );
  }
}
