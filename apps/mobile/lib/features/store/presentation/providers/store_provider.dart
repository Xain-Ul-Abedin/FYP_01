import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../home/presentation/providers/home_state.dart';
import '../../domain/entities/store_item.dart';
import 'store_state.dart';

final storeControllerProvider =
    StateNotifierProvider<StoreController, StoreState>((ref) {
  final homeState = ref.watch(homeControllerProvider);
  final initialSparks =
      homeState is HomeLoaded ? homeState.summary.sparksBalance : 340;
  return StoreController(initialSparks);
});

class StoreController extends StateNotifier<StoreState> {
  StoreController(int initialSparks)
      : super(
          StoreState(
            sparksBalance: initialSparks > 0 ? initialSparks : 340,
            items: _defaultCatalog,
          ),
        );

  static const List<StoreItem> _defaultCatalog = [
    StoreItem(
      id: 'streak_shield',
      title: 'Streak Freeze Shield',
      subtitle: '48-hour grace protection',
      category: 'Boosters',
      sparksCost: 50,
      iconType: 'shield',
      description:
          'Protects your continuous daily streak from resetting if you miss a study or habit session.',
      perks: [
        'Automatic activation upon day lapse',
        'Stack up to 3 active shields',
        'Valid across all active habits',
      ],
    ),
    StoreItem(
      id: 'double_xp_elixir',
      title: 'Double XP Elixir',
      subtitle: '2x XP for 24 hours',
      category: 'Boosters',
      sparksCost: 80,
      iconType: 'bolt',
      description:
          'Doubles all XP earned from completed Pomodoro and Deep Work focus sessions for 24 hours.',
      perks: [
        'Applies to 25m and 50m sessions',
        'Accelerates student level progression',
        'Immediate activation',
      ],
    ),
    StoreItem(
      id: 'theme_sage_noir',
      title: 'Matcha Sage Noir',
      subtitle: 'Premium olive-sage dark palette',
      category: 'Themes',
      sparksCost: 120,
      iconType: 'palette',
      description:
          'Unlocks a custom calibrated botanical olive-sage dark mode palette designed for nighttime study comfort.',
      perks: [
        'OLED-optimized contrast',
        'Calibrated soothing accent tones',
        'Permanent account unlock',
      ],
    ),
    StoreItem(
      id: 'theme_sakura_matcha',
      title: 'Sakura Blossom Matcha',
      subtitle: 'Pastel blush accents',
      category: 'Themes',
      sparksCost: 150,
      iconType: 'brush',
      description:
          'Unlocks the Sakura spring edition with subtle pastel petal badges and custom card outlines.',
      perks: [
        'Pastel badge system',
        'Custom light and dark variations',
        'Permanent account unlock',
      ],
    ),
    StoreItem(
      id: 'badge_dean_list',
      title: "Dean's Velocity Badge",
      subtitle: '14-day sprint distinction',
      category: 'Badges',
      sparksCost: 100,
      iconType: 'military_tech',
      description:
          'A prestigious digital crest displayed on your student profile and study squads leaderboard.',
      perks: [
        'Verified student honor badge',
        'Squad leaderboard highlight',
        'Permanent profile trophy',
      ],
    ),
    StoreItem(
      id: 'badge_code_architect',
      title: 'Code Architect Crest',
      subtitle: 'Software sprint honor',
      category: 'Badges',
      sparksCost: 90,
      iconType: 'code',
      description:
          'Showcases your dedication to daily programming sprints and algorithmic practice.',
      perks: [
        'Coding habit badge',
        'Profile showcase slot',
        'Permanent unlock',
      ],
    ),
    StoreItem(
      id: 'cafe_voucher',
      title: 'Campus Brew Pass',
      subtitle: 'University cafe perk',
      category: 'Perks',
      sparksCost: 250,
      iconType: 'local_cafe',
      description:
          'Redeemable digital coupon for a free beverage at participating university campus cafes.',
      perks: [
        'Redeemable via student QR scan',
        'Sponsored university partner perk',
        'Single-use reward voucher',
      ],
    ),
  ];

  void setCategory(String category) {
    state = state.copyWith(activeCategory: category);
  }

  bool purchaseItem(String itemId) {
    final itemIndex = state.items.indexWhere((i) => i.id == itemId);
    if (itemIndex == -1) return false;

    final item = state.items[itemIndex];
    if (state.sparksBalance < item.sparksCost) {
      state = state.copyWith(
        errorMessage: 'Insufficient Sparks balance for this item.',
      );
      return false;
    }

    final newBalance = state.sparksBalance - item.sparksCost;
    final updatedItems = List<StoreItem>.from(state.items);
    updatedItems[itemIndex] = item.copyWith(isPurchased: true);

    state = state.copyWith(
      sparksBalance: newBalance,
      items: updatedItems,
      successMessage: 'Successfully unlocked ${item.title}!',
      errorMessage: null,
    );

    return true;
  }

  void creditSparks(int amount) {
    if (amount <= 0) return;
    state = state.copyWith(
      sparksBalance: state.sparksBalance + amount,
      successMessage: '+$amount Sparks credited to your vault!',
    );
  }

  void unlockVip() {
    state = state.copyWith(
      isVipUnlocked: true,
      successMessage: 'Syncra Pro VIP status activated permanently!',
    );
  }

  void equipTheme(String itemId) {
    final updatedItems = state.items.map((i) {
      if (i.category == 'Themes') {
        return i.copyWith(isEquipped: i.id == itemId);
      }
      return i;
    }).toList();

    state = state.copyWith(items: updatedItems);
  }

  void clearMessage() {
    state = state.copyWith(successMessage: null, errorMessage: null);
  }
}
