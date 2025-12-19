import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import 'permissions_screen.dart';

/// Stage 2: Disclaimer & Consent Screen
/// Combined medical disclaimer and terms/privacy with red pill theme
class DisclaimerScreen extends StatefulWidget {
  const DisclaimerScreen({super.key});

  static const routeName = '/onboarding/disclaimer';

  @override
  State<DisclaimerScreen> createState() => _DisclaimerScreenState();
}

class _DisclaimerScreenState extends State<DisclaimerScreen> {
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
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        
                        // Red Pill Icon
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.red.withValues(alpha: 0.15),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.5),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.medication_rounded,
                            size: 32,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Title
                        Text(
                          copy.onboardingDisclaimerTitle,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),

                        // Combined Disclaimer & Terms Card
                        GlassCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Medical Disclaimer Section
                              Row(
                                children: [
                                  Icon(Icons.warning_amber, color: Colors.orange, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      copy.disclaimerMedicalTitle,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                copy.onboardingDisclaimerText,
                                style: TextStyle(fontSize: 12, color: subtextColor, height: 1.4),
                              ),
                              const SizedBox(height: 10),
                              _ConsentCheckbox(
                                value: _hasReadDisclaimer,
                                label: copy.onboardingDisclaimerCheckbox,
                                textColor: textColor,
                                onChanged: (v) => setState(() => _hasReadDisclaimer = v ?? false),
                              ),
                              
                              const Divider(height: 20),
                              
                              // Terms & Privacy Section
                              Row(
                                children: [
                                  Icon(Icons.privacy_tip, color: electricCyan, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      copy.onboardingConsentTitle,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                copy.onboardingConsentText,
                                style: TextStyle(fontSize: 12, color: subtextColor, height: 1.4),
                              ),
                              const SizedBox(height: 10),
                              _ConsentCheckbox(
                                value: _hasAgreedToTerms,
                                label: copy.onboardingTermsCheckbox,
                                textColor: textColor,
                                onChanged: (v) => setState(() => _hasAgreedToTerms = v ?? false),
                              ),
                              const SizedBox(height: 6),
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
                
                const SizedBox(height: 14),
                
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
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
          width: 22,
          height: 22,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: electricCyan,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () => onChanged(!value),
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: textColor),
            ),
          ),
        ),
      ],
    );
  }
}
