import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/profile.dart';

abstract class AuthAdapter {
  User? get currentUser;
  Future<Profile> signInWithEmail(String email, String password);
  Future<Profile> registerWithEmail(String name, String email, String password);
  Future<Profile> signInWithGoogle();
  Future<void> signOut();
}

class AuthRepository implements AuthAdapter {
  AuthRepository(this._auth, this._google);

  final FirebaseAuth _auth;
  final GoogleSignIn _google;

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Future<Profile> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = cred.user!;
    return Profile(name: user.displayName ?? '', email: user.email ?? email);
  }

  @override
  Future<Profile> registerWithEmail(
    String name,
    String email,
    String password,
  ) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (cred.user != null) {
      await cred.user!.updateDisplayName(name);
    }
    final user = cred.user!;
    return Profile(name: name, email: user.email ?? email);
  }

  @override
  Future<Profile> signInWithGoogle() async {
    final googleUser = await _google.authenticate();
    final googleAuth = googleUser.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null) {
      throw Exception('Missing Google ID token');
    }
    final credential = GoogleAuthProvider.credential(
      idToken: idToken,
    );
    final cred = await _auth.signInWithCredential(credential);
    final user = cred.user!;
    return Profile(
      name: user.displayName ?? '',
      email: user.email ?? '',
      avatarUrl: user.photoURL,
    );
  }

  @override
  Future<void> signOut() async {
    await _google.signOut();
    await _auth.signOut();
  }
}
