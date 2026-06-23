// lib/services/ad_service.dart
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';

class AdService {
  static AdService? _instance;
  static AdService get instance => _instance ??= AdService._();
  AdService._();

  // ⚠️ Replace with your real AdMob IDs before publishing
  static const String _bannerAdUnitIdAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _bannerAdUnitIdIOS =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _interstitialAdUnitIdAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _interstitialAdUnitIdIOS =
      'ca-app-pub-3940256099942544/4411468910';

  static const int _interstitialFrequency = 3;
  int _requestCount = 0;

  InterstitialAd? _interstitialAd;
  bool _isInterstitialReady = false;

  String get bannerAdUnitId => defaultTargetPlatform == TargetPlatform.iOS
      ? _bannerAdUnitIdIOS
      : _bannerAdUnitIdAndroid;

  String get interstitialAdUnitId => defaultTargetPlatform == TargetPlatform.iOS
      ? _interstitialAdUnitIdIOS
      : _interstitialAdUnitIdAndroid;

  Future<void> initialize() async {
    // 1. Check if we are on Web. If yes, stop here.
    if (kIsWeb) {
      debugPrint('AdService: Mobile Ads not supported on Web.');
      return;
    }

    try {
      await MobileAds.instance.initialize();
      _loadInterstitial();
    } catch (e) {
      debugPrint('AdService initialization error: $e');
    }
  }

  void _loadInterstitial() {
    if (kIsWeb) return; // Skip on Web

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialReady = true;
          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _isInterstitialReady = false;
              _interstitialAd = null;
              _loadInterstitial();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _isInterstitialReady = false;
              _interstitialAd = null;
              _loadInterstitial();
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: $error');
          _isInterstitialReady = false;
        },
      ),
    );
  }

  bool onRequestMade() {
    if (kIsWeb) return false; // Never show ads on Web

    _requestCount++;
    if (_requestCount % _interstitialFrequency == 0 && _isInterstitialReady) {
      _interstitialAd?.show();
      return true;
    }
    return false;
  }

  /// Returns null if on Web, otherwise returns a BannerAd
  BannerAd? createBannerAd() {
    if (kIsWeb) return null; // Logic for Web

    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed to load: $error');
          ad.dispose();
        },
      ),
    );
  }

  void dispose() {
    if (!kIsWeb) {
      _interstitialAd?.dispose();
    }
  }
}
