import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import 'ad_ids.dart';
import 'ads_backend.dart';
import 'ads_backend_stub.dart';

AdsBackend createAdsBackend() {
  if (Platform.isAndroid || Platform.isIOS) {
    return MobileAdsBackend();
  }
  return StubAdsBackend();
}

class MobileAdsBackend implements AdsBackend {
  BannerAd? _banner;
  bool _bannerReady = false;

  @override
  bool get supported => true;

  String get _bannerId =>
      defaultTargetPlatform == TargetPlatform.iOS ? AdIds.iosBanner : AdIds.androidBanner;

  String get _rewardedId => defaultTargetPlatform == TargetPlatform.iOS
      ? AdIds.iosRewarded
      : AdIds.androidRewarded;

  @override
  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    await _loadBanner();
  }

  Future<void> _loadBanner() async {
    _banner?.dispose();
    _bannerReady = false;
    final banner = BannerAd(
      size: AdSize.banner,
      adUnitId: _bannerId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => _bannerReady = true,
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _banner = null;
          _bannerReady = false;
        },
      ),
    );
    _banner = banner;
    await banner.load();
  }

  @override
  Future<RewardResult> showRewarded() async {
    final completer = Completer<RewardResult>();
    var earned = false;
    await RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!completer.isCompleted) {
                completer.complete(earned ? RewardResult.earned : RewardResult.dismissed);
              }
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!completer.isCompleted) completer.complete(RewardResult.failed);
            },
          );
          ad.show(
            onUserEarnedReward: (_, reward) {
              earned = true;
            },
          );
        },
        onAdFailedToLoad: (error) {
          if (!completer.isCompleted) completer.complete(RewardResult.failed);
        },
      ),
    );
    return completer.future.timeout(
      const Duration(seconds: 45),
      onTimeout: () => RewardResult.failed,
    );
  }

  @override
  Widget? banner({required bool visible}) {
    if (!visible || !_bannerReady || _banner == null) {
      return const SizedBox(height: 0);
    }
    return SizedBox(
      width: _banner!.size.width.toDouble(),
      height: _banner!.size.height.toDouble(),
      child: AdWidget(ad: _banner!),
    );
  }

  @override
  void dispose() {
    _banner?.dispose();
  }
}
