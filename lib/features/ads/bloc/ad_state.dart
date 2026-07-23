import 'package:equatable/equatable.dart';

enum AdStatus { initial, loading, ready, error }

class AdState extends Equatable {

  const AdState({
    this.status = AdStatus.initial,
    this.isPremium = false,
    this.bannerLoaded = false,
    this.interstitialReady = false,
    this.lastReward = 0,
    this.totalRewards = 0,
    this.error,
  });
  final AdStatus status;
  final bool isPremium;
  final bool bannerLoaded;
  final bool interstitialReady;
  final int lastReward;
  final int totalRewards;
  final String? error;

  AdState copyWith({
    AdStatus? status,
    bool? isPremium,
    bool? bannerLoaded,
    bool? interstitialReady,
    int? lastReward,
    int? totalRewards,
    String? error,
  }) => AdState(
      status: status ?? this.status,
      isPremium: isPremium ?? this.isPremium,
      bannerLoaded: bannerLoaded ?? this.bannerLoaded,
      interstitialReady: interstitialReady ?? this.interstitialReady,
      lastReward: lastReward ?? this.lastReward,
      totalRewards: totalRewards ?? this.totalRewards,
      error: error,
    );

  @override
  List<Object?> get props => [
        status,
        isPremium,
        bannerLoaded,
        interstitialReady,
        lastReward,
        totalRewards,
        error,
      ];
}
