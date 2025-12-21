import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';

/// Stage 2: Medical Disclaimer Screen
/// Dedicated screen for the safety notice with a red pill theme
class OnboardingMedicalScreen extends StatefulWidget {
  const OnboardingMedicalScreen({super.key});

  static const routeName = '/onboarding/medical';

  @override
  State<OnboardingMedicalScreen> createState() => _OnboardingMedicalScreenState();
}

class _OnboardingMedicalScreenState extends State<OnboardingMedicalScreen> {
  bool _hasReadDisclaimer = false;

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;
    final subtextColor = isDark ? textGray : lightTextSecondary;

    return GlassScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 32),
                      
                      // Red Pill Icon
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red.withValues(alpha: 0.1),
                          border: Border.all(
                            color: Colors.red.withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.medication_rounded,
                          size: 40,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Title
                      Text(
                        copy.onboardingDisclaimerTitle,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // Medical Disclaimer Card
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 24),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    copy.disclaimerMedicalTitle,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              copy.onboardingDisclaimerText,
                              style: TextStyle(
                                fontSize: 14,
                                color: subtextColor,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _ConsentCheckbox(
                              value: _hasReadDisclaimer,
                              label: copy.onboardingDisclaimerCheckbox,
                              textColor: textColor,
                              onChanged: (v) => setState(() => _hasReadDisclaimer = v ?? false),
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
                  onPressed: _hasReadDisclaimer ? () async {
                    final appState = AppStateScope.of(context);
                    await appState.setDisclaimerRead();
                    if (context.mounted) {
                      Navigator.of(context).pushReplacementNamed('/onboarding/consent');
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
