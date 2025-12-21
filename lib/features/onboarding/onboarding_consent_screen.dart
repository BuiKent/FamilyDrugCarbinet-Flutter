import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import 'permissions_screen.dart';

/// Stage 3: Health Data & Privacy Consent Screen
class OnboardingConsentScreen extends StatefulWidget {
  const OnboardingConsentScreen({super.key});

  static const routeName = '/onboarding/consent';

  @override
  State<OnboardingConsentScreen> createState() => _OnboardingConsentScreenState();
}

class _OnboardingConsentScreenState extends State<OnboardingConsentScreen> {
  bool _hasAgreedToTerms = false;
  bool _hasGivenHealthConsent = false;

  bool get _canProceed => _hasAgreedToTerms && _hasGivenHealthConsent;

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
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 32),
                      
                      // Privacy Icon
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: electricCyan.withValues(alpha: 0.1),
                          border: Border.all(
                            color: electricCyan.withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.privacy_tip_rounded,
                          size: 40,
                          color: electricCyan,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Title
                      Text(
                        copy.onboardingConsentTitle,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // Consent Card
                      GlassCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              copy.onboardingConsentText,
                              style: TextStyle(
                                fontSize: 14,
                                color: subtextColor,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _ConsentCheckbox(
                              value: _hasAgreedToTerms,
                              label: copy.onboardingTermsCheckbox,
                              textColor: textColor,
                              onChanged: (v) => setState(() => _hasAgreedToTerms = v ?? false),
                            ),
                            const SizedBox(height: 16),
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
                  child: Text(
                    copy.commonNext,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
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
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: value,
                onChanged: onChanged,
                activeColor: electricCyan,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 14, color: textColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
