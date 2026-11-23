import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  Timer? _retryTimer;
  bool _isLoaded = false;
  int _retryCount = 0;
  int _generation = 0;

  static const _retryDelays = [
    Duration(seconds: 30),
    Duration(seconds: 60),
    Duration(seconds: 120),
  ];

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    if (!mounted) return;

    _retryTimer?.cancel();
    final generation = ++_generation;

    final oldAd = _bannerAd;
    _bannerAd = null;
    _isLoaded = false;
    oldAd?.dispose();

    debugPrint('AdMob Banner: requesting real ad');

    final ad = AdService.loadBanner(
      onAdLoaded: (ad) {
        if (!mounted || generation != _generation) {
          ad.dispose();
          return;
        }

        debugPrint('AdMob Banner: loaded successfully');

        _retryCount = 0;
        setState(() {
          _bannerAd = ad as BannerAd;
          _isLoaded = true;
        });
      },
      onAdFailedToLoad: (ad, error) {
        if (!mounted || generation != _generation) return;

        debugPrint(
          'AdMob Banner failed: code=${error.code}, '
          'domain=${error.domain}, message=${error.message}',
        );

        setState(() {
          _bannerAd = null;
          _isLoaded = false;
        });

        if (_retryCount >= _retryDelays.length) return;

        final delay = _retryDelays[_retryCount];
        _retryCount++;

        debugPrint('AdMob Banner: retrying in ${delay.inSeconds}s');

        _retryTimer = Timer(delay, () {
          if (mounted && generation == _generation) {
            _loadAd();
          }
        });
      },
    );

    if (_bannerAd == null && generation == _generation) {
      _bannerAd = ad;
    }
  }

  @override
  void dispose() {
    _generation++;
    _retryTimer?.cancel();
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null) {
      return const SizedBox(height: 50);
    }

    return SafeArea(
      child: Container(
        alignment: Alignment.center,
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: AdWidget(ad: _bannerAd!),
      ),
    );
  }
}
