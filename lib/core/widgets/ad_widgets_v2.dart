import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:grammar_qa_app/core/services/admob_service.dart';

// ═══════════════════════════════════════════════════════════════
// 📱 Ad Banner Widget - ويدجت الإعلان البانر
// ═══════════════════════════════════════════════════════════════

class AdBannerWidget extends StatefulWidget {

  const AdBannerWidget({
    super.key,
    this.adSize = AdSize.banner,
    this.onAdLoaded,
    this.onAdFailed,
    this.margin,
    this.borderRadius,
    this.placeholder,
    this.showPlaceholder = true,
  });
  final AdSize adSize;
  final VoidCallback? onAdLoaded;
  final VoidCallback? onAdFailed;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final bool showPlaceholder;

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  final AdMobService _adService = AdMobService();
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    if (!_adService.isPremiumUser) {
      _loadAd();
    }
  }

  void _loadAd() {
    _bannerAd = _adService.createBannerAd(
      size: widget.adSize,
      onLoaded: (ad) {
        if (mounted) {
          setState(() => _isLoaded = true);
          widget.onAdLoaded?.call();
        }
      },
      onFailed: (error) {
        if (mounted) {
          setState(() => _hasError = true);
          widget.onAdFailed?.call();
        }
      },
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Premium user → hide completely
    if (_adService.isPremiumUser) return const SizedBox.shrink();

    // Loading state → shimmer placeholder
    if (!_isLoaded || _bannerAd == null) {
      if (_hasError) return const SizedBox.shrink();
      if (!widget.showPlaceholder) return const SizedBox.shrink();
      return widget.placeholder ?? _buildDefaultPlaceholder();
    }

    return Container(
      margin: widget.margin ?? const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  Widget _buildDefaultPlaceholder() => Container(
      margin: widget.margin ?? const EdgeInsets.symmetric(vertical: 8),
      width: widget.adSize.width.toDouble(),
      height: widget.adSize.height.toDouble(),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'جاري تحميل الإعلان...',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
}

// ═══════════════════════════════════════════════════════════════
// 👑 Premium Ad Banner - إخفاء الإعلانات للمستخدمين المميزين
// ═══════════════════════════════════════════════════════════════

class PremiumAdBanner extends StatelessWidget {

  const PremiumAdBanner({
    required this.isPremium, required this.child, super.key,
    this.adSize = AdSize.banner,
    this.onAdLoaded,
    this.onAdFailed,
    this.showTopBanner = false,
    this.showBottomBanner = true,
  });
  final bool isPremium;
  final Widget child;
  final AdSize adSize;
  final VoidCallback? onAdLoaded;
  final VoidCallback? onAdFailed;
  final bool showTopBanner;
  final bool showBottomBanner;

  @override
  Widget build(BuildContext context) {
    if (isPremium) {
      return child;
    }

    final widgets = <Widget>[];

    if (showTopBanner) {
      widgets.add(AdBannerWidget(
        adSize: adSize,
        onAdLoaded: onAdLoaded,
        onAdFailed: onAdFailed,
      ),);
    }

    widgets.add(Expanded(child: child));

    if (showBottomBanner) {
      widgets.add(AdBannerWidget(
        adSize: adSize,
        onAdLoaded: onAdLoaded,
        onAdFailed: onAdFailed,
      ),);
    }

    return Column(children: widgets);
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎬 Interstitial Ad Wrapper - إعلان بيني
// ═══════════════════════════════════════════════════════════════

class InterstitialAdWrapper extends StatefulWidget {

  const InterstitialAdWrapper({
    required this.child, super.key,
    this.onAdDismissed,
    this.onAdFailed,
    this.autoLoad = true,
    this.useFrequency = true,
  });
  final Widget child;
  final VoidCallback? onAdDismissed;
  final VoidCallback? onAdFailed;
  final bool autoLoad;
  final bool useFrequency;

  @override
  State<InterstitialAdWrapper> createState() => _InterstitialAdWrapperState();
}

class _InterstitialAdWrapperState extends State<InterstitialAdWrapper> {
  final AdMobService _adService = AdMobService();

  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) {
      _adService.loadInterstitialAd();
    }
  }

  void showAd() {
    if (widget.useFrequency) {
      _adService.showInterstitialWithFrequency(
        onDismissed: () {
          _adService.loadInterstitialAd(); // Preload next
          widget.onAdDismissed?.call();
        },
        onFailed: () {
          widget.onAdFailed?.call();
        },
      );
    } else {
      _adService.showInterstitialAd(
        onDismissed: () {
          _adService.loadInterstitialAd();
          widget.onAdDismissed?.call();
        },
        onFailed: () {
          widget.onAdFailed?.call();
        },
      );
    }
  }

  @override
  void dispose() {
    _adService.disposeInterstitialAd();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// ═══════════════════════════════════════════════════════════════
// 🎁 Rewarded Ad Button - زر الإعلان المكافأ
// ═══════════════════════════════════════════════════════════════

class RewardedAdButton extends StatefulWidget {

  const RewardedAdButton({
    required this.label, required this.icon, required this.onRewardEarned, super.key,
    this.onAdFailed,
    this.backgroundColor,
    this.foregroundColor,
    this.autoLoad = true,
    this.showLoadingIndicator = true,
    this.padding,
  });
  final String label;
  final IconData icon;
  final Function(int points) onRewardEarned;
  final VoidCallback? onAdFailed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool autoLoad;
  final bool showLoadingIndicator;
  final EdgeInsetsGeometry? padding;

  @override
  State<RewardedAdButton> createState() => _RewardedAdButtonState();
}

class _RewardedAdButtonState extends State<RewardedAdButton> {
  final AdMobService _adService = AdMobService();
  bool _isLoading = false;
  bool _isAdReady = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) {
      _loadAd();
    }
  }

  void _loadAd() {
    setState(() => _isLoading = true);
    _adService.loadRewardedAd(
      onLoaded: () {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _isAdReady = true;
          });
        }
      },
      onFailed: () {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _isAdReady = false;
          });
        }
      },
    );
  }

  void _showAd() {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    _adService.showRewardedAd(
      onRewarded: (amount, type) {
        widget.onRewardEarned(amount);
        _loadAd(); // Preload next
      },
      onDismissed: () {
        if (mounted) setState(() => _isLoading = false);
      },
      onFailed: () {
        if (mounted) {
          setState(() => _isLoading = false);
          widget.onAdFailed?.call();
        }
      },
    );
  }

  @override
  void dispose() {
    _adService.disposeRewardedAd();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ElevatedButton.icon(
      onPressed: _isLoading ? null : _showAd,
      icon: _isLoading && widget.showLoadingIndicator
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: widget.foregroundColor ?? Colors.white,
              ),
            )
          : Icon(widget.icon),
      label: Text(widget.label),
      style: ElevatedButton.styleFrom(
        backgroundColor: widget.backgroundColor ?? const Color(0xFFFF6584),
        foregroundColor: widget.foregroundColor ?? Colors.white,
        disabledBackgroundColor:
            (widget.backgroundColor ?? const Color(0xFFFF6584))
                .withValues(alpha: 0.5),
        padding: widget.padding,
      ),
    );
}

