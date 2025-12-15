import 'package:flutter/widgets.dart';

import 'app_state.dart';
import 'auth_state.dart';

/// Onboarding stages - 4 stage flow
enum OnboardingStage {
  welcome,     // Stage 1: Welcome screen
  auth,        // Stage 2: Login/Register
  permissions, // Stage 3: Permissions
  rate,        // Stage 4: Rate/Support
  completed,   // Done - go to home
}

/// App destination based on combined state
enum AppDestination { loading, welcome, auth, permissions, rate, home }

/// SessionState - manages 4-stage onboarding flow
class SessionState extends ChangeNotifier {
  SessionState({
    required this.appState,
    required this.authState,
  }) {
    appState.addListener(_onStateChanged);
    authState.addListener(_onStateChanged);
  }

  final AppState appState;
  final AuthState authState;
  
  bool _isLoading = true;

  /// Current app destination based on onboarding stage
  AppDestination get destination {
    if (_isLoading) return AppDestination.loading;
    
    // Stage 1: Welcome not completed
    if (!appState.welcomeCompleted) {
      return AppDestination.welcome;
    }
    
    // Stage 2: Not authenticated - must sign in
    if (!authState.isAuthenticated) {
      return AppDestination.auth;
    }
    
    // Stage 3: Permissions not completed for this user
    if (!appState.permissionsCompleted) {
      return AppDestination.permissions;
    }
    
    // Stage 4: Onboarding not completed
    if (!appState.onboardingCompleted) {
      return AppDestination.rate;
    }
    
    // All stages done - home
    return AppDestination.home;
  }

  void _onStateChanged() {
    notifyListeners();
  }

  /// Initialize session
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    await appState.load();
    await authState.restore();
    
    // If authenticated, load user-specific permissions
    if (authState.isAuthenticated && authState.profile?.email != null) {
      await appState.loadUserPermissions(authState.profile!.email);
    }
    
    _isLoading = false;
    notifyListeners();
  }

  /// Stage 1: Complete welcome
  Future<void> completeWelcome() async {
    await appState.setWelcomeCompleted();
    notifyListeners();
  }

  /// Stage 2: Auth complete - check if existing user
  Future<void> onAuthComplete() async {
    // Load permissions for this user
    if (authState.profile?.email != null) {
      await appState.loadUserPermissions(authState.profile!.email);
      
      // If this is the same user who already did permissions, skip stage 3
      if (appState.lastAuthenticatedUserId == authState.profile!.email &&
          appState.permissionsCompleted) {
        // User already has permissions saved - stays at permissionsCompleted = true
      }
      // Otherwise permissionsCompleted will be false for new user
    }
    notifyListeners();
  }

  /// Stage 3: Complete permissions
  Future<void> completePermissions() async {
    if (authState.profile?.email != null) {
      await appState.setPermissionsCompleted(authState.profile!.email ?? 'guest');
    }
    notifyListeners();
  }

  /// Stage 4: Complete onboarding
  Future<void> completeOnboarding() async {
    await appState.setOnboardingCompleted();
    notifyListeners();
  }

  /// Sign out - reset to Stage 2
  Future<void> signOut() async {
    await authState.signOut();
    await appState.resetForSignOut();
    notifyListeners();
  }

  /// Delete account - reset to Stage 1
  Future<void> deleteAccount() async {
    await authState.signOut();
    await appState.resetAll();
    notifyListeners();
  }

  @override
  void dispose() {
    appState.removeListener(_onStateChanged);
    authState.removeListener(_onStateChanged);
    super.dispose();
  }
}

/// Scope widget for accessing SessionState
class SessionStateScope extends InheritedNotifier<SessionState> {
  const SessionStateScope({
    super.key,
    required SessionState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static SessionState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SessionStateScope>();
    assert(scope != null, 'SessionStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
