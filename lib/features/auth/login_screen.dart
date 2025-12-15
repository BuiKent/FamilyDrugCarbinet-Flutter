import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../shared/widgets/glass_text_field.dart';
import '../../shared/widgets/terms_agreement_text.dart';
import '../../state/auth_state.dart';
import '../../state/session_state.dart';
import '../../theme/app_colors.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Stage 2: Login Screen
/// Back → Stage 1 (Welcome), Sign in → Stage 3 (Permissions)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  bool _loading = false;
  bool _passwordVisible = false;
  String? _emailError;
  String? _passwordError;
  String? _generalError;

  @override
  void initState() {
    super.initState();
    // Auto-fill debug credentials in debug mode only
    if (kDebugMode) {
      _emailController.text = 'debug_user@temple.fake';
      _passwordController.text = '123456';
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  bool _validateInputs() {
    final copy = AppLocalizations.of(context)!;
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _emailError = null;
      _passwordError = null;
      _generalError = null;
    });

    // Email validation
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      setState(() => _emailError = copy.loginEmailInvalid);
      return false;
    }

    // Password validation
    if (password.length < 6) {
      setState(() => _passwordError = copy.loginPasswordInvalid);
      return false;
    }

    return true;
  }

  Future<void> _submit() async {
    if (!_validateInputs()) return;

    final auth = AuthStateScope.of(context);
    final session = SessionStateScope.of(context);
    setState(() {
      _loading = true;
      _generalError = null;
    });
    try {
      await auth.signIn(_emailController.text.trim(), _passwordController.text);
      if (!mounted) return;
      // Notify session that auth is complete
      await session.onAuthComplete();
      // Navigation will be handled by SessionState listener
    } catch (e) {
      setState(() => _generalError = _mapAuthError(e, context));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _googleSignIn() async {
    final auth = AuthStateScope.of(context);
    final session = SessionStateScope.of(context);
    setState(() {
      _loading = true;
      _generalError = null;
    });
    try {
      await auth.signInWithGoogle();
      if (!mounted) return;
      await session.onAuthComplete();
    } catch (e) {
      setState(() => _generalError = _mapAuthError(e, context));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _mapAuthError(Object e, BuildContext context) {
    final msg = e.toString();
    final copy = AppLocalizations.of(context)!;
    if (msg.contains('user-not-found')) return copy.errorAuthUserNotFound;
    if (msg.contains('wrong-password')) return copy.errorAuthInvalidPassword;
    if (msg.contains('email-already-in-use')) return copy.errorAuthUserExists;
    if (msg.contains('network-request-failed')) {
      return 'Network error. Please try again.';
    }
    return copy.errorAuthGenericSignin;
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;
    final subtextColor = isDark ? textGray : lightTextSecondary;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          // Back → reset to Stage 1
          final session = SessionStateScope.of(context);
          await session.deleteAccount(); // Reset all to go back to welcome
        }
      },
      child: GlassScaffold(
        body: SafeArea(
          child: AutofillGroup(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ListView(
                children: [
                  const SizedBox(height: 24),
                  
                  // Title
                  Text(
                    copy.loginTitle,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    copy.loginSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: subtextColor,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Email field with GlassTextField
                  GlassTextField(
                    controller: _emailController,
                    hint: copy.fieldEmail,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email, AutofillHints.username],
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _passwordFocusNode.requestFocus(),
                    errorText: _emailError,
                    prefixIcon: Icon(Icons.email_outlined, color: textColor.withValues(alpha: 0.6)),
                  ),
                  const SizedBox(height: 16),

                  // Password field with GlassTextField
                  GlassTextField(
                    controller: _passwordController,
                    hint: copy.fieldPassword,
                    obscureText: !_passwordVisible,
                    focusNode: _passwordFocusNode,
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    errorText: _passwordError,
                    prefixIcon: Icon(Icons.lock_outlined, color: textColor.withValues(alpha: 0.6)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _passwordVisible ? Icons.visibility_off : Icons.visibility,
                        color: textColor.withValues(alpha: 0.6),
                      ),
                      onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                    ),
                  ),
                  
                  // Forgot password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(context)
                          .pushNamed(ForgotPasswordScreen.routeName)
                          .then((_) { if (mounted) setState(() => _passwordVisible = false); }),
                      child: Text(copy.loginForgotPassword, style: TextStyle(color: electricCyan)),
                    ),
                  ),

                  // General error
                  if (_generalError != null) ...[
                    const SizedBox(height: 8),
                    Text(_generalError!, style: TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 24),

                  // Login button
                  FilledButton(
                    onPressed: _loading ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: electricCyan,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                          )
                        : Text(copy.loginButton),
                  ),
                  const SizedBox(height: 16),

                  // Google login
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _googleSignIn,
                    icon: const Icon(Icons.login),
                    label: Text(copy.onboardingAuthGoogle),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textColor,
                      side: BorderSide(color: electricCyan.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Create account link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(copy.loginNoAccount, style: TextStyle(color: subtextColor)),
                      TextButton(
                        onPressed: () => Navigator.of(context)
                            .pushNamed(RegisterScreen.routeName)
                            .then((_) { if (mounted) setState(() => _passwordVisible = false); }),
                        child: Text(copy.loginCreateAccount, style: TextStyle(color: electricCyan)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Terms agreement - shared widget
                  TermsAgreementText(subtextColor: subtextColor),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

