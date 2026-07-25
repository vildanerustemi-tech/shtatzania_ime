import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  int _loadAttempts = 0;
  int _actionCount = 0;

  static const int maxFailedLoadAttempts = 3;
  static const int interstitialFrequency = 5;

  // =========================
  // PRODUCTION AD UNIT IDS
  // =========================
  static const String _androidBanner = 'ca-app-pub-2056549678369851/3956501033';
  static const String _androidInterstitial = 'ca-app-pub-2056549678369851/1330337692';
  static const String _androidRewarded = 'ca-app-pub-2056549678369851/1169999030';

  static const String _iosBanner = 'ca-app-pub-2056549678369851/3722991304';
  static const String _iosInterstitial = 'ca-app-pub-2056549678369851/1742861070';
  static const String _iosRewarded = 'ca-app-pub-2056549678369851/8410291030';

  static String get bannerAdUnitId {
    return Platform.isAndroid ? _androidBanner : _iosBanner;
  }

  static String get interstitialAdUnitId {
    return Platform.isAndroid ? _androidInterstitial : _iosInterstitial;
  }

  static String get rewardedAdUnitId {
    return Platform.isAndroid ? _androidRewarded : _iosRewarded;
  }

  Future<void> init() async {
    await MobileAds.instance.initialize();
    _loadInterstitialAd();
    _loadRewardedAd();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _loadAttempts = 0;
          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _loadAttempts++;
          _interstitialAd = null;
          if (_loadAttempts < maxFailedLoadAttempts) _loadInterstitialAd();
        },
      ),
    );
  }

  void showInterstitial({bool force = false}) {
    _actionCount++;
    if (force || _actionCount >= interstitialFrequency) {
      if (_interstitialAd != null) {
        _interstitialAd!.show();
        _interstitialAd = null;
        _actionCount = 0;
        _loadInterstitialAd();
      }
    }
  }

  void showInterstitialAd({bool force = false}) => showInterstitial(force: force);
  void showInterstitialIfReady() => showInterstitial();

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _loadAttempts = 0;
        },
        onAdFailedToLoad: (error) {
          _loadAttempts++;
          _rewardedAd = null;
          if (_loadAttempts < maxFailedLoadAttempts) _loadRewardedAd();
        },
      ),
    );
  }

  void showRewardedAd({required Function() onRewardEarned}) {
    if (_rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _loadRewardedAd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _loadRewardedAd();
        },
      );
      _rewardedAd!.show(onUserEarnedReward: (ad, reward) => onRewardEarned());
      _rewardedAd = null;
    } else {
      onRewardEarned(); 
      _loadRewardedAd();
    }
  }

  static BannerAd loadBanner({required Function(Ad) onAdLoaded, required Function(Ad, LoadAdError) onAdFailedToLoad}) {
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
    )..load();
  }
}
