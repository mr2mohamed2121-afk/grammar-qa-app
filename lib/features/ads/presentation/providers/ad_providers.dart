import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grammar_qa_app/core/services/admob_service.dart';

// ═══════════════════════════════════════════════════════════════
// 🏪 Ad Manager Providers - Riverpod 3.x API (No StateProvider)
// ═══════════════════════════════════════════════════════════════

/// Aggregated metrics derived from the ad event stream.
final adAnalyticsProvider = NotifierProvider<AdAnalyticsNotifier, AdAnalytics>(AdAnalyticsNotifier.new);

// ─────────────────── Simple Providers (replaced StateProvider) ───────────────────

/// Ad configuration (unit IDs, test mode, etc.)
final adConfigProvider = Provider<AdConfig>((ref) => const AdConfig());

/// The last ad error message, if any. Cleared on success.
final adErrorProvider = Provider<String?>((ref) => null);

/// Keeps a rolling buffer of the last 50 ad lifecycle events.
final adEventsProvider = NotifierProvider<AdEventNotifier, List<AdEvent>>(AdEventNotifier.new);

/// Throttles interstitial ads using a modulo counter.
final adFrequencyProvider = NotifierProvider.family<AdFrequencyNotifier, int, int>(AdFrequencyNotifier.new);

/// Whether an ad is currently being loaded from the network.
final adLoadingProvider = Provider<bool>((ref) => false);

/// Singleton provider for [AdMobService].
/// Disposes all ads automatically when the provider is destroyed.
final adMobServiceProvider = Provider<AdMobService>((ref) {
  final service = AdMobService();
  ref.onDispose(() => unawaited(service.disposeAllAds()));
  return service;
});

/// Total reward points earned across all rewarded-ad views.
final adRewardPointsProvider = Provider<int>((ref) => 0);

// ─────────────────── Notifier Providers ───────────────────

/// Total number of ads the user has watched (all formats).
final adsWatchedProvider = Provider<int>((ref) => 0);

/// Counter for how many times the user has navigated (used to
/// throttle interstitial frequency).
final interstitialCounterProvider = Provider<int>((ref) => 0);

// ─────────────────── Ad Event Log ───────────────────

/// Whether the user has purchased the premium (ad-free) plan.
final isPremiumProvider = Provider<bool>((ref) => false);

/// Tracks per-reward-type balances (e.g. coins, gems, hints).
final rewardManagerProvider = NotifierProvider<RewardManager, Map<String, int>>(RewardManager.new);

// ─────────────────── Ad Frequency Manager ───────────────────

/// Aggregated metrics derived from the ad event stream.
class AdAnalytics {
  const AdAnalytics({
    this.totalImpressions = 0,
    this.totalClicks = 0,
    this.totalRewards = 0,
    this.totalErrors = 0,
    this.ctr = 0.0,
    this.lastUpdated,
  });

  final int totalImpressions;
  final int totalClicks;
  final int totalRewards;
  final int totalErrors;
  final double ctr;
  final DateTime? lastUpdated;

  AdAnalytics copyWith({
    int? totalImpressions,
    int? totalClicks,
    int? totalRewards,
    int? totalErrors,
    double? ctr,
    DateTime? lastUpdated,
  }) => AdAnalytics(
    totalImpressions: totalImpressions ?? this.totalImpressions,
    totalClicks: totalClicks ?? this.totalClicks,
    totalRewards: totalRewards ?? this.totalRewards,
    totalErrors: totalErrors ?? this.totalErrors,
    ctr: ctr ?? this.ctr,
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );
}

class AdAnalyticsNotifier extends Notifier<AdAnalytics> {
  StreamSubscription<AdEvent>? _subscription;

  int _impressions = 0;
  int _clicks = 0;
  int _rewards = 0;
  int _errors = 0;

  @override
  AdAnalytics build() {
    final service = ref.read(adMobServiceProvider);
    _subscription = service.events.listen((event) {
      switch (event.type) {
        case AdEventType.bannerLoaded:
        case AdEventType.bannerShowed:
        case AdEventType.interstitialLoaded:
        case AdEventType.interstitialShowed:
        case AdEventType.rewardedLoaded:
        case AdEventType.rewardedShowed:
        case AdEventType.nativeLoaded:
        case AdEventType.nativeShowed:
        case AdEventType.appOpenLoaded:
        case AdEventType.appOpenShowed:
          _impressions++;

        case AdEventType.bannerFailed:
        case AdEventType.interstitialFailed:
        case AdEventType.rewardedFailed:
        case AdEventType.nativeFailed:
        case AdEventType.appOpenFailed:
          _errors++;

        case AdEventType.rewardEarned:
          _rewards += event.rewardAmount ?? 0;

        case AdEventType.bannerDisposed:
        case AdEventType.initialized:
        case AdEventType.interstitialDismissed:
        case AdEventType.interstitialFrequencySkipped:
        case AdEventType.appOpenDismissed:
        case AdEventType.premiumActivated:
        case AdEventType.premiumDeactivated:
        case AdEventType.adBlockedByPremium:
          break;
      }

      final ctr = _impressions > 0 ? _clicks / _impressions : 0.0;
      state = AdAnalytics(
        totalImpressions: _impressions,
        totalClicks: _clicks,
        totalRewards: _rewards,
        totalErrors: _errors,
        ctr: ctr,
        lastUpdated: DateTime.now(),
      );
    });

    ref.onDispose(() => unawaited(_subscription?.cancel() ?? Future.value()));

    return const AdAnalytics();
  }

