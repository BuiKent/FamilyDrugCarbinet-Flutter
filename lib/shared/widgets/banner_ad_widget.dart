import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/ad_service.dart';
import '../../state/app_state.dart';
import '../../features/premium/premium_screen.dart';

/// BannerAdWidget - Displays a banner ad with info icon
/// Matches Kotlin's BannerAd component with Premium navigation
class BannerAdWidget extends StatefulWidget {
  final VoidCallback? onNavigateToPremium;

  const BannerAdWidget({super.key, this.onNavigateToPremium});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  bool _isAdLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isAdLoading && !_isAdLoaded) {
      _loadAd();
    }
  }

  void _loadAd() {
    if (!AdService.isInitialized) return;
    
    final appState = AppStateScope.of(context);
    if (appState.isPremium) return;
    
    if (!AdService.instance.adsEnabled) return;
    
    _isAdLoading = true;
    
    _bannerAd = AdService.instance.createBannerAd(
      onAdLoaded: (ad) {
        if (mounted) {
          setState(() => _isAdLoaded = true);
        }
      },
      onAdFailedToLoad: (ad, error) {
        debugPrint('Banner ad failed to load: ${error.message}');
        ad.dispose();
        _isAdLoading = false;
      },
    );

    _bannerAd!.load();
  }

  void _navigateToPremium() {
    if (widget.onNavigateToPremium != null) {
      widget.onNavigateToPremium!();
    } else {
      Navigator.of(context).pushNamed(PremiumScreen.routeName);
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    if (appState.isPremium) return const SizedBox.shrink();

    if (!_isAdLoaded || _bannerAd == null) {
      return const SizedBox(height: 50);
    }

    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: Stack(
        children: [
          Center(child: AdWidget(ad: _bannerAd!)),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: _navigateToPremium,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Color(0xFFFF9800),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
