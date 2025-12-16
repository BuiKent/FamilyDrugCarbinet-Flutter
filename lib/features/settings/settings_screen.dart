import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/settings_tile.dart';
import '../../shared/widgets/glass_card.dart';
import '../../state/app_state.dart';
import '../../state/auth_state.dart';
import '../../state/avatar_service.dart';
import '../../theme/app_colors.dart';
import '../premium/premium_screen.dart';
import '../profile/profile_screen.dart';
import '../about/about_screen.dart';

/// Settings Screen matching Kotlin SettingsScreen layout exactly
/// Cards: Account, Language, Notifications, Warning (when disabled), 
///        Premium, Rate, Share, About, Privacy, Terms, Version Footer
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static const routeName = '/settings';

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  bool _notificationsEnabled = false;
  final ImagePicker _picker = ImagePicker();
  final AvatarService _avatarService = AvatarService();

  // Language-aware URLs (placeholder - will be replaced with actual URLs)
  static const _privacyPolicyEn = 'https://example.com/privacy-policy.en.html';
  static const _privacyPolicyVi = 'https://example.com/privacy-policy.vi.html';
  static const _termsOfServiceEn = 'https://example.com/terms-of-service.en.html';
  static const _termsOfServiceVi = 'https://example.com/terms-of-service.vi.html';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _avatarService.addListener(_onAvatarChanged);
    _checkNotificationPermission();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = AuthStateScope.of(context);
      _avatarService.loadAvatar(auth.profile?.email);
    });
  }

  @override
  void dispose() {
    _avatarService.removeListener(_onAvatarChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onAvatarChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkNotificationPermission();
    }
  }

  Future<void> _checkNotificationPermission() async {
    final status = await Permission.notification.status;
    if (mounted) {
      setState(() => _notificationsEnabled = status.isGranted);
    }
  }

  Future<bool> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.photos.request();
      return status.isGranted || status.isLimited;
    }
    return true;
  }

  Future<void> _pickAvatar() async {
    final auth = AuthStateScope.of(context);
    final copy = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(copy.settingsAvatarCamera),
              onTap: () async {
                Navigator.pop(ctx);
                if (!await _requestCameraPermission()) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(copy.permissionCameraRequired)),
                    );
                  }
                  return;
                }
                final image = await _picker.pickImage(source: ImageSource.camera);
                if (image != null && auth.profile?.email != null) {
                  await _avatarService.saveAvatar(auth.profile!.email, File(image.path));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(copy.settingsAvatarGallery),
              onTap: () async {
                Navigator.pop(ctx);
                if (!await _requestStoragePermission()) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(copy.permissionStorageRequired)),
                    );
                  }
                  return;
                }
                final image = await _picker.pickImage(source: ImageSource.gallery);
                if (image != null && auth.profile?.email != null) {
                  await _avatarService.saveAvatar(auth.profile!.email, File(image.path));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleNotifications(bool value) async {
    if (value) {
      final status = await Permission.notification.request();
      if (mounted) {
        setState(() => _notificationsEnabled = status.isGranted);
      }
    } else {
      // Open notification settings directly (not general settings)
      await _openNotificationSettings();
    }
  }

  Future<void> _openNotificationSettings() async {
    // Try to open notification settings directly
    const channel = MethodChannel('app.channel.shared.data');
    try {
      await channel.invokeMethod('openNotificationSettings');
    } catch (_) {
      // Fallback to app settings
      await openAppSettings();
    }
  }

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
    final appState = AppStateScope.of(context);
    final auth = AuthStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;
    final subtextColor = isDark ? textGray : lightTextSecondary;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(
          left: 16, right: 16, top: 16, bottom: 100,
        ),
        children: [
          // Title
          Text(
            copy.settingsTitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 16),

          // Card 1: Account
          SettingsAccountCard(
            name: auth.isAuthenticated
                ? (auth.profile?.name.isNotEmpty == true
                    ? auth.profile!.name
                    : auth.profile?.email ?? copy.profileTitle)
                : copy.profileTitle,
            email: auth.isAuthenticated ? auth.profile?.email : null,
            isAuthenticated: auth.isAuthenticated,
            editLabel: copy.profileTitle,
            signOutLabel: copy.settingsLogout,
            onEditProfile: () => Navigator.of(context).pushNamed(ProfileScreen.routeName),
            onSignOut: () => auth.signOut(),
            avatarWidget: GestureDetector(
              onTap: auth.isAuthenticated ? _pickAvatar : null,
              child: Stack(
                key: ValueKey(_avatarService.version),
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark ? glassWhite : Colors.white,
                      border: Border.all(
                        color: isDark ? Colors.white24 : Colors.black12,
                      ),
                      image: _avatarService.avatarFile != null
                          ? DecorationImage(
                              image: FileImage(_avatarService.avatarFile!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _avatarService.avatarFile == null
                        ? Icon(Icons.person, size: 36, color: subtextColor)
                        : null,
                  ),
                  if (auth.isAuthenticated)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: electricCyan,
                          shape: BoxShape.circle,
                          border: Border.all(color: isDark ? voidBlack : Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt, size: 12, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Card 2: Language
          _buildLanguageTile(context, copy, appState, isDark),
          const SizedBox(height: 16),

          // Card 3: Notifications
          SettingsSwitchTile(
            icon: Icons.notifications,
            title: copy.settingsNotifications,
            subtitle: copy.onboardingNotificationsDesc,
            value: _notificationsEnabled,
            onChanged: _toggleNotifications,
          ),

          // Warning card when notifications disabled (matching Kotlin)
          if (!_notificationsEnabled) ...[
            const SizedBox(height: 12),
            _buildNotificationWarningCard(context, copy, isDark),
          ],
          const SizedBox(height: 16),

          // Card 4: Premium (with orange border like Kotlin)
          _buildPremiumCard(context, copy, isDark),
          const SizedBox(height: 16),

          // Card 5: Rate App
          SettingsTile(
            icon: Icons.star,
            title: copy.settingsRateApp,
            subtitle: copy.settingsRateAppDesc,
            showArrow: true,
            onTap: () async {
              final uri = Uri.parse(
                'https://play.google.com/store/apps/details?id=com.superkent.familydrugcarbinet',
              );
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
          const SizedBox(height: 16),

          // Card 6: Share App
          SettingsTile(
            icon: Icons.share,
            title: copy.settingsShareApp,
            subtitle: copy.settingsShareAppDesc,
            showArrow: true,
            onTap: () {
              SharePlus.instance.share(
                ShareParams(
                  text: 'Check out Family Drug Carbinet: https://play.google.com/store/apps/details?id=com.superkent.familydrugcarbinet',
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Card 7: About
          SettingsTile(
            icon: Icons.info_outline,
            title: copy.settingsAbout,
            subtitle: copy.settingsAboutDesc,
            showArrow: true,
            onTap: () => Navigator.of(context).pushNamed(AboutScreen.routeName),
          ),
          const SizedBox(height: 16),

          // Card 8: Privacy Policy (language-aware link)
          SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: copy.settingsPrivacyPolicy,
            subtitle: copy.settingsPrivacyPolicyDesc,
            showArrow: true,
            onTap: () async {
              final url = _getPrivacyUrl(context);
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
          const SizedBox(height: 16),

          // Card 9: Terms of Service (language-aware link)
          SettingsTile(
            icon: Icons.description_outlined,
            title: copy.settingsTermsOfService,
            subtitle: copy.settingsTermsOfServiceDesc,
            showArrow: true,
            onTap: () async {
              final url = _getTermsUrl(context);
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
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

  /// Language tile with dropdown
  Widget _buildLanguageTile(
    BuildContext context,
    AppLocalizations copy,
    AppState appState,
    bool isDark,
  ) {
    final textColor = isDark ? textWhite : lightTextPrimary;
    final iconColor = isDark ? electricCyan : lightElectricCyan;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.translate, color: iconColor, size: 24),
          const SizedBox(width: 12),
          Text(
            copy.settingsLanguage,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: textColor,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? glassWhite : Colors.white70,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: iconColor.withValues(alpha: 0.5)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<Locale?>(
                value: appState.locale,
                isDense: true,
                items: [
                  DropdownMenuItem(value: null, child: Text(copy.settingsLanguageSystem)),
                  DropdownMenuItem(value: const Locale('en'), child: Text(copy.settingsLanguageEnglish)),
                  DropdownMenuItem(value: const Locale('vi'), child: Text(copy.settingsLanguageVietnamese)),
                ],
                onChanged: appState.setLocale,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Notification warning card (red border like Kotlin)
  Widget _buildNotificationWarningCard(BuildContext context, AppLocalizations copy, bool isDark) {
    final textColor = isDark ? textWhite : lightTextPrimary;
    
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: Theme.of(context).colorScheme.error, // Match Kotlin
      borderAlpha: 0.6, // Match Kotlin: .copy(alpha = 0.6f)
      child: Row(
        children: [
          Icon(Icons.warning, color: Theme.of(context).colorScheme.error, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  copy.settingsNotificationsDisabledTitle,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  copy.settingsNotificationsDisabledDesc,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: textColor.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Premium card with orange border (like Kotlin)
  Widget _buildPremiumCard(BuildContext context, AppLocalizations copy, bool isDark) {
    final textColor = isDark ? textWhite : lightTextPrimary;
    final subtextColor = isDark ? textGray : lightTextSecondary;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: electricOrange, // Match Kotlin: ElectricOrange
      borderAlpha: 0.5, // Match Kotlin: .copy(alpha = 0.5f)
      onTap: () => Navigator.of(context).pushNamed(PremiumScreen.routeName),
      child: Row(
        children: [
          const Icon(Icons.workspace_premium, color: electricOrange, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  copy.settingsGoPremium,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
                Text(
                  copy.settingsGoPremiumDesc,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: subtextColor,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, color: subtextColor, size: 16),
        ],
      ),
    );
  }
}
