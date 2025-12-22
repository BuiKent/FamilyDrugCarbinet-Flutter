import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/settings_tile.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/app_state.dart';
import '../../data/database/app_database.dart';
import '../../theme/app_colors.dart';
import '../premium/premium_screen.dart';
import '../about/about_screen.dart';

/// Settings Screen - Simplified for local-only mode (no auth)
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static const routeName = '/settings';

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  bool _notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkNotificationPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _checkNotificationPermission();
      });
    }
  }

  Future<void> _checkNotificationPermission() async {
    final status = await Permission.notification.status;
    if (mounted) {
      setState(() => _notificationsEnabled = status.isGranted);
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    if (value) {
      final status = await Permission.notification.request();
      if (mounted) {
        setState(() => _notificationsEnabled = status.isGranted);
      }
      if (!status.isGranted) {
        _openNotificationSettings();
      }
    } else {
      _openNotificationSettings();
    }
  }

  Future<void> _openNotificationSettings() async {
    const platform = MethodChannel('com.superkent.familydrugcarbinet/config');
    try {
      await platform.invokeMethod('openNotificationSettings');
    } on PlatformException catch (_) {
      await openAppSettings();
    }
    
    if (mounted) {
      await Future.delayed(const Duration(milliseconds: 500));
      _checkNotificationPermission();
    }
  }

  Future<void> _showDeleteDataDialog(AppLocalizations copy) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(copy.settingsDeleteDataTitle),
        content: Text(copy.settingsDeleteDataMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(copy.dialogCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(copy.settingsDeleteDataConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await AppDatabase.instance.clearAllData();
      final appState = AppStateScope.of(context);
      await appState.resetAll();
    }
  }

  Future<void> _showResetConsentDialog(AppLocalizations copy) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(copy.settingsResetConsentTitle),
        content: Text(copy.settingsResetConsentMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(copy.dialogCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(copy.settingsResetConsentConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final appState = AppStateScope.of(context);
      await appState.resetConsent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final appState = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;
    final subtextColor = isDark ? textGray : lightTextSecondary;

    return GlassScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          copy.settingsTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 100),
        children: [
          // Card 1: Language
          _buildLanguageTile(context, copy, appState, isDark),
          const SizedBox(height: 12),

          // Card 2: Notifications
          SettingsTile(
            icon: Icons.notifications,
            title: copy.settingsNotifications,
            subtitle: _notificationsEnabled
                ? copy.settingsNotificationsEnabled
                : copy.settingsNotificationsDisabled,
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: _toggleNotifications,
            ),
          ),
          
          if (!_notificationsEnabled) ...[
            const SizedBox(height: 12),
            _buildNotificationWarningCard(context, copy, isDark),
          ],
          const SizedBox(height: 12),

          // Card 3: Premium
          _buildPremiumCard(context, copy, isDark),
          const SizedBox(height: 12),

          // Family Members
          SettingsTile(
            icon: Icons.people_outline_rounded,
            title: copy.settingsFamilyMembers,
            subtitle: copy.settingsFamilyMembersDesc,
            showArrow: true,
            onTap: () => Navigator.pushNamed(context, '/family-members'),
          ),
          const SizedBox(height: 12),

          // Emergency Kits
          SettingsTile(
            icon: Icons.backpack_outlined,
            title: copy.settingsEmergencyKits,
            subtitle: copy.settingsEmergencyKitsDesc,
            showArrow: true,
            onTap: () => Navigator.pushNamed(context, '/emergency-kits'),
          ),
          const SizedBox(height: 12),

          // Drug Reference
          SettingsTile(
            icon: Icons.menu_book_outlined,
            title: copy.drugRefTitle,
            subtitle: copy.aboutFeatureReferenceDesc,
            showArrow: true,
            onTap: () => Navigator.pushNamed(context, '/drug-reference'),
          ),
          const SizedBox(height: 12),

          // Card 4: Rate App
          SettingsTile(
            icon: Icons.star_outline,
            title: copy.settingsRateApp,
            subtitle: copy.settingsRateAppDesc,
            showArrow: true,
            onTap: () async {
              final url = Platform.isAndroid
                  ? 'market://details?id=com.superkent.familydrugcarbinet'
                  : 'https://apps.apple.com/app/id6449413204'; // Example ID
              try {
                final uri = Uri.parse(url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } else {
                  // Fallback to web URL if market link fails
                  final webUrl = Platform.isAndroid 
                    ? 'https://play.google.com/store/apps/details?id=com.superkent.familydrugcarbinet'
                    : url;
                  await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
                }
              } catch (_) {}
            },
          ),
          const SizedBox(height: 12),

          // Card 5: Share App
          SettingsTile(
            icon: Icons.share,
            title: copy.settingsShareApp,
            subtitle: copy.settingsShareAppDesc,
            showArrow: true,
            onTap: () {
              final box = context.findRenderObject() as RenderBox?;
              Share.share(
                copy.shareText('com.superkent.familydrugcarbinet'),
                subject: copy.shareSubject,
                sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
              );
            },
          ),
          const SizedBox(height: 12),

          // Card 6: About
          SettingsTile(
            icon: Icons.info_outline,
            title: copy.settingsAbout,
            subtitle: copy.settingsAboutDesc,
            showArrow: true,
            onTap: () => Navigator.of(context).pushNamed(AboutScreen.routeName),
          ),
          const SizedBox(height: 12),

          // Card 7: Privacy Policy
          SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: copy.settingsPrivacyPolicy,
            subtitle: copy.settingsPrivacyPolicyDesc,
            showArrow: true,
            onTap: () async {
              final uri = Uri.parse(copy.privacyPolicyUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
          const SizedBox(height: 12),

          // Card 8: Terms of Service
          SettingsTile(
            icon: Icons.description_outlined,
            title: copy.settingsTermsOfService,
            subtitle: copy.settingsTermsOfServiceDesc,
            showArrow: true,
            onTap: () async {
              final uri = Uri.parse(copy.termsOfServiceUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
          const SizedBox(height: 24),

          // ============ DATA MANAGEMENT SECTION ============
          Text(
            copy.settingsDataManagement,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),

          // Card 9: Reset Consent
          SettingsTile(
            icon: Icons.replay,
            title: copy.settingsResetConsent,
            subtitle: copy.settingsResetConsentDesc,
            showArrow: true,
            onTap: () => _showResetConsentDialog(copy),
          ),
          const SizedBox(height: 12),

          // Card 10: Delete All Data (DANGER)
          SettingsTile(
            icon: Icons.delete_forever,
            iconColor: Colors.red,
            title: copy.settingsDeleteData,
            subtitle: copy.settingsDeleteDataDesc,
            showArrow: true,
            onTap: () => _showDeleteDataDialog(copy),
          ),
          const SizedBox(height: 24),

          // Version footer
          Center(
            child: Text(
              copy.appVersion('1.0.0'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: subtextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(BuildContext context, AppLocalizations copy, AppState appState, bool isDark) {
    final currentLocale = appState.locale?.languageCode ?? 'vi';

    return SettingsTile(
      icon: Icons.language,
      title: copy.settingsLanguage,
      subtitle: currentLocale == 'vi' ? 'Tiếng Việt' : 'English',
      trailing: PopupMenuButton<String>(
        onSelected: (value) async {
          await appState.setLocale(Locale(value));
        },
        itemBuilder: (ctx) => [
          PopupMenuItem(
            value: 'vi',
            child: Row(
              children: [
                const Text('🇻🇳'),
                const SizedBox(width: 8),
                const Text('Tiếng Việt'),
                if (currentLocale == 'vi')
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.check, size: 18, color: Colors.green),
                  ),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'en',
            child: Row(
              children: [
                const Text('🇺🇸'),
                const SizedBox(width: 8),
                const Text('English'),
                if (currentLocale == 'en')
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.check, size: 18, color: Colors.green),
                  ),
              ],
            ),
          ),
        ],
        child: const Icon(Icons.arrow_drop_down),
      ),
    );
  }

  Widget _buildNotificationWarningCard(BuildContext context, AppLocalizations copy, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_rounded, color: Colors.red, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              copy.settingsNotificationsWarning,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumCard(BuildContext context, AppLocalizations copy, bool isDark) {
    final appState = AppStateScope.of(context);
    
    return SettingsTile(
      icon: Icons.workspace_premium,
      iconColor: electricOrange,
      title: appState.isPremium ? copy.settingsPremiumActive : copy.settingsPremium,
      subtitle: appState.isPremium ? copy.settingsPremiumActiveDesc : copy.settingsPremiumDesc,
      showArrow: !appState.isPremium,
      onTap: appState.isPremium ? null : () => Navigator.of(context).pushNamed(PremiumScreen.routeName),
    );
  }
}
