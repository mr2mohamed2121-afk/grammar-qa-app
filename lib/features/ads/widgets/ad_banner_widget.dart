import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:grammar_qa_app/core/services/admob_service.dart';
import 'package:grammar_qa_app/features/ads/bloc/ad_cubit.dart';
import 'package:grammar_qa_app/features/ads/bloc/ad_state.dart';

class AdBannerWidget extends StatefulWidget {
  const AdBannerWidget({super.key, this.adSize = AdSize.banner, this.onAdLoaded, this.onAdFailed});
  final AdSize adSize;
  final VoidCallback? onAdLoaded;
  final VoidCallback? onAdFailed;

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class InterstitialAdWrapper extends StatefulWidget {
  const InterstitialAdWrapper({required this.child, super.key, this.onAdDismissed});
  final Widget child;
  final VoidCallback? onAdDismissed;

  @override
  State<InterstitialAdWrapper> createState() => _InterstitialAdWrapperState();
}

class PremiumAdBanner extends StatelessWidget {
  const PremiumAdBanner({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocBuilder<AdCubit, AdState>(
    builder: (context, state) {
      if (state.isPremium) {
        return child;
      }

      return Column(
        children: [
          Expanded(child: child),
          const AdBannerWidget(),
        ],
      );
    },
  );
}

class RewardedAdButton extends StatefulWidget {
  const RewardedAdButton({
    required this.label,
    required this.icon,
    required this.onRewardEarned,
    super.key,
    this.onAdFailed,
  });
  final String label;
  final IconData icon;
  final void Function(int points) onRewardEarned;
  final VoidCallback? onAdFailed;

  @override
  State<RewardedAdButton> createState() => _RewardedAdButtonState();
}

class ShimmerLoading extends StatelessWidget {
  const ShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)),
    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
  );
}

class TripleAdPointsButton extends StatefulWidget {
  const TripleAdPointsButton({required this.onTripleReward, super.key, this.onFailed});
  final void Function(int totalPoints) onTripleReward;
  final VoidCallback? onFailed;

  @override
  State<TripleAdPointsButton> createState() => _TripleAdPointsButtonState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  final AdMobService _adService = AdMobService();
  StreamSubscription<AdEvent>? _adEventSub;
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  Widget build(BuildContext context) {
    final isPremium = context.select<AdCubit, bool>((cubit) => cubit.state.isPremium);

    if (isPremium) {
      return const SizedBox.shrink();
    }

    if (!_isLoaded || _bannerAd == null) {
      return Container(
        height: widget.adSize.height.toDouble(),
        alignment: Alignment.center,
        child: const ShimmerLoading(),
      );
    }

    return Container(
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  @override
  void dispose() {
    unawaited(_adEventSub?.cancel());
    unawaited(_adService.disposeBanner());
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _adEventSub = _adService.events.listen((event) {
      if (!mounted) {
        return;
      }
      if (event.type == AdEventType.bannerLoaded) {
        setState(() {
          _bannerAd = _adService.bannerAd;
          _isLoaded = _bannerAd != null;
        });
        widget.onAdLoaded?.call();
      } else if (event.type == AdEventType.bannerFailed) {
        widget.onAdFailed?.call();
      }
    });
    unawaited(_loadAd());
  }

  Future<void> _loadAd() async {
    await _adService.loadBanner();
  }
}

class _InterstitialAdWrapperState extends State<InterstitialAdWrapper> {
  final AdMobService _adService = AdMobService();

  @override
  Widget build(BuildContext context) => widget.child;

  @override
  void dispose() {
    unawaited(_adService.disposeInterstitial());
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_adService.loadInterstitial());
  }

  Future<void> showAd() async {
    await _adService.showInterstitialWithFrequency();
    if (!_adService.isInterstitialLoaded) {
      await _adService.loadInterstitial();
    }
    widget.onAdDismissed?.call();
  }
}

class _RewardedAdButtonState extends State<RewardedAdButton> {
  final AdMobService _adService = AdMobService();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) => ElevatedButton.icon(
    onPressed: _isLoading ? null : _showAd,
    icon: _isLoading
        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
        : Icon(widget.icon),
    label: Text(widget.label),
    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6584), foregroundColor: Colors.white),
  );

  @override
  void dispose() {
    unawaited(_adService.disposeRewarded());
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadAd());
  }

  Future<void> _loadAd() async {
    setState(() => _isLoading = true);
    await _adService.loadRewarded();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showAd() async {
    if (_isLoading) {
      return;
    }

    setState(() => _isLoading = true);

    final shown = await _adService.showRewarded(
      onRewarded: (amount, type) {
        widget.onRewardEarned(amount);
      },
    );

    if (!shown) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      widget.onAdFailed?.call();
      return;
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}

class _TripleAdPointsButtonState extends State<TripleAdPointsButton> {
  final AdMobService _adService = AdMobService();
  int _adsWatched = 0;
  int _totalPoints = 0;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Icon(Icons.local_play, size: 48, color: Color(0xFFFF6584)),
          const SizedBox(height: 8),
          Text('3 Ads = 3x Points!', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Watch 3 ads to get triple points',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: _adsWatched / 3,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation(Color(0xFFFF6584)),
          ),
          const SizedBox(height: 8),
          Text('$_adsWatched / 3 ads'),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _adsWatched >= 3 ? null : _watchAd,
            icon: _isLoading
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.play_circle_outline),
            label: Text(_adsWatched >= 3 ? 'Done!' : 'Watch Ad'),
          ),
        ],
      ),
    ),
  );

  Future<void> _showContinueDialog() async {
    final watched = _adsWatched;
    final points = _totalPoints;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Ad Completed!'),
        content: Text(
          'Watched $watched/3 ads\n'
          'Current points: $points\n'
          'Continue for 3x points?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onTripleReward(_totalPoints);
            },
            child: const Text('Normal Points'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _watchAd();
            },
            child: Text('Continue ($watched/3)'),
          ),
        ],
      ),
    );
  }

  Future<void> _watchAd() async {
    if (_isLoading) {
      return;
    }
    if (_adsWatched >= 3) {
      return;
    }

    setState(() => _isLoading = true);

    await _adService.loadRewarded();

    final shown = await _adService.showRewarded(
      onRewarded: (amount, type) async {
        setState(() {
          _adsWatched++;
          _totalPoints += amount;
        });

        if (_adsWatched >= 3) {
          final triplePoints = _totalPoints * 3;
          widget.onTripleReward(triplePoints);
        } else {
          await _showContinueDialog();
        }
      },
    );

    if (!shown) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      widget.onFailed?.call();
      return;
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}
