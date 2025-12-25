import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../shared/widgets/floating_bottom_nav.dart';
import '../../shared/widgets/banner_ad_widget.dart';
import '../../shared/services/ad_service.dart';
import '../../state/app_state.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../home/home_state.dart';
import '../schedule/schedule_list_screen.dart';
import '../scanner/scanner_screen.dart';
import '../scanner/cabinet_scan_screen.dart';
import '../settings/settings_screen.dart';
import '../../theme/app_dimensions.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  static const routeName = '/home';

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  bool _hasShownAppOpenAd = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasShownAppOpenAd && AdService.isInitialized) {
        _hasShownAppOpenAd = true;
        AdService.instance.showAppOpenAdIfAvailable();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final appState = AppStateScope.of(context);
    final isPremium = appState.isPremium;
    
    // 5 tabs matching KMP app: Home, Schedule, Scanner (center), History, Settings
    final pages = [
      const HomeScreen(),
      const ScheduleListScreen(),
      CabinetScanScreen(
        isActive: _index == 2, 
        onBack: () {
          final homeState = HomeStateProvider.maybeOf(context);
          homeState?.refresh();
          setState(() => _index = 0);
        },
      ),
      const HistoryScreen(),
      const SettingsScreen(),
    ];
    
    // Navigation items with icons matching KMP app
    final navItems = [
      FloatingBottomNavItem(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        label: copy.navHome,
      ),
      FloatingBottomNavItem(
        icon: Icons.alarm_outlined,
        selectedIcon: Icons.alarm,
        label: copy.navSchedule,
      ),
      FloatingBottomNavItem(
        icon: Icons.camera_alt_outlined,
        selectedIcon: Icons.camera_alt,
        label: copy.navScan,
      ),
      FloatingBottomNavItem(
        icon: Icons.history_outlined,
        selectedIcon: Icons.history,
        label: copy.navHistory,
      ),
      FloatingBottomNavItem(
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
        label: copy.navSettings,
      ),
    ];
    
    // System bottom padding (gesture area + navigation)
    final systemPadding = MediaQuery.of(context).padding.bottom;
    
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        debugPrint('🏠 [HomeShell] onPopInvokedWithResult: didPop=$didPop, currentIndex=$_index');
        if (didPop) return;
        if (mounted) {
          debugPrint('🏠 [HomeShell] Forcing navigation back to Home tab');
          setState(() => _index = 0);
        }
      },
      child: GlassScaffold(
        extendBody: false, // Ensure body is pushed up by bottomNavigationBar
        safeAreaTop: false, // Let child pages handle their own status bar immersion
        body: IndexedStack(
          index: _index,
          children: pages,
        ),
        // Custom bottom section with Banner + Nav
        // Hide bottom bar when on Scanner tab (index 2) as per user request
        bottomNavigationBar: _index == 2 
          ? const SizedBox.shrink() 
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Floating Nav Bar (on TOP)
                FloatingBottomNav(
                  currentIndex: _index,
                  onTap: (value) async {
                  debugPrint('🏠 [HomeShell] Tab changed: $_index -> $value');
                  
                  // If we were on scan tab and moving away, we might want to refresh
                  if (_index == 2 && value == 0) {
                    final homeState = HomeStateProvider.maybeOf(context);
                    homeState?.refresh();
                  }
                  
                  setState(() => _index = value);
                },
                  items: navItems,
                ),
                // 2. Gap between nav and banner
                if (!isPremium) ...[
                  const SizedBox(height: 2),
                  // 3. Banner Ad (at BOTTOM, just above system area)
                  const BannerAdWidget(),
                ],
                // 4. System safe area padding
                SizedBox(height: systemPadding + AppSpacing.xs),
              ],
            ),
      ),
    );
  }
}
