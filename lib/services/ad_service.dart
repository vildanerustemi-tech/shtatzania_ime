import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';
import 'package:flutter/material.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  InterstitialAd? _interstitialAd;
  int _interstitialLoadAttempts = 0;
  int _actionCount = 0;
  static const int maxFailedLoadAttempts = 3;
  static const int interstitialFrequency = 3; // Show every 3 actions

  Future<void> init() async {
    await MobileAds.instance.initialize();
    _loadInterstitialAd();
  }

  // --- Ad Unit IDs (Updated with New IDs) ---
  static String get bannerAdUnitId {
    if (Platform.isAndroid) return 'ca-app-pub-2056549678369851/4980883029';
    return 'ca-app-pub-3940256099942544/6300978111'; // Test ID
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) return 'ca-app-pub-2056549678369851/6166717044';
    return 'ca-app-pub-3940256099942544/1033173712'; // Test ID
  }

  static String get nativeAdUnitId {
    if (Platform.isAndroid) return 'ca-app-pub-2056549678369851/8728556348';
    return 'ca-app-pub-3940256099942544/2247696110'; // Test ID
  }

  // --- Interstitial Logic ---
  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _interstitialLoadAttempts = 0;
          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              ad.dispose();
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
              ad.dispose();
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          _interstitialLoadAttempts++;
          _interstitialAd = null;
          if (_interstitialLoadAttempts <= maxFailedLoadAttempts) {
            _loadInterstitialAd();
          }
        },
      ),
    );
  }

  void showInterstitialAd({bool force = false}) {
    _actionCount++;
    if (force || _actionCount >= interstitialFrequency) {
      if (_interstitialAd != null) {
        _interstitialAd!.show();
        _actionCount = 0;
      } else {
        _loadInterstitialAd();
      }
    }
  }

  // --- Banner Logic ---
  static BannerAd createBannerAd({
    required Function(Ad) onAdLoaded,
    required Function(Ad, LoadAdError) onAdFailedToLoad,
  }) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onAdFailedToLoad(ad, error);
        },
      ),
    );
  }

  // --- Native Ad Helper ---
  static NativeAd createNativeAd({
    required Function(Ad) onAdLoaded,
    required Function(Ad, LoadAdError) onAdFailedToLoad,
  }) {
    return NativeAd(
      adUnitId: nativeAdUnitId,
      factoryId: 'listTile', // Requires native implementation on Android side
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onAdFailedToLoad(ad, error);
        },
      ),
    )..load();
  }
}
