import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncra_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:syncra_mobile/features/store/domain/entities/store_item.dart';
import 'package:syncra_mobile/features/store/presentation/screens/store_screen.dart';
import 'package:syncra_mobile/features/store/presentation/widgets/purchase_sheet.dart';
import 'package:syncra_mobile/features/store/presentation/widgets/store_item_card.dart';

void main() {
  late SharedPreferences testPrefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    testPrefs = await SharedPreferences.getInstance();
  });

  Widget createTestWidget(Widget child) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(testPrefs),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  group('Store Presentation Widget Tests', () {
    testWidgets('StoreItemCard renders title, sparks price, and clickable view button', (tester) async {
      const testItem = StoreItem(
        id: 'streak_shield',
        title: 'Streak Freeze Shield',
        subtitle: '48-hour grace protection',
        category: 'Boosters',
        sparksCost: 50,
        usdPrice: 0.99,
        iconType: 'shield',
        description: 'Protects streak from resetting on missed days',
        perks: ['Auto activation', 'Stackable up to 3'],
      );

      await tester.pumpWidget(
        createTestWidget(
          Scaffold(
            body: StoreItemCard(
              item: testItem,
              onPurchase: () {},
            ),
          ),
        ),
      );

      expect(find.text('Streak Freeze Shield'), findsOneWidget);
      expect(find.text('48-hour grace protection'), findsOneWidget);
      expect(find.text('50 Sparks'), findsOneWidget);
      expect(find.text('View & Buy'), findsOneWidget);
    });

    testWidgets('PurchaseConfirmationSheet displays balance deduction and confirm button', (tester) async {
      const testItem = StoreItem(
        id: 'streak_shield',
        title: 'Streak Freeze Shield',
        subtitle: '48-hour grace protection',
        category: 'Boosters',
        sparksCost: 50,
        usdPrice: 0.99,
        iconType: 'shield',
        description: 'Protects streak from resetting on missed days',
      );

      bool confirmed = false;

      await tester.pumpWidget(
        createTestWidget(
          Scaffold(
            body: PurchaseConfirmationSheet(
              item: testItem,
              currentBalance: 340,
              onConfirm: () => confirmed = true,
            ),
          ),
        ),
      );

      expect(find.text('Current Balance'), findsOneWidget);
      expect(find.text('340 Sparks'), findsOneWidget);
      expect(find.text('-50 Sparks'), findsOneWidget);
      expect(find.text('290 Sparks'), findsOneWidget);
      expect(find.text('Confirm Unlock'), findsOneWidget);

      await tester.tap(find.text('Confirm Unlock'));
      expect(confirmed, isTrue);
    });

    testWidgets('StoreScreen renders hero sparks card, category filter chips, and catalog items', (tester) async {
      await tester.pumpWidget(
        createTestWidget(const StoreScreen()),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Sparks Store'), findsWidgets);
      expect(find.text('YOUR SPARKS VAULT'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Boosters'), findsWidgets);
      expect(find.text('Themes'), findsWidgets);
      expect(find.text('Streak Freeze Shield'), findsOneWidget);
      expect(find.text('2x Deep Work Elixir'), findsOneWidget);
    });
  });
}
