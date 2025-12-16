import 'package:flutter/material.dart';

import 'features/about/about_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/cabinet/group_cabinet_screen.dart';
// DrugMonographDetailScreen requires parameters - use Navigator.push
import 'features/emergency/emergency_kits_screen.dart';
import 'features/family/family_members_screen.dart';
import 'features/health_twin/health_twin_screen.dart';
import 'features/history/history_screen.dart';
import 'features/history/history_list_screen.dart';
import 'features/home/home_screen.dart';
import 'features/home/home_shell.dart';
import 'features/medicine/add_medicine_screen.dart';
// EditMedicineScreen and MedicineDetailScreen require parameters - use Navigator.push
import 'features/onboarding/welcome_screen.dart';
import 'features/onboarding/permissions_screen.dart';
import 'features/onboarding/rate_screen.dart';
import 'features/premium/premium_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/reference/drug_reference_screen.dart';
import 'features/scanner/cabinet_scan_screen.dart';
import 'features/scanner/scanner_screen.dart';
import 'features/search/unified_search_screen.dart';
import 'features/schedule/add_schedule_screen.dart';
import 'features/schedule/schedule_list_screen.dart';
import 'features/settings/settings_screen.dart';
import 'l10n/app_localizations.dart';
import 'state/app_state.dart';

import 'state/auth_state.dart';
import 'state/session_state.dart';
import 'theme/app_theme.dart';
import 'theme/app_typography.dart';

class FamilyDrugCarbinet extends StatefulWidget {
  const FamilyDrugCarbinet({super.key, required this.appState, required this.authState});

  final AppState appState;
  final AuthState authState;

  @override
  State<FamilyDrugCarbinet> createState() => _FamilyDrugCarbinetState();
}

class _FamilyDrugCarbinetState extends State<FamilyDrugCarbinet> {
  late SessionState _sessionState;
  final _navigatorKey = GlobalKey<NavigatorState>();
  AppDestination? _lastDestination;

  @override
  void initState() {
    super.initState();
    _sessionState = SessionState(
      appState: widget.appState,
      authState: widget.authState,
    );
    _sessionState.addListener(_onSessionChanged);
    _sessionState.initialize();
  }

  @override
  void dispose() {
    _sessionState.removeListener(_onSessionChanged);
    _sessionState.dispose();
    super.dispose();
  }

  void _onSessionChanged() {
    final destination = _sessionState.destination;
    
    // Avoid infinite loops
    if (destination == _lastDestination) return;
    _lastDestination = destination;
    
    final nav = _navigatorKey.currentState;
    if (nav == null) return;

    final targetRoute = switch (destination) {
      AppDestination.loading => null,
      AppDestination.welcome => WelcomeScreen.routeName,
      AppDestination.auth => LoginScreen.routeName,
      AppDestination.permissions => PermissionsScreen.routeName,
      AppDestination.rate => RateScreen.routeName,
      AppDestination.home => HomeShell.routeName,
    };

    if (targetRoute != null) {
      nav.pushNamedAndRemoveUntil(targetRoute, (route) => false);
    }
  }

  String _getInitialRoute() {
    final destination = _sessionState.destination;
    return switch (destination) {
      AppDestination.loading => WelcomeScreen.routeName,
      AppDestination.welcome => WelcomeScreen.routeName,
      AppDestination.auth => LoginScreen.routeName,
      AppDestination.permissions => PermissionsScreen.routeName,
      AppDestination.rate => RateScreen.routeName,
      AppDestination.home => HomeShell.routeName,
    };
  }

  @override
  Widget build(BuildContext context) {
    return SessionStateScope(
      notifier: _sessionState,
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.appState, widget.authState, _sessionState]),
        builder: (context, _) {
          // Base themes without context-aware typography
          final baseLight = buildLightTheme();
          final baseDark = buildDarkTheme();
          
          return MaterialApp(
            navigatorKey: _navigatorKey,
            title: 'Family Drug Carbinet',
            debugShowCheckedModeBanner: false,
            theme: baseLight,
            darkTheme: baseDark,
            themeMode: widget.appState.themeMode,
            locale: widget.appState.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            initialRoute: _getInitialRoute(),
            // Use builder to apply platform-aware typography
            builder: (context, child) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final typography = isDark 
                  ? AppTypography.dark(context)
                  : AppTypography.light(context);
              
              return Theme(
                data: Theme.of(context).copyWith(textTheme: typography),
                child: child ?? const SizedBox(),
              );
            },
            routes: {
              WelcomeScreen.routeName: (_) => const WelcomeScreen(),
              LoginScreen.routeName: (_) => const LoginScreen(),
              RegisterScreen.routeName: (_) => const RegisterScreen(),
              ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
              PermissionsScreen.routeName: (_) => const PermissionsScreen(),
              RateScreen.routeName: (_) => const RateScreen(),
              ProfileScreen.routeName: (_) => const ProfileScreen(),
              SettingsScreen.routeName: (_) => const SettingsScreen(),
              PremiumScreen.routeName: (_) => const PremiumScreen(),
              AboutScreen.routeName: (_) => const AboutScreen(),
              HomeShell.routeName: (_) => const HomeShell(),
              HomeScreen.routeName: (_) => const HomeScreen(),
              HistoryScreen.routeName: (_) => const HistoryScreen(),
              // Phase 5: Medicine
              AddMedicineScreen.routeName: (_) => const AddMedicineScreen(),
              // Phase 6: Schedule
              ScheduleListScreen.routeName: (_) => const ScheduleListScreen(),
              AddScheduleScreen.routeName: (_) => const AddScheduleScreen(),
              // Phase 7: History
              HistoryListScreen.routeName: (_) => const HistoryListScreen(),
              // Phase 8: Drug Reference
              DrugReferenceScreen.routeName: (_) => const DrugReferenceScreen(),
              // Phase 9: Scanner
              ScannerScreen.routeName: (_) => const ScannerScreen(),
              // Phase 10: Family
              FamilyMembersScreen.routeName: (_) => const FamilyMembersScreen(),
              // Phase 11: Emergency Kits
              EmergencyKitsScreen.routeName: (_) => const EmergencyKitsScreen(),
              // New screens - Phase 12
              CabinetScanScreen.routeName: (_) => const CabinetScanScreen(),
              UnifiedSearchScreen.routeName: (_) => const UnifiedSearchScreen(),
              GroupCabinetScreen.routeName: (_) => const GroupCabinetScreen(groupId: ''),
              HealthTwinScreen.routeName: (_) => const HealthTwinScreen(),
            },
          );
        },
      ),
    );
  }
}
