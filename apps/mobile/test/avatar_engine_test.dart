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
    test('StudentAvatarConfig defaultMale generates expected defaults', () {
      final config = StudentAvatarConfig.defaultMale();
      expect(config.gender, equals('male'));
      expect(config.skinToneId, equals('skin_warm'));
      expect(config.hairStyleId, equals('male_slick_flick'));
      expect(config.hairColorHex, equals('#22262E'));
      expect(config.eyesId, equals('eyes_capsule_normal'));
      expect(config.eyebrowsId, equals('brows_classic'));
      expect(config.mouthId, equals('mouth_smile'));
      expect(config.facialHairId, equals('none'));
      expect(config.glassesId, equals('none'));
      expect(config.outfitId, equals('outfit_polo_cyan'));
      expect(config.bgCanvasColorHex, equals('#A7E26B'));
      expect(config.isCustomPhoto, isFalse);
    });

    test('StudentAvatarConfig defaultFemale generates expected defaults', () {
      final config = StudentAvatarConfig.defaultFemale();
      expect(config.gender, equals('female'));
      expect(config.hairStyleId, equals('female_long_wave'));
      expect(config.outfitId, equals('outfit_scoop_yellow'));
    });

    test('StudentAvatarConfig JSON serialization roundtrip works correctly', () {
      final initial = StudentAvatarConfig.defaultMale().copyWith(
        skinToneId: 'skin_espresso',
        hairColorHex: '#C86428',
        glassesId: 'glasses_round_retro',
        facialHairId: 'classic_mustache',
      );

      final encoded = initial.encode();
      final decoded = StudentAvatarConfig.decode(encoded);

      expect(decoded.skinToneId, equals('skin_espresso'));
      expect(decoded.hairColorHex, equals('#C86428'));
      expect(decoded.glassesId, equals('glasses_round_retro'));
      expect(decoded.facialHairId, equals('classic_mustache'));
    });
  });

  group('AvatarController StateNotifier Tests', () {
    test('AvatarController initializes with unlocked defaults and mutates config', () {
      final controller = AvatarController(null);

      expect(controller.state.unlockedItemIds.isNotEmpty, isTrue);

      controller.selectSkin('skin_fair');
      expect(controller.state.currentConfig.skinToneId, equals('skin_fair'));

      controller.selectHair('male_afro_curly');
      expect(controller.state.currentConfig.hairStyleId, equals('male_afro_curly'));

      controller.selectHairColor('#C86428');
      expect(controller.state.currentConfig.hairColorHex, equals('#C86428'));

      controller.selectGlasses('glasses_round_retro');
      expect(controller.state.currentConfig.glassesId, equals('glasses_round_retro'));

      controller.selectFacialHair('goatee');
      expect(controller.state.currentConfig.facialHairId, equals('goatee'));

      controller.selectOutfit('outfit_striped_jersey');
      expect(controller.state.currentConfig.outfitId, equals('outfit_striped_jersey'));
    });

    test('AvatarController switches gender and auto-switches hair style', () {
      final controller = AvatarController(null);
      controller.selectGender('female');

      expect(controller.state.currentConfig.gender, equals('female'));
      expect(controller.state.currentConfig.hairStyleId.startsWith('female_'), isTrue);
      expect(controller.state.currentConfig.facialHairId, equals('none'));
    });

    test('AvatarController randomizeAvatar mutates state properly', () {
      final controller = AvatarController(null);
      controller.randomizeAvatar();
      expect(controller.state.message, contains('Surprise'));
    });

    test('unlockWithSparks handles sufficient balance and insufficient balance', () {
      final controller = AvatarController(null);

      final success = controller.unlockWithSparks('outfit_varsity_matcha', 150, 200);
      expect(success, isTrue);
      expect(controller.state.unlockedItemIds.contains('outfit_varsity_matcha'), isTrue);

      final fail = controller.unlockWithSparks('glasses_thick_square', 300, 100);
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
                config: StudentAvatarConfig.defaultMale(),
                size: 80,
                showBorder: true,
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
      expect(find.text('Gender'), findsOneWidget);
      expect(find.text('Hair & Dye'), findsOneWidget);
      expect(find.text('Save & Equip Avatar'), findsOneWidget);
    });
  });
}
