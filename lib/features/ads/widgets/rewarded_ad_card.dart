import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grammar_qa_app/features/ads/bloc/ad_cubit.dart';
import 'package:grammar_qa_app/features/ads/bloc/ad_state.dart';

class RewardedAdCard extends StatefulWidget {

  const RewardedAdCard({
    super.key,
    this.onRewardEarned,
  });
  final VoidCallback? onRewardEarned;

  @override
  State<RewardedAdCard> createState() => _RewardedAdCardState();
}

class _RewardedAdCardState extends State<RewardedAdCard> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) => BlocListener<AdCubit, AdState>(
      listener: (context, state) {
        if (state.lastReward > 0) {
          _showRewardDialog(context, state.lastReward);
        }
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(
                Icons.emoji_events,
                size: 48,
                color: Color(0xFFFF6584),
              ),
              const SizedBox(height: 8),
              Text(
                'شاهد إعلان واحصل على نقاط',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'كل إعلان = 10-50 نقطة',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              BlocBuilder<AdCubit, AdState>(
                builder: (context, state) => ElevatedButton.icon(
                    onPressed: _isLoading ? null : _watchAd,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.play_circle_outline),
                    label: Text(_isLoading ? 'جاري التحميل...' : 'شاهد الآن'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6584),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
              ),
            ],
          ),
        ),
      ),
    );

  void _watchAd() {
    setState(() => _isLoading = true);

    context.read<AdCubit>().showRewarded(
          onRewarded: (amount, type) {
            setState(() => _isLoading = false);
            widget.onRewardEarned?.call();
          },
          onDismissed: () => setState(() => _isLoading = false),
          onFailed: () => setState(() => _isLoading = false),
        );
  }

  void _showRewardDialog(BuildContext context, int points) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🎉 مبروك!'),
        content: Text('حصلت على $points نقطة!'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('رائع!'),
          ),
        ],
      ),
    );
  }
}
