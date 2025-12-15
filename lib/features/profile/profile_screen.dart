import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_avatar.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../shared/widgets/glass_text_field.dart';
import '../../state/auth_state.dart';
import '../../state/avatar_service.dart';
import '../../state/session_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';

/// Profile Screen with simplified glass UI
/// Single border per field, consistent glass styling for all elements
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = '/profile';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _occupationController = TextEditingController();
  final _ageController = TextEditingController();
  String _gender = '';
  
  bool _isLoading = false;
  bool _showDeleteDialog = false;
  final ImagePicker _picker = ImagePicker();
  final AvatarService _avatarService = AvatarService();

  @override
  void initState() {
    super.initState();
    _avatarService.addListener(_onAvatarChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = AuthStateScope.of(context);
      if (auth.profile != null) {
        _nameController.text = auth.profile!.name;
        _occupationController.text = auth.profile!.occupation ?? '';
        _gender = auth.profile!.gender ?? '';
        _ageController.text = auth.profile!.age ?? '';
        _avatarService.loadAvatar(auth.profile!.email);
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _avatarService.removeListener(_onAvatarChanged);
    _nameController.dispose();
    _occupationController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _onAvatarChanged() {
    if (mounted) setState(() {});
  }

  Future<bool> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<bool> _requestStoragePermission() async {
    // Android 13+ uses READ_MEDIA_IMAGES, older uses READ_EXTERNAL_STORAGE
    if (Platform.isAndroid) {
      final Permission permission = await _getStoragePermission();
      final status = await permission.request();
      return status.isGranted || status.isLimited;
    }
    return true;
  }

  Future<Permission> _getStoragePermission() async {
    // Android 13 (API 33) and above use photos permission
    return Permission.photos;
  }

  Future<void> _pickAvatar() async {
    final copy = AppLocalizations.of(context)!;
    final auth = AuthStateScope.of(context);
    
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
                // Request camera permission
                if (!await _requestCameraPermission()) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Camera permission required')),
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
                // Request storage permission
                if (!await _requestStoragePermission()) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Storage permission required')),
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

  /// Show styled glass snackbar
  void _showGlassSnackBar(String message, {bool isSuccess = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: isSuccess ? electricCyan : Colors.red,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(color: Colors.white))),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: voidBlack.withValues(alpha: 0.9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _save() async {
    final auth = AuthStateScope.of(context);
    if (auth.profile == null) return;

    setState(() => _isLoading = true);
    try {
      final updated = auth.profile!.copyWith(
        name: _nameController.text.trim(),
        occupation: _occupationController.text.trim(),
        gender: _gender,
        age: _ageController.text.trim(), // Save age
      );
      await auth.updateProfile(updated);
      if (mounted) {
        final copy = AppLocalizations.of(context)!;
        _showGlassSnackBar(copy.profileSave);
        // Stay on profile screen - don't navigate
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showDeleteConfirmation() {
    setState(() => _showDeleteDialog = true);
  }

  Future<void> _deleteAccount() async {
    final session = SessionStateScope.of(context);
    setState(() => _showDeleteDialog = false);
    await session.deleteAccount();
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final auth = AuthStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;
    final inputBgColor = isDark 
        ? Colors.white.withValues(alpha: 0.05) 
        : Colors.white.withValues(alpha: 0.7);

    final genderOptions = [
      ('male', copy.profileGenderMale),
      ('female', copy.profileGenderFemale),
      ('other', copy.profileGenderOther),
      ('declined', copy.profileGenderPreferNotToSay),
    ];

    return GlassScaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.arrow_back, color: textColor),
                      ),
                      Text(
                        copy.profileTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    children: [
                      // Avatar centered - using GlassAvatar with upload
                      Center(
                        child: GlassAvatar(
                          key: ValueKey(_avatarService.version),
                          imageFile: _avatarService.avatarFile,
                          icon: Icons.manage_accounts,
                          size: AvatarSize.extraLarge,
                          showEditBadge: true,
                          onTap: _pickAvatar,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Name field - using GlassTextField
                      GlassTextField(
                        controller: _nameController,
                        hint: copy.fieldName,
                      ),
                      const SizedBox(height: 12),

                      // Email field - readonly
                      GlassTextField(
                        controller: TextEditingController(text: auth.profile?.email ?? ''),
                        hint: copy.fieldEmail,
                        enabled: false,
                        readOnly: true,
                      ),
                      const SizedBox(height: 12),

                      // Gender dropdown & Age row
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: _buildGlassDropdown(
                              value: _gender.isNotEmpty ? _gender : null,
                              label: copy.profileGenderLabel,
                              items: genderOptions,
                              textColor: textColor,
                              bgColor: inputBgColor,
                              onChanged: (value) => setState(() => _gender = value ?? ''),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: GlassTextField(
                              controller: _ageController,
                              hint: copy.profileAgeLabel,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Occupation field
                      GlassTextField(
                        controller: _occupationController,
                        hint: copy.profileJobLabel,
                      ),
                      const SizedBox(height: 24),

                      // Save button
                      FilledButton(
                        onPressed: _isLoading ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: electricCyan,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                              )
                            : Text(copy.profileSave),
                      ),
                      const SizedBox(height: 16),

                      // Sign Out button
                      FilledButton.icon(
                        onPressed: () {
                          final session = SessionStateScope.of(context);
                          session.signOut();
                        },
                        icon: const Icon(Icons.logout),
                        label: Text(copy.settingsLogout),
                        style: FilledButton.styleFrom(
                          backgroundColor: electricOrange,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Delete Account button
                      TextButton.icon(
                        onPressed: _showDeleteConfirmation,
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: Text(
                          copy.settingsDeleteAccount,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Delete confirmation dialog - glass styled
          if (_showDeleteDialog)
            _buildGlassDialog(
              title: copy.settingsDeleteAccount,
              content: copy.settingsDeleteAccountDesc,
              cancelText: copy.back,
              confirmText: copy.settingsLogout,
              onCancel: () => setState(() => _showDeleteDialog = false),
              onConfirm: _deleteAccount,
              textColor: textWhite,
            ),
        ],
      ),
    );
  }

  /// Glass dropdown with proper OutlinedInputBorder
  Widget _buildGlassDropdown({
    required String? value,
    required String label,
    required List<(String, String)> items,
    required Color textColor,
    required Color bgColor,
    required ValueChanged<String?> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.15)
        : lightGlassBorder;
    final focusBorderColor = isDark ? electricCyan : lightElectricCyan;

    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true, // Prevent overflow - allows text to fit
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: textColor),
      dropdownColor: isDark ? voidBlack.withValues(alpha: 0.95) : Colors.white,
      decoration: InputDecoration(
        hintText: label,
        hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: textColor.withValues(alpha: 0.5),
        ),
        filled: true,
        fillColor: bgColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: borderColor, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: borderColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: focusBorderColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      items: items.map((opt) => DropdownMenuItem(
        value: opt.$1,
        child: Text(
          opt.$2,
          style: TextStyle(color: textColor),
          overflow: TextOverflow.ellipsis, // Prevent text overflow
          maxLines: 1,
        ),
      )).toList(),
      onChanged: onChanged,
    );
  }

  /// Glass styled dialog
  Widget _buildGlassDialog({
    required String title,
    required String content,
    required String cancelText,
    required String confirmText,
    required VoidCallback onCancel,
    required VoidCallback onConfirm,
    required Color textColor,
  }) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: voidBlack.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: electricCyan.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                content,
                style: TextStyle(color: textColor.withValues(alpha: 0.8)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: onCancel,
                    child: Text(cancelText, style: TextStyle(color: electricCyan)),
                  ),
                  TextButton(
                    onPressed: onConfirm,
                    child: Text(confirmText, style: const TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
