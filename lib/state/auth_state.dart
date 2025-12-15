import 'package:flutter/widgets.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../shared/models/profile.dart';
import '../shared/services/auth_repository.dart';
import '../shared/services/storage.dart';

class AuthState extends ChangeNotifier {
  AuthState(this._repo, this._store);

  final AuthAdapter _repo;
  final KeyValueStore _store;
  Profile? profile;
  bool get isAuthenticated => profile != null;

  static const _profileKey = 'auth_profile';

  Future<void> restore() async {
    final data = await _store.readJson(_profileKey);
    if (data != null) {
      profile = Profile.fromMap(data);
      notifyListeners();
    } else {
      final user = _repo.currentUser;
      if (user != null) {
        profile = Profile(
          name: user.displayName ?? '',
          email: user.email ?? '',
          avatarUrl: user.photoURL,
        );
        await _store.writeJson(_profileKey, profile!.toMap());
        notifyListeners();
      }
    }
  }

  Future<void> signIn(String email, String password) async {
    profile = await _repo.signInWithEmail(email, password);
    await _store.writeJson(_profileKey, profile!.toMap());
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    profile = await _repo.registerWithEmail(name, email, password);
    await _store.writeJson(_profileKey, profile!.toMap());
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    profile = await _repo.signInWithGoogle();
    await _store.writeJson(_profileKey, profile!.toMap());
    notifyListeners();
  }

  Future<void> updateProfile(Profile updated) async {
    profile = updated;
    await _store.writeJson(_profileKey, updated.toMap());
    notifyListeners();
  }

  Future<void> signOut() async {
    await _repo.signOut();
    profile = null;
    await _store.remove(_profileKey);
    notifyListeners();
  }

  Future<void> sendPasswordReset(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }
}

class AuthStateScope extends InheritedNotifier<AuthState> {
  const AuthStateScope({
    super.key,
    required AuthState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AuthState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthStateScope>();
    assert(scope != null, 'AuthStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
