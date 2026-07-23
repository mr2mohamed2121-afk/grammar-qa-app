import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:grammar_qa_app/core/services/admob_service.dart';

class NativeAdWidget extends StatefulWidget {
  const NativeAdWidget({
    super.key,
    this.height = 200,
  });
  final double height;

  @override
  State<NativeAdWidget> createState() => _NativeAdWidgetState();
}

class _NativeAdWidgetState extends State<NativeAdWidget> {
  NativeAd? _nativeAd;
  bool _isLoaded = false;

  @override
  Widget build(BuildContext context) {
    final isPremium = context.select<dynamic, bool>((cubit) {
      final state = (cubit as dynamic).state;
      return (state as dynamic)?.isPremium as bool? ?? false;
    });

    if (isPremium) {
      return const SizedBox.shrink();
    }

    if (!_isLoaded || _nativeAd == null) {
      return Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(8),
      child: AdWidget(ad: _nativeAd!),
    );
  }

  @override
  void dispose() {
    unawaited(_nativeAd?.dispose());
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    final adUnitId = AdMobService().nativeAdUnitId;
    if (adUnitId == null) {
      return; // no ad unit configured
    }

    _nativeAd = NativeAd(
      adUnitId: adUnitId,
      factoryId: 'listTileMedium',
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          if (mounted) {
            setState(() => _isLoaded = true);
          }
        },
        onAdFailedToLoad: (ad, error) {
          if (mounted) {
            debugPrint('Native ad failed: ${error.message}');
          }
          unawaited(ad.dispose());
        },
      ),
      request: const AdRequest(),
    );
    unawaited(_nativeAd?.load());
  }
}
