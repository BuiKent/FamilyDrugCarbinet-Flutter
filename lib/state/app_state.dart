import 'package:flutter/material.dart';

import '../shared/services/storage.dart';

/// AppState with 4-stage onboarding flow
/// Stage 1: Welcome, Stage 2: Auth, Stage 3: Permissions, Stage 4: Rate
class AppState extends ChangeNotifier {
  AppState(this._store);

  final KeyValueStore _store;
  ThemeMode themeMode = ThemeMode.system;
  Locale? locale;
  bool isPremium = false;
  
  // Onboarding stages
  bool welcomeCompleted = false;      // Stage 1 done
  bool permissionsCompleted = false;  // Stage 3 done (per user)
  bool onboardingCompleted = false;   // Stage 4 done (full onboarding)
  String? lastAuthenticatedUserId;    // Track which user completed permissions

  static const _localeKey = 'app_locale';
  static const _premiumKey = 'is_premium';
  static const _welcomeKey = 'welcome_completed';
  static const _onboardingKey = 'onboarding_complete';

  // User-scoped keys for permissions
  String _permissionsKey(String? userId) => 'permissions_${userId ?? 'guest'}';
  String _lastUserKey = 'last_authenticated_user';

  Future<void> load() async {
    final localeString = await _store.readString(_localeKey);
    if (localeString != null && localeString.isNotEmpty) {
      locale = Locale(localeString);
    }
    
    final welcomeString = await _store.readString(_welcomeKey);
    welcomeCompleted = welcomeString == 'true';
    
    final onboardingString = await _store.readString(_onboardingKey);
    onboardingCompleted = onboardingString == 'true';
    
    final premiumString = await _store.readString(_premiumKey);
    isPremium = premiumString == 'true';
    
    lastAuthenticatedUserId = await _store.readString(_lastUserKey);
    
    notifyListeners();
  }

  /// Load user-specific permissions
  Future<void> loadUserPermissions(String? userId) async {
    if (userId == null) {
      permissionsCompleted = false;
      return;
    }
    final key = _permissionsKey(userId);
    final value = await _store.readString(key);
    permissionsCompleted = value == 'true';
    notifyListeners();
  }

  Future<void> setLocale(Locale? next) async {
    locale = next;
    if (next == null) {
      await _store.remove(_localeKey);
    } else {
      await _store.writeString(_localeKey, next.languageCode);
    }
    notifyListeners();
  }

  /// Stage 1: Welcome completed
  Future<void> setWelcomeCompleted() async {
    welcomeCompleted = true;
    await _store.writeString(_welcomeKey, 'true');
    notifyListeners();
  }

  /// Stage 3: Permissions completed for user
  Future<void> setPermissionsCompleted(String userId) async {
    permissionsCompleted = true;
    lastAuthenticatedUserId = userId;
    await _store.writeString(_permissionsKey(userId), 'true');
    await _store.writeString(_lastUserKey, userId);
    notifyListeners();
  }

  /// Stage 4: Full onboarding completed
  Future<void> setOnboardingCompleted() async {
    onboardingCompleted = true;
    await _store.writeString(_onboardingKey, 'true');
    notifyListeners();
  }

  /// Reset for sign out - go to Stage 2
  Future<void> resetForSignOut() async {
    // Keep welcome completed, but reset permissions for new user
    permissionsCompleted = false;
    onboardingCompleted = false;
    await _store.writeString(_onboardingKey, 'false');
    notifyListeners();
  }

  /// Full reset for delete account - go to Stage 1
  Future<void> resetAll() async {
    welcomeCompleted = false;
    permissionsCompleted = false;
    onboardingCompleted = false;
    lastAuthenticatedUserId = null;
    await _store.writeString(_welcomeKey, 'false');
    await _store.writeString(_onboardingKey, 'false');
    await _store.remove(_lastUserKey);
    notifyListeners();
  }

  Future<void> setPremium(bool value) async {
    isPremium = value;
    await _store.writeString(_premiumKey, value ? 'true' : 'false');
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
