import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../home/presentation/providers/home_state.dart';
import '../../domain/entities/store_item.dart';
import 'store_state.dart';

final storeControllerProvider =
    StateNotifierProvider<StoreController, StoreState>((ref) {
  final homeState = ref.watch(homeControllerProvider);
  final initialSparks =
      homeState is HomeLoaded ? homeState.summary.sparksBalance : 0;
  return StoreController(initialSparks);
});

class StoreController extends StateNotifier<StoreState> {
  StoreController(int initialSparks)
      : super(
          StoreState(
            sparksBalance: initialSparks,
            items: _freshProductCatalog,
          ),
        );

  static const List<StoreItem> _freshProductCatalog = [
    StoreItem(
      id: 'velocity_shield_pack',
      title: 'Streak Freeze Shield',
      subtitle: '48-Hour Streak Insurance',
      category: 'Boosters',
      sparksCost: 60,
      usdPrice: 0.99,
      iconType: 'shield',
      description:
          'Guarantees that an unforeseen absence or busy academic deadline will not wipe out your consecutive habit velocity and multiplier tier.',
      perks: [
        'Automatic activation on day lapse',
        'Stack up to 3 active shields in vault',
        'Protects all habits and squad commitments',
      ],
    ),
    StoreItem(
      id: 'deep_focus_elixir',
      title: '2x Deep Work Elixir',
      subtitle: 'Double XP & Spark Yield',
      category: 'Boosters',
      sparksCost: 80,
      usdPrice: 0.99,
      iconType: 'bolt',
      description:
          'Doubles all XP and Syncra Spark dividends earned from completed Pomodoro and Deep Work sessions for 24 continuous hours.',
      perks: [
        'Active on 25m & 50m focus sessions',
        'Accelerates student rank progression',
        'Instant vault activation',
      ],
    ),
    StoreItem(
      id: 'matcha_sage_dark',
      title: 'Matcha Sage Noir Theme',
      subtitle: 'OLED Botanical Dark Aesthetic',
      category: 'Themes',
      sparksCost: 120,
      usdPrice: 1.49,
      iconType: 'palette',
      description:
          'Immerses your entire workspace into a soothing botanical dark aesthetic with calibrated sage accents designed for low eye-strain studying.',
      perks: [
        'OLED-calibrated dark backgrounds',
        'Soft matcha accent highlights',
        'Permanent account unlock',
      ],
    ),
    StoreItem(
      id: 'sakura_blossom_matcha',
      title: 'Sakura Blossom Edition',
      subtitle: 'Pastel Spring Theme & Badges',
      category: 'Themes',
      sparksCost: 150,
      usdPrice: 1.49,
      iconType: 'brush',
      description:
          'Adorns your dashboard with delicate spring petal borders, pastel cards, and soft ambient highlights for an uplifting study ambiance.',
      perks: [
        'Pastel floral badge highlights',
        'Dual light and dark variant styling',
        'Permanent account unlock',
      ],
    ),
    StoreItem(
      id: 'dean_honor_crest',
      title: "Dean's Velocity Crest",
      subtitle: 'Verified Sprint Distinction',
      category: 'Badges',
      sparksCost: 100,
      usdPrice: 0.99,
      iconType: 'military_tech',
      description:
          'A prestigious digital insignia awarded to students maintaining a 14-day study velocity, visible across study squads and leaderboards.',
      perks: [
        'Verified scholar honor badge',
        'Study squad leaderboard showcase',
        'Permanent profile distinction',
      ],
    ),
    StoreItem(
      id: 'code_architect_badge',
      title: 'Code Architect Distinction',
      subtitle: 'Software Sprint Honor',
      category: 'Badges',
      sparksCost: 110,
      usdPrice: 0.99,
      iconType: 'code',
      description:
          'Recognizes sustained coding, algorithmic sprints, and technical project momentum with an exclusive terminal insignia.',
      perks: [
        'Engineering habit highlight',
        'Profile showcase emblem',
        'Permanent profile unlock',
      ],
    ),
    StoreItem(
      id: 'campus_brew_pass',
      title: 'Campus Brew Fuel Pass',
      subtitle: 'University Cafe Perk Voucher',
      category: 'Perks',
      sparksCost: 200,
      usdPrice: 1.99,
      iconType: 'local_cafe',
      description:
          'Redeemable digital coupon for an artisan coffee or tea at participating campus partner cafes and university kiosks.',
      perks: [
        'Instant digital QR code voucher',
        'Redeemable at campus cafeterias',
        'Single-use student reward',
      ],
    ),
    StoreItem(
      id: 'lofi_ambient_vault',
      title: 'Deep Focus Soundscapes',
      subtitle: 'Lofi Rain & Library Audio Pack',
      category: 'Perks',
      sparksCost: 160,
      usdPrice: 1.49,
      iconType: 'headset',
      description:
          'Unlocks a curated library of offline ambient soundscapes (Library Rain, Cafe Study, White Noise, Lofi Beats) in the Focus Timer.',
      perks: [
        '6 High-Fidelity ambient study tracks',
        'Works completely offline without Wi-Fi',
        'Integrated with Pomodoro Timer',
      ],
    ),
  ];

  void setCategory(String category) {
    state = state.copyWith(activeCategory: category);
  }

  void toggleWishlist(String itemId) {
    final currentSet = Set<String>.from(state.wishlistedItemIds);
    final wasWishlisted = currentSet.contains(itemId);
    if (wasWishlisted) {
      currentSet.remove(itemId);
    } else {
      currentSet.add(itemId);
    }

    final updatedItems = state.items.map((item) {
      if (item.id == itemId) {
        return item.copyWith(isSaved: !wasWishlisted);
      }
      return item;
    }).toList();

    state = state.copyWith(
      wishlistedItemIds: currentSet,
      items: updatedItems,
      successMessage: wasWishlisted
          ? 'Removed from Saved Wishlist'
          : 'Saved to Wishlist!',
    );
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
