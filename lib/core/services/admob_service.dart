import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// ═══════════════════════════════════════════════════════════════
// 🏪 AdMobService - Professional Ad Management Service
// ═══════════════════════════════════════════════════════════════

/// Ad error model
class AdError {
  const AdError({required this.message, this.code, this.domain});

  final String message;
  final int? code;
  final String? domain;

  @override
  String toString() => 'AdError(message: $message, code: $code, domain: $domain)';
}

/// Ad event data model
class AdEvent {
  const AdEvent({
    required this.type,
    this.error,
    this.rewardAmount,
    this.rewardType,
  });

  final AdEventType type;
  final AdError? error;
  final int? rewardAmount;
  final String? rewardType;

  @override
  String toString() => 'AdEvent(type: $type, error: $error, rewardAmount: $rewardAmount, rewardType: $rewardType)';
}

/// Types of ad events broadcasted via the event stream
enum AdEventType {
  initialized,
  bannerLoaded,
  bannerFailed,
  bannerShowed,
  bannerDisposed,
  interstitialLoaded,
  interstitialFailed,
  interstitialShowed,
  interstitialDismissed,
  interstitialFrequencySkipped,
  rewardedLoaded,
  rewardedFailed,
  rewardedShowed,
  rewardEarned,
  nativeLoaded,
  nativeFailed,
  nativeShowed,
  appOpenLoaded,
  appOpenFailed,
  appOpenShowed,
  appOpenDismissed,
  premiumActivated,
  premiumDeactivated,
  adBlockedByPremium,
}

class AdMobService {
  factory AdMobService() => _instance;
  AdMobService._internal();
  static final AdMobService _instance = AdMobService._internal();

  // ─── Ad Instances ───
  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  NativeAd? _nativeAd;
  AppOpenAd? _appOpenAd;

  // ─── State ───
  bool _isPremium = false;
  bool _isInitialized = false;
  int _interstitialFrequency = 3;
  int _interstitialCounter = 0;

  // ─── Configuration ───
  AdUnitIds _adUnitIds = const AdUnitIds();

  // ─── Event Stream ───
  StreamController<AdEvent>? _eventController;

  /// AppOpen ad unit ID (null if not set)
  String? get appOpenAdUnitId => _adUnitIds.appOpen;

  // ════════════════════════════════════════════
  // Getters
  // ════════════════════════════════════════════

  BannerAd? get bannerAd => _bannerAd;

  /// Banner ad unit ID (null if not set)
  String? get bannerAdUnitId => _adUnitIds.banner;

  Stream<AdEvent> get events {
    _eventController ??= StreamController<AdEvent>.broadcast();
    return _eventController!.stream;
  }

  /// Interstitial ad unit ID (null if not set)
  String? get interstitialAdUnitId => _adUnitIds.interstitial;

  int get interstitialFrequency => _interstitialFrequency;

  bool get isAppOpenLoaded => _appOpenAd != null;

  bool get isBannerLoaded => _bannerAd != null;

  bool get isInitialized => _isInitialized;

  bool get isInterstitialLoaded => _interstitialAd != null;

  bool get isNativeAdLoaded => _nativeAd != null;

  bool get isPremiumUser => _isPremium;

  bool get isRewardedLoaded => _rewardedAd != null;

  NativeAd? get nativeAd => _nativeAd;

  /// Native ad unit ID (null if not set)
  String? get nativeAdUnitId => _adUnitIds.native;

  /// Rewarded ad unit ID (null if not set)
  String? get rewardedAdUnitId => _adUnitIds.rewarded;

