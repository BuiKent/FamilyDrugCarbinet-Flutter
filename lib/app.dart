import 'package:flutter/material.dart';

import 'features/about/about_screen.dart';
import 'features/cabinet/group_cabinet_screen.dart';
import 'features/emergency/emergency_kits_screen.dart';
import 'features/emergency/emergency_kit_detail_screen.dart';
import 'features/family/family_members_screen.dart';
import 'features/family/add_family_member_screen.dart';
import 'features/health_twin/health_twin_screen.dart';
import 'features/history/history_screen.dart';
import 'features/history/history_list_screen.dart';
import 'features/home/home_screen.dart';
import 'features/home/home_shell.dart';
import 'features/medicine/add_medicine_screen.dart';
import 'features/medicine/edit_medicine_screen.dart';
import 'features/medicine/medicine_detail_screen.dart';
import 'features/onboarding/onboarding_welcome_screen.dart';
import 'features/onboarding/onboarding_medical_screen.dart';
import 'features/onboarding/onboarding_consent_screen.dart';
import 'features/onboarding/onboarding_final_screen.dart';
import 'features/onboarding/permissions_screen.dart';
import 'features/premium/premium_screen.dart';
import 'features/reference/drug_reference_screen.dart';
import 'features/scanner/cabinet_scan_screen.dart';
import 'features/scanner/scanner_screen.dart';
import 'features/scanner/prescription_review_screen.dart';
import 'features/search/unified_search_screen.dart';
import 'features/schedule/add_schedule_screen.dart';
import 'features/schedule/schedule_list_screen.dart';
import 'features/settings/settings_screen.dart';
import 'l10n/app_localizations.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'theme/app_typography.dart';

/// App destinations for session-based routing (simplified without auth)
enum AppDestination { loading, welcome, permissions, home }

class FamilyDrugCarbinet extends StatefulWidget {
  const FamilyDrugCarbinet({super.key, required this.appState});

  final AppState appState;

  @override
  State<FamilyDrugCarbinet> createState() => _FamilyDrugCarbinetState();
}