  /// Manually record a click (e.g. from a banner tap callback).
  void trackClick() {
    _clicks++;
    final ctr = _impressions > 0 ? _clicks / _impressions : 0.0;
    state = state.copyWith(totalClicks: _clicks, ctr: ctr, lastUpdated: DateTime.now());
  }
}

// ─────────────────── Reward Manager ───────────────────

/// Immutable configuration object for ad unit IDs and behaviour flags.
class AdConfig {
  const AdConfig({
    this.bannerAdUnitId = '',
    this.interstitialAdUnitId = '',
    this.rewardedAdUnitId = '',
    this.nativeAdUnitId = '',
    this.appOpenAdUnitId = '',
    this.interstitialFrequency = 3,
    this.testMode = true,
    this.premiumEnabled = true,
  });

  final String bannerAdUnitId;
  final String interstitialAdUnitId;
  final String rewardedAdUnitId;
  final String nativeAdUnitId;
  final String appOpenAdUnitId;

  /// Show an interstitial every N screen transitions.
  final int interstitialFrequency;

  /// Use Google test ad units instead of production IDs.
  final bool testMode;

  /// Whether the premium toggle is available in the UI.
  final bool premiumEnabled;

  AdConfig copyWith({
    String? bannerAdUnitId,
    String? interstitialAdUnitId,
    String? rewardedAdUnitId,
    String? nativeAdUnitId,
    String? appOpenAdUnitId,
    int? interstitialFrequency,
    bool? testMode,
    bool? premiumEnabled,
  }) => AdConfig(
    bannerAdUnitId: bannerAdUnitId ?? this.bannerAdUnitId,
    interstitialAdUnitId: interstitialAdUnitId ?? this.interstitialAdUnitId,
    rewardedAdUnitId: rewardedAdUnitId ?? this.rewardedAdUnitId,
    nativeAdUnitId: nativeAdUnitId ?? this.nativeAdUnitId,
    appOpenAdUnitId: appOpenAdUnitId ?? this.appOpenAdUnitId,
    interstitialFrequency: interstitialFrequency ?? this.interstitialFrequency,
    testMode: testMode ?? this.testMode,
    premiumEnabled: premiumEnabled ?? this.premiumEnabled,
  );
}

class AdEventNotifier extends Notifier<List<AdEvent>> {
  StreamSubscription<AdEvent>? _subscription;

  @override
  List<AdEvent> build() {
    final service = ref.read(adMobServiceProvider);
    _subscription = service.events.listen((event) {
      final newState = [...state, event];
      if (newState.length > 50) {
        state = newState.sublist(newState.length - 50);
      } else {
        state = newState;
      }
    });

    ref.onDispose(() => unawaited(_subscription?.cancel() ?? Future.value()));

    return [];
  }

  void clear() => state = [];
}

// ═══════════════════════════════════════════════════════════════
// 📊 Data Classes
// ═══════════════════════════════════════════════════════════════

class AdFrequencyNotifier extends Notifier<int> {
  AdFrequencyNotifier(this.frequency);
  final int frequency;

  int _counter = 0;

  @override
  int build() {
    _counter = 0;
    return 0;
  }

  void reset() {
    _counter = 0;
    state = 0;
  }

  /// Increments the counter and returns `true` when an ad should be shown.
  bool shouldShowAd() {
    _counter++;
    state = _counter;
    return _counter % frequency == 0;
  }
}

class RewardManager extends Notifier<Map<String, int>> {
  int get totalRewards => state.values.fold(0, (a, b) => a + b);

  void addReward(String type, int amount) {
    state = {...state, type: (state[type] ?? 0) + amount};
  }

  @override
  Map<String, int> build() => {};

  void clearRewards() => state = {};

  int getReward(String type) => state[type] ?? 0;

  void setReward(String type, int amount) {
    state = {...state, type: amount};
  }
}