  /// 🆕 Creates and loads a BannerAd with callbacks (v5.x compatible)
  BannerAd createBannerAd({
    required AdSize size,
    required void Function(BannerAd ad) onLoaded,
    required void Function(LoadAdError error) onFailed,
  }) {
    if (_isPremium) {
      return BannerAd(
        adUnitId: _adUnitIds.banner ?? '',
        size: size,
        request: const AdRequest(),
        listener: const BannerAdListener(),
      );
    }
    if (_adUnitIds.banner == null || _adUnitIds.banner!.isEmpty) {
      _emit(
        const AdEvent(
          type: AdEventType.bannerFailed,
          error: AdError(message: 'Banner ad unit ID is not set'),
        ),
      );
      return BannerAd(
        adUnitId: '',
        size: size,
        request: const AdRequest(),
        listener: const BannerAdListener(),
      );
    }

    return BannerAd(
      adUnitId: _adUnitIds.banner!,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _bannerAd = ad as BannerAd;
          _emit(const AdEvent(type: AdEventType.bannerLoaded));
          onLoaded(ad);
        },
        onAdFailedToLoad: (ad, error) {
          unawaited(ad.dispose());
          _bannerAd = null;
          _emit(
            AdEvent(
              type: AdEventType.bannerFailed,
              error: AdError(message: error.message, code: error.code, domain: error.domain),
            ),
          );
          onFailed(error);
        },
        onAdOpened: (ad) => _emit(const AdEvent(type: AdEventType.bannerShowed)),
      ),
    )..load();
  }

  /// 🆕 Creates and loads a NativeAd with callbacks (v5.x compatible)
  NativeAd createNativeAd({
    required NativeTemplateStyle style,
    required void Function(NativeAd ad) onLoaded,
    required void Function(LoadAdError error) onFailed,
  }) {
    if (_isPremium) {
      return NativeAd(
        adUnitId: _adUnitIds.native ?? '',
        request: const AdRequest(),
        factoryId: 'listTile',
        listener: NativeAdListener(),
      );
    }
    if (_adUnitIds.native == null || _adUnitIds.native!.isEmpty) {
      _emit(
        const AdEvent(
          type: AdEventType.nativeFailed,
          error: AdError(message: 'Native ad unit ID is not set'),
        ),
      );
      return NativeAd(
        adUnitId: '',
        request: const AdRequest(),
        factoryId: 'listTile',
        listener: NativeAdListener(),
      );
    }

    return NativeAd(
      adUnitId: _adUnitIds.native!,
      request: const AdRequest(),
      factoryId: 'listTile',
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          _nativeAd = ad as NativeAd;
          _emit(const AdEvent(type: AdEventType.nativeLoaded));
          onLoaded(ad);
        },
        onAdFailedToLoad: (ad, error) {
          unawaited(ad.dispose());
          _nativeAd = null;
          _emit(
            AdEvent(
              type: AdEventType.nativeFailed,
              error: AdError(message: error.message, code: error.code, domain: error.domain),
            ),
          );
          onFailed(error);
        },
        onAdOpened: (ad) => _emit(const AdEvent(type: AdEventType.nativeShowed)),
      ),
    )..load();
  }

  // ════════════════════════════════════════════
  // Global Management
  // ════════════════════════════════════════════

  Future<void> dispose() async {
    await disposeAllAds();
    await _eventController?.close();
    _eventController = null;
    _isInitialized = false;
  }

  Future<void> disposeAllAds() async {
    await disposeBanner();
    await disposeInterstitial();
    await disposeRewarded();
    await disposeNativeAd();
    await disposeAppOpenAd();
  }

  Future<void> disposeAppOpenAd() async {
    try {
      await _appOpenAd?.dispose();
      _appOpenAd = null;
    } on Object catch (_) {}
  }

  Future<void> disposeBanner() async {
    try {
      await _bannerAd?.dispose();
      _bannerAd = null;
      _emit(const AdEvent(type: AdEventType.bannerDisposed));
    } on Object catch (_) {}
  }

  Future<void> disposeInterstitial() async {
    try {
      await _interstitialAd?.dispose();
      _interstitialAd = null;
    } on Object catch (_) {}
  }

  /// 🆕 Disposes the InterstitialAd
  Future<void> disposeInterstitialAd() async {
    await disposeInterstitial();
  }

  Future<void> disposeNativeAd() async {
    try {
      await _nativeAd?.dispose();
      _nativeAd = null;
    } on Object catch (_) {}
  }

  // ════════════════════════════════════════════
  // Banner Ad
  // ════════════════════════════════════════════

  Future<void> disposeRewarded() async {
    try {
      await _rewardedAd?.dispose();
      _rewardedAd = null;
    } on Object catch (_) {}
  }

  /// 🆕 Disposes the RewardedAd
  Future<void> disposeRewardedAd() async {
    await disposeRewarded();
  }

  // ════════════════════════════════════════════
  // Interstitial Ad
  // ════════════════════════════════════════════

  // ════════════════════════════════════════════
  // Initialization
  // ════════════════════════════════════════════

  Future<void> initialize({AdUnitIds? adUnitIds}) async {
    if (_isInitialized) {
      return;
    }
    try {
      if (adUnitIds != null) {
        _adUnitIds = adUnitIds;
      }
      await MobileAds.instance.initialize();
      _isInitialized = true;
      _emit(const AdEvent(type: AdEventType.initialized));
    } on Object catch (e) {
      _emit(
        AdEvent(
          type: AdEventType.initialized,
          error: AdError(message: 'Initialization failed: $e'),
        ),
      );
    }
  }

  // ════════════════════════════════════════════
  // App Open Ad
  // ════════════════════════════════════════════

  Future<void> loadAppOpenAd() async {
    if (_isPremium) {
      return;
    }
    if (_adUnitIds.appOpen == null || _adUnitIds.appOpen!.isEmpty) {
      _emit(
        const AdEvent(
          type: AdEventType.appOpenFailed,
          error: AdError(message: 'AppOpen ad unit ID is not set'),
        ),
      );
      return;
    }
    try {
      await _appOpenAd?.dispose();
      _appOpenAd = null;
      await AppOpenAd.load(
        adUnitId: _adUnitIds.appOpen!,
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
            _appOpenAd = ad;
            _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
              onAdShowedFullScreenContent: (ad) => _emit(const AdEvent(type: AdEventType.appOpenShowed)),
              onAdDismissedFullScreenContent: (ad) {
                unawaited(ad.dispose());
                _appOpenAd = null;
                unawaited(loadAppOpenAd());
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                unawaited(ad.dispose());
                _appOpenAd = null;
                _emit(
                  AdEvent(
                    type: AdEventType.appOpenFailed,
                    error: AdError(message: error.message, code: error.code, domain: error.domain),
                  ),
                );
              },
            );
            _emit(const AdEvent(type: AdEventType.appOpenLoaded));
          },
          onAdFailedToLoad: (error) {
            _appOpenAd = null;
            _emit(
              AdEvent(
                type: AdEventType.appOpenFailed,
                error: AdError(message: error.message, code: error.code, domain: error.domain),
              ),
            );
          },
        ),
      );
    } on Object catch (e) {
      await _appOpenAd?.dispose();
      _appOpenAd = null;
      _emit(
        AdEvent(
          type: AdEventType.appOpenFailed,
          error: AdError(message: 'AppOpen load exception: $e'),
        ),
      );
    }
  }

  Future<void> loadBanner() async {
    if (_isPremium) {
      return;
    }
    if (_adUnitIds.banner == null || _adUnitIds.banner!.isEmpty) {
      _emit(
        const AdEvent(
          type: AdEventType.bannerFailed,
          error: AdError(message: 'Banner ad unit ID is not set'),
        ),
      );
      return;
    }
    try {
      await _bannerAd?.dispose();
      _bannerAd = null;
      _bannerAd = BannerAd(
        adUnitId: _adUnitIds.banner!,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) => _emit(const AdEvent(type: AdEventType.bannerLoaded)),
          onAdFailedToLoad: (ad, error) {
            unawaited(ad.dispose());
            _bannerAd = null;
            _emit(
              AdEvent(
                type: AdEventType.bannerFailed,
                error: AdError(message: error.message, code: error.code, domain: error.domain),
              ),
            );
          },
          onAdOpened: (ad) => _emit(const AdEvent(type: AdEventType.bannerShowed)),
        ),
      );
      await _bannerAd!.load();
    } on Object catch (e) {
      await _bannerAd?.dispose();
      _bannerAd = null;
      _emit(
        AdEvent(
          type: AdEventType.bannerFailed,
          error: AdError(message: 'Banner load exception: $e'),
        ),
      );
    }
  }

  // ─── Legacy wrappers ───

  Future<void> loadInterstitial() async {
    await loadInterstitialAd();
  }

  /// 🆕 Loads an InterstitialAd with callbacks (v5.x compatible)
  Future<void> loadInterstitialAd({
    VoidCallback? onLoaded,
    VoidCallback? onFailed,
  }) async {
    if (_isPremium) {
      onLoaded?.call();
      return;
    }
    if (_adUnitIds.interstitial == null || _adUnitIds.interstitial!.isEmpty) {
      _emit(
        const AdEvent(
          type: AdEventType.interstitialFailed,
          error: AdError(message: 'Interstitial ad unit ID is not set'),
        ),
      );
      onFailed?.call();
      return;
    }
    try {
      await _interstitialAd?.dispose();
      _interstitialAd = null;
      await InterstitialAd.load(
        adUnitId: _adUnitIds.interstitial!,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialAd = ad;
            _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
              onAdShowedFullScreenContent: (ad) => _emit(const AdEvent(type: AdEventType.interstitialShowed)),
              onAdDismissedFullScreenContent: (ad) {
                unawaited(ad.dispose());
                _interstitialAd = null;
                _emit(const AdEvent(type: AdEventType.interstitialDismissed));
                unawaited(loadInterstitial());
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                unawaited(ad.dispose());
                _interstitialAd = null;
                _emit(
                  AdEvent(
                    type: AdEventType.interstitialFailed,
                    error: AdError(message: error.message, code: error.code, domain: error.domain),
                  ),
                );
              },
            );
            _emit(const AdEvent(type: AdEventType.interstitialLoaded));
            onLoaded?.call();
          },
          onAdFailedToLoad: (error) {
            _interstitialAd = null;
            _emit(
              AdEvent(
                type: AdEventType.interstitialFailed,
                error: AdError(message: error.message, code: error.code, domain: error.domain),
              ),
            );
            onFailed?.call();
          },
        ),
      );
    } on Object catch (e) {
      if (_interstitialAd != null) {
        await _interstitialAd!.dispose();
      }
      _interstitialAd = null;
      _emit(
        AdEvent(
          type: AdEventType.interstitialFailed,
          error: AdError(message: 'Interstitial load exception: $e'),
        ),
      );
      onFailed?.call();
    }
  }

  Future<void> loadNativeAd() async {
    if (_isPremium) {
      return;
    }
    if (_adUnitIds.native == null || _adUnitIds.native!.isEmpty) {
      _emit(
        const AdEvent(
          type: AdEventType.nativeFailed,
          error: AdError(message: 'Native ad unit ID is not set'),
        ),
      );
      return;
    }
    try {
      await _nativeAd?.dispose();
      _nativeAd = null;
      _nativeAd = NativeAd(
        adUnitId: _adUnitIds.native!,
        request: const AdRequest(),
        factoryId: 'listTile',
        listener: NativeAdListener(
          onAdLoaded: (ad) => _emit(const AdEvent(type: AdEventType.nativeLoaded)),
          onAdFailedToLoad: (ad, error) {
            unawaited(ad.dispose());
            _nativeAd = null;
            _emit(
              AdEvent(
                type: AdEventType.nativeFailed,
                error: AdError(message: error.message, code: error.code, domain: error.domain),
              ),
            );
          },
          onAdOpened: (ad) => _emit(const AdEvent(type: AdEventType.nativeShowed)),
        ),
      );
      await _nativeAd!.load();
    } on Object catch (e) {
      await _nativeAd?.dispose();
      _nativeAd = null;
      _emit(
        AdEvent(
          type: AdEventType.nativeFailed,
          error: AdError(message: 'Native load exception: $e'),
        ),
      );
    }
  }

  // ════════════════════════════════════════════
  // Native Ad
  // ════════════════════════════════════════════

  // ─── Legacy wrappers ───

  Future<void> loadRewarded() async {
    await loadRewardedAd();
  }

  /// 🆕 Loads a RewardedAd with callbacks (v5.x compatible)
  Future<void> loadRewardedAd({
    VoidCallback? onLoaded,
    VoidCallback? onFailed,
  }) async {
    if (_isPremium) {
      onLoaded?.call();
      return;
    }
    if (_adUnitIds.rewarded == null || _adUnitIds.rewarded!.isEmpty) {
      _emit(
        const AdEvent(
          type: AdEventType.rewardedFailed,
          error: AdError(message: 'Rewarded ad unit ID is not set'),
        ),
      );
      onFailed?.call();
      return;
    }
    try {
      await _rewardedAd?.dispose();
      _rewardedAd = null;
      await RewardedAd.load(
        adUnitId: _adUnitIds.rewarded!,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _rewardedAd = ad;
            _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
              onAdShowedFullScreenContent: (ad) => _emit(const AdEvent(type: AdEventType.rewardedShowed)),
              onAdDismissedFullScreenContent: (ad) {
                unawaited(ad.dispose());
                _rewardedAd = null;
                unawaited(loadRewarded());
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                unawaited(ad.dispose());
                _rewardedAd = null;
                _emit(
                  AdEvent(
                    type: AdEventType.rewardedFailed,
                    error: AdError(message: error.message, code: error.code, domain: error.domain),
                  ),
                );
              },
            );
            _emit(const AdEvent(type: AdEventType.rewardedLoaded));
            onLoaded?.call();
          },
          onAdFailedToLoad: (error) {
            _rewardedAd = null;
            _emit(
              AdEvent(
                type: AdEventType.rewardedFailed,
                error: AdError(message: error.message, code: error.code, domain: error.domain),
              ),
            );
            onFailed?.call();
          },
        ),
      );
    } on Object catch (e) {
      unawaited(_rewardedAd?.dispose());
      _rewardedAd = null;
      _emit(
        AdEvent(
          type: AdEventType.rewardedFailed,
          error: AdError(message: 'Rewarded load exception: $e'),
        ),
      );
      onFailed?.call();
    }
  }

  // ════════════════════════════════════════════
  // Rewarded Ad
  // ════════════════════════════════════════════

  // ════════════════════════════════════════════
  // Premium / Ad-Free
  // ════════════════════════════════════════════

  void setInterstitialFrequency(int value) {
    var frequency = value;
    if (frequency < 1) {
      frequency = 1;
    }
    _interstitialFrequency = frequency;
  }

  void setPremiumStatus({required bool value}) {
    if (_isPremium == value) {
      return;
    }
    _isPremium = value;
    _emit(
      AdEvent(
        type: value ? AdEventType.premiumActivated : AdEventType.premiumDeactivated,
      ),
    );
    if (value) {
      unawaited(disposeAllAds());
    }
  }

  // Backwards-compatible wrapper for callers using a positional boolean.
  @Deprecated('Use setPremiumStatus(value: ...) with a named parameter')
  // ignore: avoid_positional_boolean_parameters
  void setPremiumStatusPositional(bool value) => setPremiumStatus(value: value);

  // ════════════════════════════════════════════
  // Show Methods (Legacy wrappers)
  // ════════════════════════════════════════════

  Future<bool> showAppOpenAd() async {
    if (_isPremium) {
      _emit(const AdEvent(type: AdEventType.adBlockedByPremium));
      return false;
    }
    if (_appOpenAd == null) {
      _emit(
        const AdEvent(
          type: AdEventType.appOpenFailed,
          error: AdError(message: 'AppOpen ad not loaded'),
        ),
      );
      return false;
    }
    try {
      await _appOpenAd!.show();
      return true;
    } on Object catch (e) {
      _emit(
        AdEvent(
          type: AdEventType.appOpenFailed,
          error: AdError(message: 'AppOpen show exception: $e'),
        ),
      );
      return false;
    }
  }

  Future<bool> showInterstitial() async {
    await showInterstitialAd();
    return true;
  }

  /// 🆕 Shows the loaded InterstitialAd with callbacks (v5.x compatible)
  Future<void> showInterstitialAd({
    VoidCallback? onDismissed,
    VoidCallback? onFailed,
  }) async {
    if (_isPremium) {
      _emit(const AdEvent(type: AdEventType.adBlockedByPremium));
      onFailed?.call();
      return;
    }
    if (_interstitialAd == null) {
      _emit(
        const AdEvent(
          type: AdEventType.interstitialFailed,
          error: AdError(message: 'Interstitial ad not loaded'),
        ),
      );
      onFailed?.call();
      return;
    }
    try {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (ad) => _emit(const AdEvent(type: AdEventType.interstitialShowed)),
        onAdDismissedFullScreenContent: (ad) {
          unawaited(ad.dispose());
          _interstitialAd = null;
          _emit(const AdEvent(type: AdEventType.interstitialDismissed));
          onDismissed?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          unawaited(ad.dispose());
          _interstitialAd = null;
          _emit(
            AdEvent(
              type: AdEventType.interstitialFailed,
              error: AdError(message: error.message, code: error.code, domain: error.domain),
            ),
          );
          onFailed?.call();
        },
      );
      await _interstitialAd!.show();
    } on Object catch (e) {
      _emit(
        AdEvent(
          type: AdEventType.interstitialFailed,
          error: AdError(message: 'Interstitial show exception: $e'),
        ),
      );
      onFailed?.call();
    }
  }

  /// 🆕 Shows InterstitialAd with frequency control + callbacks (v5.x compatible)
  Future<void> showInterstitialWithFrequency({
    VoidCallback? onDismissed,
    VoidCallback? onFailed,
  }) async {
    if (_isPremium) {
      _emit(const AdEvent(type: AdEventType.adBlockedByPremium));
      onFailed?.call();
      return;
    }
    _interstitialCounter++;
    if (_interstitialCounter % _interstitialFrequency != 0) {
      _emit(const AdEvent(type: AdEventType.interstitialFrequencySkipped));
      onFailed?.call();
      return;
    }
    await showInterstitialAd(onDismissed: onDismissed, onFailed: onFailed);
  }

  Future<bool> showRewarded({
    required void Function(int amount, String type) onRewarded,
  }) async {
    await showRewardedAd(onRewarded: onRewarded);
    return true;
  }

  /// 🆕 Shows a RewardedAd with callbacks (v5.x compatible)
  Future<void> showRewardedAd({
    required void Function(int amount, String type) onRewarded,
    VoidCallback? onDismissed,
    VoidCallback? onFailed,
  }) async {
    if (_isPremium) {
      _emit(const AdEvent(type: AdEventType.adBlockedByPremium));
      onFailed?.call();
      return;
    }
    if (_rewardedAd == null) {
      _emit(
        const AdEvent(
          type: AdEventType.rewardedFailed,
          error: AdError(message: 'Rewarded ad not loaded'),
        ),
      );
      onFailed?.call();
      return;
    }
    try {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (ad) => _emit(const AdEvent(type: AdEventType.rewardedShowed)),
        onAdDismissedFullScreenContent: (ad) {
          unawaited(ad.dispose());
          _rewardedAd = null;
          onDismissed?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          unawaited(ad.dispose());
          _rewardedAd = null;
          _emit(
            AdEvent(
              type: AdEventType.rewardedFailed,
              error: AdError(message: error.message, code: error.code, domain: error.domain),
            ),
          );
          onFailed?.call();
        },
      );
      await _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          final amount = reward.amount.toInt();
          final type = reward.type;
          onRewarded(amount, type);
          _emit(
            AdEvent(
              type: AdEventType.rewardEarned,
              rewardAmount: amount,
              rewardType: type,
            ),
          );
        },
      );
    } on Object catch (e) {
      _emit(
        AdEvent(
          type: AdEventType.rewardedFailed,
          error: AdError(message: 'Rewarded show exception: $e'),
        ),
      );
      onFailed?.call();
    }
  }

  void _emit(AdEvent event) {
    if (_eventController?.hasListener ?? false) {
      _eventController?.add(event);
    }
  }
}

/// Configuration for ad unit IDs
class AdUnitIds {
  const AdUnitIds({
    this.banner,
    this.interstitial,
    this.rewarded,
    this.native,
    this.appOpen,
  });

  /// Google AdMob Test IDs
  factory AdUnitIds.test() => const AdUnitIds(
        banner: 'ca-app-pub-3940256099942544/6300978111',
        interstitial: 'ca-app-pub-3940256099942544/1033173712',
        rewarded: 'ca-app-pub-3940256099942544/5224354917',
        native: 'ca-app-pub-3940256099942544/2247696110',
        appOpen: 'ca-app-pub-3940256099942544/9257390121',
      );

  final String? banner;
  final String? interstitial;
  final String? rewarded;
  final String? native;
  final String? appOpen;
}