class _FamilyDrugCarbinetState extends State<FamilyDrugCarbinet> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  AppDestination _destination = AppDestination.loading;

  @override
  void initState() {
    super.initState();
    _determineDestination();
    widget.appState.addListener(_onAppStateChanged);
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    _determineDestination();
  }

  void _determineDestination() {
    final newDestination = _calculateDestination();
    if (newDestination != _destination) {
      setState(() => _destination = newDestination);
      _navigateToDestination(newDestination);
    }
  }

  AppDestination _calculateDestination() {
    // Check if user has given health data consent (required for local-only mode)
    if (!widget.appState.hasGivenHealthDataConsent) {
      return AppDestination.welcome;
    }
    // Check if user has completed onboarding
    if (!widget.appState.hasCompletedOnboarding) {
      return AppDestination.permissions;
    }
    return AppDestination.home;
  }

  void _navigateToDestination(AppDestination destination) {
    final nav = _navigatorKey.currentState;
    if (nav == null) return;

    final targetRoute = switch (destination) {
      AppDestination.loading => OnboardingWelcomeScreen.routeName,
      AppDestination.welcome => OnboardingWelcomeScreen.routeName,
      AppDestination.permissions => PermissionsScreen.routeName,
      AppDestination.home => HomeShell.routeName,
    };

    nav.pushNamedAndRemoveUntil(targetRoute, (route) => false);
  }

  String _getInitialRoute() {
    return switch (_calculateDestination()) {
      AppDestination.loading => OnboardingWelcomeScreen.routeName,
      AppDestination.welcome => OnboardingWelcomeScreen.routeName,
      AppDestination.permissions => PermissionsScreen.routeName,
      AppDestination.home => HomeShell.routeName,
    };
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    // Handle routes that need arguments
    switch (settings.name) {
      case MedicineDetailScreen.routeName:
        final args = settings.arguments as Map<String, dynamic>?;
        // Accept either inventoryId or medicineId for flexibility
        return MaterialPageRoute(
          builder: (_) => MedicineDetailScreen(
            inventoryId: args?['inventoryId'] as int? ?? args?['medicineId'] as int?,
          ),
          settings: settings,
        );
      case EditMedicineScreen.routeName:
        final args = settings.arguments as Map<String, dynamic>?;
        // Accept either medicineId or inventoryId for flexibility
        return MaterialPageRoute(
          builder: (_) => EditMedicineScreen(
            medicineId: args?['medicineId'] as int? ?? args?['inventoryId'] as int? ?? 0,
          ),
          settings: settings,
        );
      case GroupCabinetScreen.routeName:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => GroupCabinetScreen(
            groupId: args?['groupId'] as String? ?? '',
            groupLabel: args?['groupLabel'] as String?,
          ),
          settings: settings,
        );
      case EmergencyKitDetailScreen.routeName:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => EmergencyKitDetailScreen(kitId: args?['kitId'] as int? ?? 0),
          settings: settings,
        );
      case AddFamilyMemberScreen.routeName:
        return MaterialPageRoute(
          builder: (_) => const AddFamilyMemberScreen(),
          settings: settings,
        );
      // Route aliases for backward compatibility
      case '/add-medicine':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AddMedicineScreen(cabinetId: args?['cabinetId'] as int?),
          settings: settings,
        );
      case OnboardingWelcomeScreen.routeName:
        return MaterialPageRoute(
          builder: (_) => const OnboardingWelcomeScreen(),
          settings: settings,
        );
      case OnboardingMedicalScreen.routeName:
        return MaterialPageRoute(
          builder: (_) => const OnboardingMedicalScreen(),
          settings: settings,
        );
      case OnboardingConsentScreen.routeName:
        return MaterialPageRoute(
          builder: (_) => const OnboardingConsentScreen(),
          settings: settings,
        );
      case OnboardingFinalScreen.routeName:
        return MaterialPageRoute(
          builder: (_) => const OnboardingFinalScreen(),
          settings: settings,
        );
      case PrescriptionReviewScreen.routeName:
        final args = settings.arguments as Map<String, dynamic>?;
        if (args != null && args['prescription'] != null) {
          return MaterialPageRoute(
            builder: (_) => PrescriptionReviewScreen(
              prescription: args['prescription'],
            ),
            settings: settings,
          );
        }
        return null;
    }
    return null; // Fall through to static routes
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Family Drug Cabinet',
      debugShowCheckedModeBanner: false,
      // Wrap only the theme/locale properties with AnimatedBuilder
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: widget.appState.themeMode,
      locale: widget.appState.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      initialRoute: _getInitialRoute(),
      onGenerateRoute: _onGenerateRoute,
      builder: (context, child) {
        // Only rebuild typography and theme wrapper when needed
        return ListenableBuilder(
          listenable: widget.appState,
          builder: (context, _) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final typography = isDark 
                ? AppTypography.dark(context)
                : AppTypography.light(context);
            
            return Theme(
              data: Theme.of(context).copyWith(
                textTheme: typography,
              ),
              child: child ?? const SizedBox(),
            );
          },
        );
      },
      routes: {
        OnboardingFinalScreen.routeName: (_) => const OnboardingFinalScreen(),
        PermissionsScreen.routeName: (_) => const PermissionsScreen(),
        SettingsScreen.routeName: (_) => const SettingsScreen(),
        PremiumScreen.routeName: (_) => const PremiumScreen(),
        AboutScreen.routeName: (_) => const AboutScreen(),
        HomeShell.routeName: (_) => const HomeShell(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        HistoryScreen.routeName: (_) => const HistoryScreen(),
        AddMedicineScreen.routeName: (_) => const AddMedicineScreen(),
        ScheduleListScreen.routeName: (_) => const ScheduleListScreen(),
        AddScheduleScreen.routeName: (_) => const AddScheduleScreen(),
        HistoryListScreen.routeName: (_) => const HistoryListScreen(),
        DrugReferenceScreen.routeName: (_) => const DrugReferenceScreen(),
        ScannerScreen.routeName: (_) => const ScannerScreen(),
        FamilyMembersScreen.routeName: (_) => const FamilyMembersScreen(),
        EmergencyKitsScreen.routeName: (_) => const EmergencyKitsScreen(),
        CabinetScanScreen.routeName: (_) => const CabinetScanScreen(),
        UnifiedSearchScreen.routeName: (_) => const UnifiedSearchScreen(),
        GroupCabinetScreen.routeName: (_) => const GroupCabinetScreen(groupId: ''),
        HealthTwinScreen.routeName: (_) => const HealthTwinScreen(),
      },
    );
  }
}
