import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_usage_tracker.dart';
import 'native_config_service.dart';

/// AdService - Centralized ad management matching Kotlin's AdManager
/// 
/// Handles:
/// - Banner Ads
/// - Interstitial Ads
/// - App Open Ads
/// - Smart ad conditions (2nd launch, 15-min gap)
/// - Premium status (disable ads)
class AdService {
  static AdService? _instance;
  
  /// Get the singleton instance. Returns null if not initialized.
  static AdService? get instanceOrNull => _instance;
  
  /// Get the singleton instance. Throws if not initialized.
  static AdService get instance {
    if (_instance == null) {
      throw StateError('AdService not initialized. Call AdService.initialize() first.');
    }
    return _instance!;
  }
  
  /// Check if AdService is initialized
  static bool get isInitialized => _instance != null;

  final AppUsageTracker _usageTracker;
  bool _isAdSdkInitialized = false;
  bool _adsEnabled = true;

  // Ad Unit IDs - loaded from local.properties via platform channel
  late String _bannerAdUnitId;
  late String _interstitialAdUnitId;
  late String _appOpenAdUnitId;

  // Cached ads
  InterstitialAd? _interstitialAd;
  AppOpenAd? _appOpenAd;
  bool _isShowingAd = false;

  AdService._(this._usageTracker);

  /// Initialize the ad service
  static Future<AdService> initialize() async {
    if (_instance != null) return _instance!;

    final prefs = await SharedPreferences.getInstance();
    final usageTracker = AppUsageTracker(prefs);
    
    _instance = AdService._(usageTracker);
    await _instance!._init();
    
    return _instance!;
  }

  Future<void> _init() async {
    if (_isAdSdkInitialized) return;

    // Load Ad IDs from native config (local.properties)
    final adConfig = await NativeConfigService.getAdConfig();
    _bannerAdUnitId = adConfig['bannerId'] ?? 'ca-app-pub-3940256099942544/9214589741';
    _interstitialAdUnitId = adConfig['interstitialId'] ?? 'ca-app-pub-3940256099942544/1033173712';
    _appOpenAdUnitId = adConfig['appOpenId'] ?? 'ca-app-pub-3940256099942544/9257395921';

    await MobileAds.instance.initialize();
    _isAdSdkInitialized = true;

    // Increment launch count
    await _usageTracker.incrementLaunchCount();

    // Preload ads
    _loadInterstitialAd();
    _loadAppOpenAd();
  }

  // ==================== Banner Ads ====================

  /// Create a banner ad for display
  BannerAd createBannerAd({
    required void Function(Ad) onAdLoaded,
    required void Function(Ad, LoadAdError) onAdFailedToLoad,
  }) {
    return BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
    );
  }

  // ==================== Interstitial Ads ====================

  void _loadInterstitialAd() {
    if (!_adsEnabled) return;

    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              _loadInterstitialAd(); // Preload next
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _interstitialAd = null;
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial ad failed to load: ${error.message}');
        },
      ),
    );
  }

  /// Show interstitial ad
  Future<void> showInterstitialAd({VoidCallback? onAdDismissed}) async {
    if (!_adsEnabled || _interstitialAd == null) {
      onAdDismissed?.call();
      return;
    }

    if (!_usageTracker.shouldShowAd()) {
      onAdDismissed?.call();
      return;
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _loadInterstitialAd();
        _usageTracker.recordAdShown();
        onAdDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitialAd = null;
        onAdDismissed?.call();
      },
    );

    await _interstitialAd!.show();
  }

  bool get isInterstitialReady => _interstitialAd != null;

  // ==================== App Open Ads ====================

  void _loadAppOpenAd() {
    if (!_adsEnabled) return;

    AppOpenAd.load(
      adUnitId: _appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
        },
        onAdFailedToLoad: (error) {
          debugPrint('App Open ad failed to load: ${error.message}');
        },
      ),
    );
  }

  /// Show app open ad with smart conditions
  /// - Only from 2nd app launch
  /// - Minimum 15 minutes between ads
  Future<void> showAppOpenAdIfAvailable({VoidCallback? onAdDismissed}) async {
    if (!_adsEnabled || _appOpenAd == null || _isShowingAd) {
      onAdDismissed?.call();
      return;
    }

    if (!_usageTracker.shouldShowAd()) {
      onAdDismissed?.call();
      return;
    }

    _isShowingAd = true;

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        _isShowingAd = false;
        ad.dispose();
        _appOpenAd = null;
        _loadAppOpenAd();
        _usageTracker.recordAdShown();
        onAdDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _isShowingAd = false;
        ad.dispose();
        _appOpenAd = null;
        onAdDismissed?.call();
      },
      onAdShowedFullScreenContent: (ad) {
        _isShowingAd = true;
      },
    );

    await _appOpenAd!.show();
  }

  // ==================== Premium Control ====================

  /// Disable ads for premium users
  void disableAds() {
    _adsEnabled = false;
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _appOpenAd?.dispose();
    _appOpenAd = null;
  }

  /// Enable ads
  void enableAds() {
    _adsEnabled = true;
    _loadInterstitialAd();
    _loadAppOpenAd();
  }

  bool get adsEnabled => _adsEnabled;
}
