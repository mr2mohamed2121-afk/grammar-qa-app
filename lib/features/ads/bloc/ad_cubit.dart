import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grammar_qa_app/core/services/admob_service.dart';
import 'package:grammar_qa_app/features/ads/bloc/ad_state.dart';

class AdCubit extends Cubit<AdState> {
  AdCubit(this._adMobService) : super(const AdState());
  final AdMobService _adMobService;
  StreamSubscription<dynamic>? _eventSubscription;

  @override
  Future<void> close() async {
    await _eventSubscription?.cancel();
    return super.close();
  }

  Future<void> initialize() async {
    emit(state.copyWith(status: AdStatus.loading));
    try {
      await _adMobService.initialize();
      _listenToEvents();
      emit(
        state.copyWith(
          status: AdStatus.ready,
          isPremium: _adMobService.isPremiumUser,
        ),
      );
    } on Object catch (e) {
      emit(state.copyWith(status: AdStatus.error, error: e.toString()));
    }
  }

  void loadBanner() => _adMobService.loadBanner();

  void setPremium({required bool value}) {
    _adMobService.setPremiumStatus(value: value);
  }

  void showInterstitial({
    void Function()? onDismissed,
    void Function()? onFailed,
  }) {
    unawaited(_adMobService.showInterstitial());
  }

  void showInterstitialWithFrequency({
    void Function()? onDismissed,
    void Function()? onFailed,
  }) {
    unawaited(_adMobService.showInterstitialWithFrequency());
  }

  Future<void> showRewarded({
    required void Function(int amount, String type) onRewarded,
    void Function()? onDismissed,
    void Function()? onFailed,
  }) async {
    await _adMobService.showRewarded(
      onRewarded: onRewarded,
    );
  }

  void _listenToEvents() {
    _eventSubscription = _adMobService.events.listen((event) {
      final type = event.type;

      if (type == AdEventType.bannerLoaded) {
        emit(state.copyWith(bannerLoaded: true));
      } else if (type == AdEventType.interstitialLoaded) {
        emit(state.copyWith(interstitialReady: true));
      } else if (type == AdEventType.interstitialShowed || type == AdEventType.interstitialDismissed) {
        emit(state.copyWith(interstitialReady: false));
      } else if (type == AdEventType.rewardEarned) {
        final amount = event.rewardAmount ?? 0;
        emit(
          state.copyWith(
            lastReward: amount,
            totalRewards: state.totalRewards + amount,
          ),
        );
      } else if (type == AdEventType.premiumActivated) {
        emit(state.copyWith(isPremium: true));
      } else if (type == AdEventType.premiumDeactivated) {
        emit(state.copyWith(isPremium: false));
      }
    });
  }
}
