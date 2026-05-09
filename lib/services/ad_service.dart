import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  InterstitialAd? _interstitialAd;
  int _loadAttempts = 0;
  int _actionCount = 0;

  static const int maxFailedLoadAttempts = 3;
  static const int interstitialFrequency = 4;

  // =========================
  // ANDROID AD UNIT IDS
  // =========================
  static const String _androidBanner = 'ca-app-pub-2056549678369851/3956501033';
  static const String _androidInterstitial = 'ca-app-pub-2056549678369851/1330337692';
  static const String _androidNative = 'ca-app-pub-2056549678369851/9150884329';

  // =========================
  // IOS AD UNIT IDS
  // =========================
  static const String _iosBanner = 'ca-app-pub-2056549678369851/3722991304';
  static const String _iosInterstitial = 'ca-app-pub-2056549678369851/1742861070';
  static const String _iosNative = 'ca-app-pub-2056549678369851/7974273682';

  // =========================
  // PLATFORM SAFE GETTERS
  // =========================
  static String get bannerAdUnitId {
    if (Platform.isAndroid) return _androidBanner;
    if (Platform.isIOS) return _iosBanner;
    return '';
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) return _androidInterstitial;
    if (Platform.isIOS) return _iosInterstitial;
    return '';
  }

  static String get nativeAdUnitId {
    if (Platform.isAndroid) return _androidNative;
    if (Platform.isIOS) return _iosNative;
    return '';
  }

  // =========================
  // INIT ADS
  // =========================
  Future<void> init() async {
    await MobileAds.instance.initialize();
    _loadInterstitialAd();
  }

  // =========================
  // INTERSTITIAL
  // =========================
  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _loadAttempts = 0;

          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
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

          if (_loadAttempts < maxFailedLoadAttempts) {
            _loadInterstitialAd();
          }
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
      } else {
        _loadInterstitialAd();
      }
    }
  }

  /// Alias for showInterstitial to maintain backward compatibility with CalculatorScreen
  void showInterstitialAd({bool force = false}) {
    showInterstitial(force: force);
  }

  /// Alias for showInterstitial to maintain compatibility with Tools screens
  void showInterstitialIfReady() {
    showInterstitial();
  }

  void dispose() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }

  // =========================
  // BANNER
  // =========================
  static BannerAd loadBanner({
    required Function(Ad) onAdLoaded,
    required Function(Ad, LoadAdError) onAdFailedToLoad,
  }) {
    final banner = BannerAd(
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

    banner.load();
    return banner;
  }

  // =========================
  // NATIVE
  // =========================
  static NativeAd loadNative({
    required Function(Ad) onAdLoaded,
    required Function(Ad, LoadAdError) onAdFailedToLoad,
  }) {
    final native = NativeAd(
      adUnitId: nativeAdUnitId,
      factoryId: 'listTile',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onAdFailedToLoad(ad, error);
        },
      ),
    );

    native.load();
    return native;
  }
}
