import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  Timer? _interstitialRetryTimer;
  Timer? _rewardedRetryTimer;

  bool _interstitialLoading = false;
  bool _rewardedLoading = false;
  bool _initialized = false;

  int _interstitialFailures = 0;
  int _rewardedFailures = 0;
  int _actionCount = 0;

  static const int maxFailedLoadAttempts = 3;
  static const int interstitialFrequency = 5;

  static const String _androidBanner = 'ca-app-pub-2056549678369851/3956501033';
  static const String _androidInterstitial =
      'ca-app-pub-2056549678369851/1330337692';
  static const String _androidRewarded =
      'ca-app-pub-2056549678369851/1169999030';

  static const String _iosBanner = 'ca-app-pub-2056549678369851/3722991304';
  static const String _iosInterstitial =
      'ca-app-pub-2056549678369851/1742861070';
  static const String _iosRewarded = 'ca-app-pub-2056549678369851/8410291030';

  static String get bannerAdUnitId =>
      Platform.isAndroid ? _androidBanner : _iosBanner;

  static String get interstitialAdUnitId =>
      Platform.isAndroid ? _androidInterstitial : _iosInterstitial;

  static String get rewardedAdUnitId =>
      Platform.isAndroid ? _androidRewarded : _iosRewarded;

  Future<void> init() async {
    if (_initialized) return;

    await MobileAds.instance.initialize();
    _initialized = true;

    debugPrint('AdMob SDK initialized');

    _loadInterstitialAd();
    _loadRewardedAd();
  }

  void _loadInterstitialAd() {
    if (!_initialized || _interstitialLoading || _interstitialAd != null) {
      return;
    }

    _interstitialRetryTimer?.cancel();
    _interstitialLoading = true;

    debugPrint('AdMob Interstitial: loading');

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialLoading = false;
          _interstitialFailures = 0;
          _interstitialAd = ad;

          debugPrint('AdMob Interstitial: loaded');

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              debugPrint('AdMob Interstitial: dismissed');
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              debugPrint('AdMob Interstitial show error: $error');
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _interstitialLoading = false;
          _interstitialFailures++;

          debugPrint(
            'AdMob Interstitial load error: '
            'code=${error.code}, '
            'domain=${error.domain}, '
            'message=${error.message}',
          );

          if (_interstitialFailures < maxFailedLoadAttempts) {
            _interstitialRetryTimer = Timer(
              Duration(seconds: 30 * _interstitialFailures),
              _loadInterstitialAd,
            );
          }
        },
      ),
    );
  }

  void showInterstitial({bool force = false}) {
    _actionCount++;

    if (!force && _actionCount < interstitialFrequency) {
      return;
    }

    final ad = _interstitialAd;

    if (ad == null) {
      debugPrint('AdMob Interstitial: not ready');
      _loadInterstitialAd();
      return;
    }

    _interstitialAd = null;
    _actionCount = 0;

    debugPrint('AdMob Interstitial: showing');
    ad.show();
  }

  void showInterstitialAd({bool force = false}) =>
      showInterstitial(force: force);

  void showInterstitialIfReady() => showInterstitial();

  void _loadRewardedAd() {
    if (!_initialized || _rewardedLoading || _rewardedAd != null) {
      return;
    }

    _rewardedRetryTimer?.cancel();
    _rewardedLoading = true;

    debugPrint('AdMob Rewarded: loading');

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedLoading = false;
          _rewardedFailures = 0;
          _rewardedAd = ad;

          debugPrint('AdMob Rewarded: loaded');
        },
        onAdFailedToLoad: (error) {
          _rewardedLoading = false;
          _rewardedFailures++;

          debugPrint(
            'AdMob Rewarded load error: '
            'code=${error.code}, '
            'domain=${error.domain}, '
            'message=${error.message}',
          );

          if (_rewardedFailures < maxFailedLoadAttempts) {
            _rewardedRetryTimer = Timer(
              Duration(seconds: 30 * _rewardedFailures),
              _loadRewardedAd,
            );
          }
        },
      ),
    );
  }

  void showRewardedAd({required Function() onRewardEarned}) {
    final ad = _rewardedAd;

    if (ad == null) {
      debugPrint('AdMob Rewarded: not ready');
      onRewardEarned();
      _loadRewardedAd();
      return;
    }

    _rewardedAd = null;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('AdMob Rewarded show error: $error');
        ad.dispose();
        _loadRewardedAd();
        // Ad unavailable: allow export without an ad.
        onRewardEarned();
      },
    );

    debugPrint('AdMob Rewarded: showing');

    ad.show(
      onUserEarnedReward: (ad, reward) {
        debugPrint('AdMob Rewarded: reward earned');
        onRewardEarned();
      },
    );
  }

  static BannerAd loadBanner({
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
          debugPrint('AdMob Banner load error: $error');
          ad.dispose();
          onAdFailedToLoad(ad, error);
        },
      ),
    )..load();
  }
}
