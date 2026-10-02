import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncra_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:syncra_mobile/features/avatar/domain/entities/student_avatar_config.dart';
import 'package:syncra_mobile/features/avatar/presentation/providers/avatar_provider.dart';
import 'package:syncra_mobile/features/avatar/presentation/widgets/avatar_customizer_sheet.dart';
import 'package:syncra_mobile/features/avatar/presentation/widgets/student_avatar_widget.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('StudentAvatarConfig Domain Tests', () {
    test('StudentAvatarConfig defaultScholar generates expected defaults', () {
      final config = StudentAvatarConfig.defaultScholar();
      expect(config.skinToneId, equals('skin_warm'));
      expect(config.hairStyleId, equals('hair_curly'));
      expect(config.hairColorHex, equals('#2B231D'));
      expect(config.eyesId, equals('eyes_cheerful'));
      expect(config.outfitId, equals('outfit_varsity_emerald'));
      expect(config.headwearId, isNull);
      expect(config.auraId, equals('aura_botanical'));
    });

    test('StudentAvatarConfig JSON serialization roundtrip works correctly', () {
      final initial = StudentAvatarConfig.defaultScholar().copyWith(
        skinToneId: 'skin_espresso',
        hairColorHex: '#7C3AED',
        headwearId: 'headwear_beanie',
        auraId: 'aura_botanical',
      );

      final encoded = initial.encode();
      final decoded = StudentAvatarConfig.decode(encoded);

      expect(decoded.skinToneId, equals('skin_espresso'));
      expect(decoded.hairColorHex, equals('#7C3AED'));
      expect(decoded.headwearId, equals('headwear_beanie'));
      expect(decoded.auraId, equals('aura_botanical'));
    });
  });

  group('AvatarController StateNotifier Tests', () {
    test('AvatarController initializes with unlocked defaults and mutates config', () {
      final controller = AvatarController(null);

      expect(controller.state.unlockedItemIds.isNotEmpty, isTrue);

      controller.selectSkin('skin_fair');
      expect(controller.state.currentConfig.skinToneId, equals('skin_fair'));

      controller.selectHair('hair_taper');
      expect(controller.state.currentConfig.hairStyleId, equals('hair_taper'));

      controller.selectHairColor('#2563EB');
      expect(controller.state.currentConfig.hairColorHex, equals('#2563EB'));

      controller.selectOutfit('outfit_hoodie_slate');
      expect(controller.state.currentConfig.outfitId, equals('outfit_hoodie_slate'));

      controller.selectAura('aura_neon');
      expect(controller.state.currentConfig.auraId, equals('aura_neon'));
    });

    test('unlockWithSparks handles sufficient balance and insufficient balance', () {
      final controller = AvatarController(null);

      final success = controller.unlockWithSparks('outfit_academic_blazer', 150, 200);
      expect(success, isTrue);
      expect(controller.state.unlockedItemIds.contains('outfit_academic_blazer'), isTrue);

      final fail = controller.unlockWithSparks('headwear_beret', 300, 100);
      expect(fail, isFalse);
      expect(controller.state.message, isNotNull);
    });
  });

  group('Avatar UI Widget Tests', () {
    testWidgets('StudentAvatarWidget renders CustomPaint without errors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: StudentAvatarWidget(
                config: StudentAvatarConfig.defaultScholar(),
                size: 80,
                showAura: true,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(StudentAvatarWidget), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('AvatarCustomizerSheet renders category chips and interactive preview', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: AvatarCustomizerSheet(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Avatar Studio'), findsOneWidget);
      expect(find.text('Hair & Dye'), findsOneWidget);
      expect(find.text('Save & Equip Avatar'), findsOneWidget);
    });
  });
}
