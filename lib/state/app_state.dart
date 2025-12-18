import 'package:flutter/material.dart';

import '../shared/services/storage.dart';

/// AppState with consent-first onboarding flow (local-only mode)
/// Stage 1: Welcome + Disclaimer, Stage 2: Health Data Consent, 
/// Stage 3: Permissions, Stage 4: Rate (optional)
class AppState extends ChangeNotifier {
  AppState(this._store);

  final KeyValueStore _store;
  ThemeMode themeMode = ThemeMode.system;
  Locale? locale;
  bool isPremium = false;
  
  // Consent and onboarding stages
  bool hasGivenHealthDataConsent = false;   // REQUIRED for app to work
  bool hasAgreedToTerms = false;            // REQUIRED with consent
  bool hasReadDisclaimer = false;           // REQUIRED before consent
  bool permissionsCompleted = false;        // Notification/camera permissions
  bool onboardingCompleted = false;         // Full onboarding done
  int? consentTimestamp;                    // When consent was given (epoch ms)

  static const _localeKey = 'app_locale';
  static const _premiumKey = 'is_premium';
  static const _consentKey = 'health_data_consent';
  static const _termsKey = 'terms_agreed';
  static const _disclaimerKey = 'disclaimer_read';
  static const _onboardingKey = 'onboarding_complete';
  static const _permissionsKey = 'permissions_completed';
  static const _consentTimestampKey = 'consent_timestamp';

  Future<void> load() async {
    final localeString = await _store.readString(_localeKey);
    if (localeString != null && localeString.isNotEmpty) {
      locale = Locale(localeString);
    }
    
    hasReadDisclaimer = await _store.readString(_disclaimerKey) == 'true';
    hasAgreedToTerms = await _store.readString(_termsKey) == 'true';
    hasGivenHealthDataConsent = await _store.readString(_consentKey) == 'true';
    permissionsCompleted = await _store.readString(_permissionsKey) == 'true';
    onboardingCompleted = await _store.readString(_onboardingKey) == 'true';
    isPremium = await _store.readString(_premiumKey) == 'true';
    
    final timestampStr = await _store.readString(_consentTimestampKey);
    consentTimestamp = timestampStr != null ? int.tryParse(timestampStr) : null;
    
    notifyListeners();
  }

  bool get hasCompletedOnboarding => onboardingCompleted;

  Future<void> setLocale(Locale? next) async {
    locale = next;
    if (next == null) {
      await _store.remove(_localeKey);
    } else {
      await _store.writeString(_localeKey, next.languageCode);
    }
    notifyListeners();
  }

  /// Stage 1: Disclaimer read
  Future<void> setDisclaimerRead() async {
    hasReadDisclaimer = true;
    await _store.writeString(_disclaimerKey, 'true');
    notifyListeners();
  }

  /// Stage 2: Health data consent + terms agreement
  Future<void> setHealthDataConsent({required bool agreedToTerms}) async {
    hasGivenHealthDataConsent = true;
    hasAgreedToTerms = agreedToTerms;
    consentTimestamp = DateTime.now().millisecondsSinceEpoch;
    await _store.writeString(_consentKey, 'true');
    await _store.writeString(_termsKey, agreedToTerms ? 'true' : 'false');
    await _store.writeString(_consentTimestampKey, consentTimestamp.toString());
    notifyListeners();
  }

  /// Stage 3: Permissions completed
  Future<void> setPermissionsCompleted() async {
    permissionsCompleted = true;
    await _store.writeString(_permissionsKey, 'true');
    notifyListeners();
  }

  /// Stage 4: Full onboarding completed
  Future<void> setOnboardingCompleted() async {
    onboardingCompleted = true;
    await _store.writeString(_onboardingKey, 'true');
    notifyListeners();
  }

  /// Reset consent (Settings option) - forces user back to consent screen
  Future<void> resetConsent() async {
    hasGivenHealthDataConsent = false;
    hasAgreedToTerms = false;
    hasReadDisclaimer = false;
    permissionsCompleted = false;
    onboardingCompleted = false;
    consentTimestamp = null;
    await _store.writeString(_consentKey, 'false');
    await _store.writeString(_termsKey, 'false');
    await _store.writeString(_disclaimerKey, 'false');
    await _store.writeString(_permissionsKey, 'false');
    await _store.writeString(_onboardingKey, 'false');
    await _store.remove(_consentTimestampKey);
    notifyListeners();
  }

  /// Full data reset - delete all data + consent (Settings option)
  Future<void> resetAll() async {
    await resetConsent();
    // Additional data cleanup happens in the caller (database, cache, etc.)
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
