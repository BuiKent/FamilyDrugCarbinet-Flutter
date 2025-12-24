import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'shared/services/storage.dart';
import 'shared/services/ad_service.dart';
import 'state/app_state.dart';
import 'data/database/database_seeder.dart';
import 'data/services/billing_service.dart';

Future<void> main() async {
  // ============ GLOBAL ERROR HANDLING ============
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('🔴 FlutterError: ${details.exceptionAsString()}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('🔴 PlatformError: $error\n$stack');
    return true;
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.grey[900],
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.redAccent, size: 64),
                const SizedBox(height: 16),
                const Text(
                  'Có lỗi xảy ra',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  kDebugMode ? details.exceptionAsString() : 'Vui lòng khởi động lại ứng dụng',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  };

  // ============ APP INITIALIZATION (NO AUTH) ============
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Pre-initialize database and seed data
    try {
      await DatabaseSeeder.initializeIfNeeded();
    } catch (e) {
      debugPrint('🔴 Database Seeding Error: $e');
    }

    if (Platform.isAndroid) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.android);
    }
    
    // Initialize AdService
    await AdService.initialize();
    
    final store = SharedPrefsStore();
    final appState = AppState(store);
    await appState.load();
    
    // Initialize Billing Service
    BillingService.instance.initialize(appState);
    
    runApp(
      AppStateScope(
        notifier: appState,
        child: FamilyDrugCarbinet(appState: appState),
      ),
    );
  }, (error, stack) {
    debugPrint('🔴 Unhandled Zone Error: $error\n$stack');
  });
}
