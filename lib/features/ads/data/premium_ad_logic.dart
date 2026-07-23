import 'package:flutter/material.dart';
import 'package:grammar_qa_app/core/services/admob_service.dart'; // ✅ NEW: AdMobService import
import 'package:grammar_qa_app/core/services/local_storage_service.dart';
import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class PremiumAdLogic {
  PremiumAdLogic(this._localStorage);
  final LocalStorageService _localStorage;

  // Check if user can add more cards
  bool canAddCard(UserEntity? user, int currentCardCount) {
    if (hasUnlimitedCards(user)) {
      return true;
    }
    return currentCardCount < 50; // Free limit: 50 cards
  }

  // Check if user can watch rewarded ads (for points)
  Future<bool> canWatchRewardedAd(UserEntity? user) async {
    if (user == null) {
      return false;
    }

    // Check daily limit
    if (_localStorage.shouldResetAdCount()) {
      await _localStorage.resetDailyAdCount();
    }

    final dailyCount = _localStorage.getDailyAdCount();
    return dailyCount < 10; // Daily limit: 10 ads
  }

  // Get max cards for user
  int getMaxCards(UserEntity? user) {
    if (hasUnlimitedCards(user)) {
      return -1; // Unlimited
    }
    return 50;
  }

  // Get remaining ad count
  Future<int> getRemainingAdCount() async {
    if (_localStorage.shouldResetAdCount()) {
      await _localStorage.resetDailyAdCount();
    }
    final dailyCount = _localStorage.getDailyAdCount();
    return 10 - dailyCount;
  }

  // Check if user has unlimited cards
  bool hasUnlimitedCards(UserEntity? user) {
    if (user == null) {
      return false;
    }
    if (user.isPremium) {
      return true;
    }
    return false;
  }

  // Increment ad count
  Future<void> incrementAdCount() async {
    final current = _localStorage.getDailyAdCount();
    await _localStorage.setDailyAdCount(current + 1);
  }

  // Check if user should see ads
  bool shouldShowAds(UserEntity? user) {
    // No user = show ads (not logged in)
    if (user == null) {
      return true;
    }

    // Premium users = no ads
    if (user.isPremium) {
      return false;
    }

    // Check if premium expired
    if (user.premiumExpiresAt != null) {
      if (DateTime.now().isAfter(user.premiumExpiresAt!)) {
        // Premium expired, show ads
        return true;
      }
    }

    // Check local premium status
    final localPremium = _localStorage.isPremiumValid();
    if (localPremium) {
      return false;
    }

    // Default: show ads for non-premium
    return true;
  }

  // Show premium dialog if needed
  Future<void> showPremiumDialog(BuildContext context, String feature) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✨ Upgrade to Premium'),
        content: Text(
          'Upgrade to Premium to unlock $feature and enjoy unlimited access!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to premium screen
            },
            child: const Text('Upgrade Now'),
          ),
        ],
      ),
    );
  }

  // ✅ NEW: Sync with AdMobService
  void syncWithAdMobService(AdMobService adMobService, UserEntity? user) {
    final showAds = shouldShowAds(user);
    // إذا shouldShowAds = false → المستخدم Premium → نخفي الإعلانات
    // إذا shouldShowAds = true → المستخدم Free → نظهر الإعلانات
    adMobService.setPremiumStatus(value: !showAds);
  }
}
