import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Shared Terms Agreement widget used in LoginScreen, RegisterScreen, etc.
/// Changing URLs or text here will update all places using this widget.
class TermsAgreementText extends StatelessWidget {
  const TermsAgreementText({
    super.key,
    required this.subtextColor,
  });

  final Color subtextColor;

  // Language-aware URLs - update these when real URLs are available
  static const _privacyPolicyEn = 'https://example.com/privacy-policy.en.html';
  static const _privacyPolicyVi = 'https://example.com/privacy-policy.vi.html';
  static const _termsOfServiceEn = 'https://example.com/terms-of-service.en.html';
  static const _termsOfServiceVi = 'https://example.com/terms-of-service.vi.html';

  String _getPrivacyUrl(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return locale.languageCode == 'vi' ? _privacyPolicyVi : _privacyPolicyEn;
  }

  String _getTermsUrl(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return locale.languageCode == 'vi' ? _termsOfServiceVi : _termsOfServiceEn;
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        Text(
          copy.onboardingTermsPrefix,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: subtextColor,
          ),
        ),
        InkWell(
          onTap: () async {
            final uri = Uri.parse(_getTermsUrl(context));
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
          child: Text(
            copy.settingsTermsOfService,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: electricCyan,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
        Text(
          ' & ',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: subtextColor,
          ),
        ),
        InkWell(
          onTap: () async {
            final uri = Uri.parse(_getPrivacyUrl(context));
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
          child: Text(
            copy.settingsPrivacyPolicy,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: electricCyan,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
