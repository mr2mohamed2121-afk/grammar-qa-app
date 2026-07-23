import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grammar_qa_app/features/ads/bloc/ad_cubit.dart';
import 'package:grammar_qa_app/features/ads/bloc/ad_state.dart';
import 'package:grammar_qa_app/features/ads/widgets/ad_banner_widget.dart';
import 'package:grammar_qa_app/features/ads/widgets/rewarded_ad_card.dart';

class AdManagerScreen extends StatelessWidget {
  const AdManagerScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('إدارة الإعلانات'), centerTitle: true),
    body: BlocBuilder<AdCubit, AdState>(
      builder: (context, state) {
        if (state.status == AdStatus.loading) {
          return const Center(
            child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37))),
          );
        }

        if (state.status == AdStatus.error) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('خطأ في تحميل الإعلانات', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(state.error ?? 'Unknown error'),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Premium Status Card
            _buildPremiumCard(context, state),

            const SizedBox(height: 16),

            // Banner Ad Preview
            if (!state.isPremium) ...[
              _buildSectionTitle(context, 'Banner Ad'),
              const SizedBox(height: 8),
              const Card(
                child: Padding(padding: EdgeInsets.all(8), child: AdBannerWidget()),
              ),
              const SizedBox(height: 16),
            ],

            // Interstitial Ad Controls
            _buildSectionTitle(context, 'Interstitial Ad'),
            const SizedBox(height: 8),
            _buildInterstitialCard(context, state),

            const SizedBox(height: 16),

            // Rewarded Ads
            _buildSectionTitle(context, 'Rewarded Ads'),
            const SizedBox(height: 8),
            const RewardedAdCard(),

            const SizedBox(height: 16),

            // Statistics
            _buildSectionTitle(context, 'Statistics'),
            const SizedBox(height: 8),
            _buildStatsCard(context, state),
          ],
        );
      },
    ),
  );

  Widget _buildInterstitialCard(BuildContext context, AdState state) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                state.interstitialReady ? Icons.check_circle : Icons.hourglass_bottom,
                color: state.interstitialReady ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 8),
              Text(state.interstitialReady ? 'Ready' : 'Loading...', style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: state.interstitialReady ? () => context.read<AdCubit>().showInterstitial() : null,
            child: const Text('Show Interstitial Ad'),
          ),
        ],
      ),
    ),
  );

  Widget _buildPremiumCard(BuildContext context, AdState state) => Card(
    color: state.isPremium ? const Color(0xFFD4AF37) : null,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(
            state.isPremium ? Icons.workspace_premium : Icons.lock,
            size: 48,
            color: state.isPremium ? Colors.white : Colors.grey,
          ),
          const SizedBox(height: 8),
          Text(
            state.isPremium ? '✨ Premium Active' : 'Free Plan',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: state.isPremium ? Colors.white : null),
          ),
          const SizedBox(height: 4),
          Text(
            state.isPremium ? 'No ads, unlimited access' : 'Watch ads to earn points',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: state.isPremium ? Colors.white70 : Colors.grey),
          ),
          if (!state.isPremium) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _showPremiumDialog(context),
              icon: const Icon(Icons.workspace_premium),
              label: const Text('Upgrade to Premium'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.white),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _buildSectionTitle(BuildContext context, String title) => Text(
    title,
    style: Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFFD4AF37)),
  );

  Widget _buildStatRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );

  Widget _buildStatsCard(BuildContext context, AdState state) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildStatRow('Total Rewards Earned', '${state.totalRewards}'),
          const Divider(),
          _buildStatRow('Last Reward', '${state.lastReward}'),
          const Divider(),
          _buildStatRow('Banner Status', state.bannerLoaded ? 'Loaded' : 'Loading'),
          const Divider(),
          _buildStatRow('Premium Status', state.isPremium ? 'Yes' : 'No'),
        ],
      ),
    ),
  );

  Future<void> _showPremiumDialog(BuildContext context) async {
    await showDialog<void>(
      // ✅ CHANGED: Added <void>
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✨ Upgrade to Premium'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text('🚫 No Ads'), Text('♾️ Unlimited Access'), Text('🎁 Bonus Rewards'), Text('📱 All Features')],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Later')),
          ElevatedButton(
            onPressed: () {
              context.read<AdCubit>().setPremium(value: true); // ✅ CHANGED: Named parameter
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
            child: const Text('Activate Premium'),
          ),
        ],
      ),
    );
  }
}
