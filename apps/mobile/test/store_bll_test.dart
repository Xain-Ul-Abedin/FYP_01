import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncra_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:syncra_mobile/features/store/domain/entities/store_item.dart';
import 'package:syncra_mobile/features/store/presentation/providers/store_provider.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    return container;
  }

  group('Store BLL & Domain Entity Tests', () {
    test('StoreItem initializes correctly and supports immutability via copyWith', () {
      const item = StoreItem(
        id: 'streak_shield',
        title: 'Streak Freeze Shield',
        subtitle: '48-hour grace protection',
        category: 'Boosters',
        sparksCost: 50,
        iconType: 'shield',
        description: 'Protects streak from resetting',
        perks: ['Auto-activation', 'Stackable'],
      );

      expect(item.id, 'streak_shield');
      expect(item.sparksCost, 50);
      expect(item.isPurchased, isFalse);
      expect(item.isEquipped, isFalse);

      final purchasedItem = item.copyWith(isPurchased: true);
      expect(purchasedItem.isPurchased, isTrue);
      expect(purchasedItem.title, 'Streak Freeze Shield');
    });

    test('StoreController handles category filtering and purchasing with sufficient balance', () {
      final container = createContainer();
      addTearDown(container.dispose);

      final controller = container.read(storeControllerProvider.notifier);
      controller.creditSparks(500);
      final initialState = container.read(storeControllerProvider);

      expect(initialState.sparksBalance, greaterThanOrEqualTo(500));
      expect(initialState.items.length, greaterThanOrEqualTo(5));

      // Test category filtering
      controller.setCategory('Boosters');
      final boostersState = container.read(storeControllerProvider);
      expect(boostersState.activeCategory, 'Boosters');
      expect(
        boostersState.filteredItems.every((i) => i.category == 'Boosters'),
        isTrue,
      );

      // Test purchasing item
      final initialBalance = boostersState.sparksBalance;
      final success = controller.purchaseItem('velocity_shield_pack');
      expect(success, isTrue);

      final postPurchaseState = container.read(storeControllerProvider);
      expect(postPurchaseState.sparksBalance, initialBalance - 60);
      final purchasedItem =
          postPurchaseState.items.firstWhere((i) => i.id == 'velocity_shield_pack');
      expect(purchasedItem.isPurchased, isTrue);
      expect(postPurchaseState.successMessage, contains('Streak Freeze Shield'));
    });

    test('StoreController equips themes exclusively', () {
      final container = createContainer();
      addTearDown(container.dispose);

      final controller = container.read(storeControllerProvider.notifier);
      controller.purchaseItem('matcha_sage_dark');
      controller.purchaseItem('sakura_blossom_matcha');

      controller.equipTheme('matcha_sage_dark');
      var state = container.read(storeControllerProvider);
      var sageTheme = state.items.firstWhere((i) => i.id == 'matcha_sage_dark');
      var sakuraTheme =
          state.items.firstWhere((i) => i.id == 'sakura_blossom_matcha');
      expect(sageTheme.isEquipped, isTrue);
      expect(sakuraTheme.isEquipped, isFalse);

      controller.equipTheme('sakura_blossom_matcha');
      state = container.read(storeControllerProvider);
      sageTheme = state.items.firstWhere((i) => i.id == 'matcha_sage_dark');
      sakuraTheme =
          state.items.firstWhere((i) => i.id == 'sakura_blossom_matcha');
      expect(sageTheme.isEquipped, isFalse);
      expect(sakuraTheme.isEquipped, isTrue);
    });
  });
}
