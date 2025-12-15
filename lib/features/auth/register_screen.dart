import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../shared/widgets/glass_text_field.dart';
import '../../shared/widgets/terms_agreement_text.dart';
import '../../state/auth_state.dart';
import '../../state/session_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';

/// Register Screen - Updated with Age input instead of DOB
/// Fields: Name, Email, Gender (Selector), Age (Input), Occupation
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  static const routeName = '/register';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _occupationController = TextEditingController();
  final _ageController = TextEditingController(); // Replaces DOB

  String _gender = '';
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _occupationController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _showGenderSelector() async {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final options = [
      ('male', copy.profileGenderMale),
      ('female', copy.profileGenderFemale),
      ('other', copy.profileGenderOther),
      ('declined', copy.profileGenderPreferNotToSay),
    ];

    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                copy.profileGenderLabel,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...options.map((opt) => InkWell(
              onTap: () => Navigator.pop(context, opt.$1),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                width: double.infinity,
                child: Row(
                  children: [
                    Text(
                      opt.$2,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    if (_gender == opt.$1)
                      const Icon(Icons.check, color: electricCyan)
                  ],
                ),
              ),
            )),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() => _gender = result);
    }
  }

  Future<void> _submit() async {
    final copy = AppLocalizations.of(context)!;
    final auth = AuthStateScope.of(context);
    
    setState(() => _error = null);

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    final name = '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'.trim();
    final ageStr = _ageController.text.trim();

    // Validation
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = copy.loginEmailInvalid);
      return;
    }
    
    if (ageStr.isNotEmpty) {
      final age = int.tryParse(ageStr);
      if (age == null || age < 1 || age > 120) {
        // Simple age validation
        // Could enable error here if strictly required
      }
    }
    
    if (password.length < 8) {
      setState(() => _error = copy.registerPasswordShort);
      return;
    }
    if (password != confirm) {
      setState(() => _error = copy.registerPasswordMismatch);
      return;
    }

    setState(() => _loading = true);
    try {
      await auth.register(name, email, password);
      
      if (auth.isAuthenticated && auth.profile != null) {
        final updated = auth.profile!.copyWith(
          name: name,
          gender: _gender,
          age: ageStr, // Store age instead of DOB
          occupation: _occupationController.text.trim(),
        );
        await auth.updateProfile(updated);
      }
      
      if (!mounted) return;
      final session = SessionStateScope.of(context);
      await session.onAuthComplete();
    } catch (e) {
      setState(() => _error = _mapAuthError(e, context));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _mapAuthError(Object e, BuildContext context) {
    final msg = e.toString();
    final copy = AppLocalizations.of(context)!;
    if (msg.contains('email-already-in-use')) return copy.errorAuthUserExists;
    if (msg.contains('weak-password')) return copy.registerPasswordShort;
    if (msg.contains('network-request-failed')) {
      return 'Network error. Please try again.';
    }
    return copy.errorAuthGenericSignup;
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;
    final subtextColor = isDark ? textGray : lightTextSecondary;
    
    String genderText = copy.profileGenderLabel;
    if (_gender.isNotEmpty) {
       switch (_gender) {
         case 'male': genderText = copy.profileGenderMale; break;
         case 'female': genderText = copy.profileGenderFemale; break;
         case 'other': genderText = copy.profileGenderOther; break;
         case 'declined': genderText = copy.profileGenderPreferNotToSay; break;
         default: genderText = _gender;
       }
    }

    return GlassScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.arrow_back, color: textColor),
                  ),
                  const Spacer(),
                  Text(
                    copy.registerTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                children: [
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: GlassTextField(
                                controller: _firstNameController,
                                hint: copy.fieldFirstName,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GlassTextField(
                                controller: _lastNameController,
                                hint: copy.fieldLastName,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        GlassTextField(
                          controller: _emailController,
                          hint: copy.fieldEmail,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: _buildGenderSelector(genderText, textColor, subtextColor, isDark),
                            ),
                            const SizedBox(width: 12),
                            // Age Input
                            Expanded(
                              flex: 2,
                              child: GlassTextField(
                                controller: _ageController,
                                hint: copy.fieldAge,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        GlassTextField(
                          controller: _occupationController,
                          hint: copy.profileJobLabel,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GlassTextField(
                          controller: _passwordController,
                          hint: copy.registerPassword,
                          obscureText: !_passwordVisible,
                          suffixIcon: IconButton(
                            icon: Icon(_passwordVisible ? Icons.visibility_off : Icons.visibility, color: subtextColor),
                            onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Text(
                            copy.registerPasswordHelper,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: subtextColor,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        GlassTextField(
                          controller: _confirmController,
                          hint: copy.registerConfirmPassword,
                          obscureText: !_confirmPasswordVisible,
                          suffixIcon: IconButton(
                            icon: Icon(_confirmPasswordVisible ? Icons.visibility_off : Icons.visibility, color: subtextColor),
                            onPressed: () => setState(() => _confirmPasswordVisible = !_confirmPasswordVisible),
                          ),
                        ),
                        const SizedBox(height: 12),

                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(_error!, style: const TextStyle(color: Colors.red)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  GlassCard(
                    borderRadius: 16,
                    onTap: _loading ? null : _submit,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    borderColor: electricCyan,
                    child: Center(
                      child: _loading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(strokeWidth: 2, color: electricCyan),
                            )
                          : Text(
                              copy.registerButton,
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  GlassCard(
                    borderRadius: 16,
                    onTap: () => Navigator.of(context).pop(),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        copy.loginTitle,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Terms agreement - shared widget
                  TermsAgreementText(subtextColor: subtextColor),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Styled gender selector matching GlassTextField
  Widget _buildGenderSelector(String genderText, Color textColor, Color hintColor, bool isDark) {
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.15)
        : lightGlassBorder;
    final fillColor = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white.withValues(alpha: 0.7);

    return GestureDetector(
      onTap: _showGenderSelector,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                genderText,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: _gender.isNotEmpty ? textColor : hintColor,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            Icon(Icons.arrow_drop_down, color: hintColor),
          ],
        ),
      ),
    );
  }
}
