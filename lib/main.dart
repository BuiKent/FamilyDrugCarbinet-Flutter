import 'dart:io';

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
}
