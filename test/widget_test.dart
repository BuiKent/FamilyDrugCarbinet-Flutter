// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:familydrugcarbinet_flutter/app.dart';
import 'package:familydrugcarbinet_flutter/shared/services/auth_repository.dart';
import 'package:familydrugcarbinet_flutter/shared/services/storage.dart';
import 'package:familydrugcarbinet_flutter/state/app_state.dart';
import 'package:familydrugcarbinet_flutter/state/auth_state.dart';
import 'package:familydrugcarbinet_flutter/shared/models/profile.dart';

class MemoryStore implements KeyValueStore {
  final Map<String, String> _strings = {};

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final raw = _strings[key];
    if (raw == null) return null;
    return Map<String, dynamic>.from(
      raw.isNotEmpty ? _decode(raw) : const <String, dynamic>{},
    );
  }

  @override
  Future<String?> readString(String key) async => _strings[key];

  @override
  Future<void> remove(String key) async {
    _strings.remove(key);
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    _strings[key] = _encode(value);
  }

  @override
  Future<void> writeString(String key, String value) async {
    _strings[key] = value;
  }

  String _encode(Map<String, dynamic> value) => value.toString();

  Map<String, dynamic> _decode(String raw) {
    // Very small decoder for tests; expects {key: value} shape.
    final trimmed = raw.replaceAll('{', '').replaceAll('}', '');
    if (trimmed.trim().isEmpty) return {};
    final parts = trimmed.split(',').map((e) => e.split(':')).toList();
    return {
      for (final kv in parts)
        kv.first.trim(): kv.length > 1 ? kv[1].trim() : '',
    };
  }
}

class FakeAuthAdapter implements AuthAdapter {
  Profile? _profile;

  @override
  User? get currentUser => null;

  @override
  Future<Profile> registerWithEmail(
    String name,
    String email,
    String password,
  ) async {
    _profile = Profile(name: name, email: email);
    return _profile!;
  }

  @override
  Future<void> signOut() async {
    _profile = null;
  }

  @override
  Future<Profile> signInWithEmail(String email, String password) async {
    _profile = Profile(name: 'Test', email: email);
    return _profile!;
  }

  @override
  Future<Profile> signInWithGoogle() async {
    _profile = const Profile(name: 'Google User', email: 'google@test.com');
    return _profile!;
  }
}

void main() {
  testWidgets('Onboarding renders localized copy', (tester) async {
    final store = MemoryStore();
    final appState = AppState(store);
    final authState = AuthState(FakeAuthAdapter(), store);
    await tester.pumpWidget(
      AppStateScope(
        notifier: appState,
        child: AuthStateScope(
          notifier: authState,
          child: FamilyDrugCarbinet(appState: appState, authState: authState),
        ),
      ),
    );

    expect(find.textContaining('Temple'), findsWidgets);
    expect(find.text('Next'), findsOneWidget);
  });
}
