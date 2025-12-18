import 'package:flutter/services.dart';

/// Native config service to get values from Android/iOS native code
class NativeConfigService {
  static const _channel = MethodChannel('com.superkent.familydrugcarbinet/config');
  
  static Map<String, String>? _cachedAdConfig;

  /// Get Ad configuration from native code
  /// Returns cached value if already fetched
  static Future<Map<String, String>> getAdConfig() async {
    if (_cachedAdConfig != null) return _cachedAdConfig!;
    
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>('getAdConfig');
      if (result != null) {
        _cachedAdConfig = result.map((k, v) => MapEntry(k.toString(), v.toString()));
        return _cachedAdConfig!;
      }
    } catch (e) {
      // Fallback to test IDs if native call fails
      return _getDefaultAdConfig();
    }
    
    return _getDefaultAdConfig();
  }
  
  static Map<String, String> _getDefaultAdConfig() {
    return {
      'bannerId': 'ca-app-pub-3940256099942544/9214589741',
      'interstitialId': 'ca-app-pub-3940256099942544/1033173712',
      'appOpenId': 'ca-app-pub-3940256099942544/9257395921',
    };
  }

  /// Get banner ad ID
  static Future<String> getBannerAdId() async {
    final config = await getAdConfig();
    return config['bannerId'] ?? _getDefaultAdConfig()['bannerId']!;
  }

  /// Get interstitial ad ID
  static Future<String> getInterstitialAdId() async {
    final config = await getAdConfig();
    return config['interstitialId'] ?? _getDefaultAdConfig()['interstitialId']!;
  }

  /// Get app open ad ID
  static Future<String> getAppOpenAdId() async {
    final config = await getAdConfig();
    return config['appOpenId'] ?? _getDefaultAdConfig()['appOpenId']!;
  }
}
