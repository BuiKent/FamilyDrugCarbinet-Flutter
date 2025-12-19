// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:familydrugcarbinet_flutter/app.dart';
import 'package:familydrugcarbinet_flutter/shared/services/storage.dart';
import 'package:familydrugcarbinet_flutter/state/app_state.dart';

class MemoryStore implements KeyValueStore {
  final Map<String, String> _strings = {};

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final raw = _strings[key];
    if (raw == null) return null;
    return <String, dynamic>{};
  }

  @override
  Future<String?> readString(String key) async => _strings[key];

  @override
  Future<void> remove(String key) async {
    _strings.remove(key);
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    _strings[key] = value.toString();
  }

  @override
  Future<void> writeString(String key, String value) async {
    _strings[key] = value;
  }
}

void main() {
  testWidgets('App renders welcome screen on first launch', (tester) async {
    final store = MemoryStore();
    final appState = AppState(store);
    
    await tester.pumpWidget(
      AppStateScope(
        notifier: appState,
        child: FamilyDrugCarbinet(appState: appState),
      ),
    );
    await tester.pumpAndSettle();

    // Should show welcome screen on first launch
    expect(find.byType(Scaffold), findsWidgets);
  });
}
