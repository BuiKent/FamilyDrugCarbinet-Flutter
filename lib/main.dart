import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'shared/services/auth_repository.dart';
import 'shared/services/storage.dart';
import 'shared/services/ad_service.dart';
import 'state/app_state.dart';
import 'state/auth_state.dart';

Future<void> main() async {
  // ============ GLOBAL ERROR HANDLING ============
  // Catch Flutter framework errors (widget build errors, etc.)
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('🔴 FlutterError: ${details.exceptionAsString()}');
    // TODO: Send to Crashlytics in production
  };

  // Catch async errors not caught by Flutter framework
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('🔴 PlatformError: $error\n$stack');
    // TODO: Send to Crashlytics in production
    return true; // Handled
  };

  // Custom error widget instead of grey screen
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

  // ============ APP INITIALIZATION ============
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    
    if (Platform.isAndroid) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.android);
    }
    
    // Initialize AdService (includes launch count tracking)
    await AdService.initialize();
    
    final googleSignIn = GoogleSignIn.instance;
    await googleSignIn.initialize();
    final store = SharedPrefsStore();
    final appState = AppState(store);
    final AuthAdapter authRepo =
        AuthRepository(FirebaseAuth.instance, googleSignIn);
    final authState = AuthState(authRepo, store);
    await Future.wait([appState.load(), authState.restore()]);
    
    runApp(
      AppStateScope(
        notifier: appState,
        child: AuthStateScope(
          notifier: authState,
          child: FamilyDrugCarbinet(appState: appState, authState: authState),
        ),
      ),
    );
  }, (error, stack) {
    debugPrint('🔴 Unhandled Zone Error: $error\n$stack');
    // TODO: Send to Crashlytics in production
  });
}