// ═══════════════════════════════════════════════════════════════
// 🎯 Triple Ad Points Button - 3 إعلانات = 3x النقاط
// ═══════════════════════════════════════════════════════════════

class TripleAdPointsButton extends StatefulWidget {

  const TripleAdPointsButton({
    required this.onTripleReward, super.key,
    this.onFailed,
    this.accentColor,
    this.title,
    this.subtitle,
  });
  final Function(int totalPoints) onTripleReward;
  final VoidCallback? onFailed;
  final Color? accentColor;
  final String? title;
  final String? subtitle;

  @override
  State<TripleAdPointsButton> createState() => _TripleAdPointsButtonState();
}

class _TripleAdPointsButtonState extends State<TripleAdPointsButton> {
  final AdMobService _adService = AdMobService();
  int _adsWatched = 0;
  int _totalPoints = 0;
  bool _isLoading = false;

  Color get _accent => widget.accentColor ?? const Color(0xFFFF6584);

  void _watchAd() {
    if (_isLoading) return;
    if (_adsWatched >= 3) return;

    setState(() => _isLoading = true);

    _adService.loadRewardedAd(
      onLoaded: () {
        _adService.showRewardedAd(
          onRewarded: (amount, type) {
            if (!mounted) return;
            setState(() {
              _adsWatched++;
              _totalPoints += (amount as num).toInt();
              _isLoading = false;
            });

            if (_adsWatched >= 3) {
              final triplePoints = _totalPoints * 3;
              widget.onTripleReward(triplePoints);
            } else {
              _showContinueDialog();
            }
          },
          onDismissed: () {
            if (mounted) setState(() => _isLoading = false);
          },
          onFailed: () {
            if (mounted) {
              setState(() => _isLoading = false);
              widget.onFailed?.call();
            }
          },
        );
      },
      onFailed: () {
        if (mounted) {
          setState(() => _isLoading = false);
          widget.onFailed?.call();
        }
      },
    );
  }

