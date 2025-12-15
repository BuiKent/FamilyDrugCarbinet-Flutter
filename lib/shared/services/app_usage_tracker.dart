import 'package:shared_preferences/shared_preferences.dart';

/// AppUsageTracker - Tracks app usage for smart ad conditions
/// 
/// Matches Kotlin's AppUsageTracker:
/// - Launch count (show ads from 2nd launch)
/// - Last ad shown time (15-min gap between ads)
class AppUsageTracker {
  static const _launchCountKey = 'app_launch_count';
  static const _lastAdShownKey = 'last_ad_shown_time';
  static const _minAdIntervalMs = 15 * 60 * 1000; // 15 minutes

  final SharedPreferences _prefs;

  AppUsageTracker(this._prefs);

  /// Get current launch count
  int get launchCount => _prefs.getInt(_launchCountKey) ?? 0;

  /// Check if this is at least the 2nd launch
  bool get isSecondLaunchOrLater => launchCount >= 2;

  /// Increment launch count (call this on app startup)
  Future<void> incrementLaunchCount() async {
    final current = launchCount;
    await _prefs.setInt(_launchCountKey, current + 1);
  }

  /// Check if enough time has passed since last ad
  bool canShowAd() {
    final lastShown = _prefs.getInt(_lastAdShownKey) ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    return (now - lastShown) >= _minAdIntervalMs;
  }

  /// Check if ad should be shown (2nd launch + 15-min gap)
  bool shouldShowAd() {
    return isSecondLaunchOrLater && canShowAd();
  }

  /// Record that an ad was shown
  Future<void> recordAdShown() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _prefs.setInt(_lastAdShownKey, now);
  }

  /// Reset (for testing)
  Future<void> reset() async {
    await _prefs.remove(_launchCountKey);
    await _prefs.remove(_lastAdShownKey);
  }
}