  void _showContinueDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.emoji_events, color: _accent),
            const SizedBox(width: 8),
            const Text('🎉 إعلان تم!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'شاهد $_adsWatched/3 إعلانات',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('النقاط الحالية: $_totalPoints'),
            const SizedBox(height: 16),
            const Text('هل تريد المتابعة للحصول على 3x النقاط؟'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onTripleReward(_totalPoints);
            },
            child: const Text('لا، احصل على النقاط العادية'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _watchAd();
            },
            style: ElevatedButton.styleFrom(backgroundColor: _accent),
            child: Text('نعم! ($_adsWatched/3)'),
          ),
        ],
      ),
    );
  }

  void _reset() {
    setState(() {
      _adsWatched = 0;
      _totalPoints = 0;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _adsWatched >= 3;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_play, size: 56, color: _accent),
            const SizedBox(height: 12),
            Text(
              widget.title ?? '3 إعلانات = 3x النقاط!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.subtitle ?? 'شاهد 3 إعلانات واحصل على ثلاثة أضعاف النقاط',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _adsWatched / 3,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation(_accent),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '$_adsWatched / 3 إعلانات',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: isCompleted ? _reset : _watchAd,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      isCompleted ? Icons.refresh : Icons.play_circle_outline,),
              label: Text(isCompleted ? 'إعادة المحاولة' : 'شاهد إعلان'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[400],
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎁 Rewarded Ad Card - بطاقة إعلان مكافأة
// ═══════════════════════════════════════════════════════════════

class RewardedAdCard extends StatelessWidget {

  const RewardedAdCard({
    required this.title, required this.subtitle, required this.icon, required this.rewardAmount, required this.onTap, super.key,
    this.rewardUnit = 'نقطة',
    this.accentColor,
    this.isPremium = false,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final int rewardAmount;
  final String rewardUnit;
  final VoidCallback onTap;
  final Color? accentColor;
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? const Color(0xFFFF6584);

    if (isPremium) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: const Color(0xFFFFD700).withValues(alpha: 0.1),
        child: ListTile(
          leading: Icon(Icons.workspace_premium, color: Colors.amber[700]),
          title: const Text('مكافأة مميزة'),
          subtitle: Text('+$rewardAmount $rewardUnit (بدون إعلان)'),
          trailing: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
            ),
            child: const Text('احصل'),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star, color: color, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '+$rewardAmount',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 📱 Native Ad Widget - ويدجت الإعلان الأصلي
// ═══════════════════════════════════════════════════════════════

class NativeAdWidget extends StatefulWidget {

  const NativeAdWidget({
    required this.style, super.key,
    this.onAdLoaded,
    this.onAdFailed,
    this.margin,
  });
  final NativeTemplateStyle style;
  final VoidCallback? onAdLoaded;
  final VoidCallback? onAdFailed;
  final EdgeInsetsGeometry? margin;

  @override
  State<NativeAdWidget> createState() => _NativeAdWidgetState();
}

class _NativeAdWidgetState extends State<NativeAdWidget> {
  final AdMobService _adService = AdMobService();
  NativeAd? _nativeAd;
  bool _isLoaded = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    if (!_adService.isPremiumUser) {
      _loadAd();
    }
  }

  void _loadAd() {
    _nativeAd = _adService.createNativeAd(
      style: widget.style,
      onLoaded: (ad) {
        if (mounted) {
          setState(() => _isLoaded = true);
          widget.onAdLoaded?.call();
        }
      },
      onFailed: (error) {
        if (mounted) {
          setState(() => _hasError = true);
          widget.onAdFailed?.call();
        }
      },
    );
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_adService.isPremiumUser) return const SizedBox.shrink();
    if (!_isLoaded || _nativeAd == null) {
      if (_hasError) return const SizedBox.shrink();
      return _buildPlaceholder();
    }

    return Container(
      margin: widget.margin ?? const EdgeInsets.symmetric(vertical: 8),
      child: AdWidget(ad: _nativeAd!),
    );
  }

  Widget _buildPlaceholder() => Container(
      margin: widget.margin ?? const EdgeInsets.symmetric(vertical: 8),
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
}
