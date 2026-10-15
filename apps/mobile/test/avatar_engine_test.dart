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
      expect(config.isPfpMode, isTrue);
      expect(config.isCustomPhoto, isFalse);
    });

    test('StudentAvatarConfig defaultFemale generates expected defaults', () {
      final config = StudentAvatarConfig.defaultFemale();
      expect(config.gender, equals('female'));
      expect(config.hairStyleId, equals('female_long_wave'));
      expect(config.outfitId, equals('outfit_scoop_yellow'));
      expect(config.selectedPfp, equals('pfp_glass_bubble_03'));
    });

    test('StudentAvatarConfig presets botanical and logicSystems return configured entities', () {
      final botanical = StudentAvatarConfig.botanical();
      expect(botanical.selectedPfp, equals('pfp_emerald_sage'));

      final logic = StudentAvatarConfig.logicSystems();
      expect(logic.selectedPfp, equals('pfp_amethyst_dream'));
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
    test('AvatarController initializes and updates vector attributes', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      final controller = container.read(avatarProvider.notifier);
      expect(container.read(avatarProvider).unlockedItemIds.isNotEmpty, isTrue);

      controller.updateVectorAttribute(
        skinToneId: 'skin_fair',
        hairStyleId: 'male_slick_flick',
        outfitId: 'outfit_varsity_matcha',
      );

      final state = container.read(avatarProvider);
      expect(state.currentConfig.skinToneId, equals('skin_fair'));
      expect(state.currentConfig.hairStyleId, equals('male_slick_flick'));
      expect(state.currentConfig.outfitId, equals('outfit_varsity_matcha'));
    });

    test('AvatarController switches to PFP selection correctly', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      final controller = container.read(avatarProvider.notifier);
      await controller.selectPfp('pfp_glass_bubble_02');

      final state = container.read(avatarProvider);
      expect(state.currentConfig.selectedPfp, equals('pfp_glass_bubble_02'));
      expect(state.currentConfig.avatarMode, equals(AvatarMode.pfp));
    });
  });

  group('Avatar UI Widget Tests', () {
    testWidgets('StudentAvatarWidget renders Vector mode without errors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: StudentAvatarWidget(
                config: StudentAvatarConfig.defaultMale().copyWith(
                  avatarMode: AvatarMode.vector,
                ),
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

    testWidgets('AvatarCustomizerSheet renders single-view 3D Glass Bubble PFP catalog and headers', (tester) async {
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

      expect(find.text('Choose Avatar'), findsOneWidget);
      expect(find.text('Starter Essentials (Free)'), findsOneWidget);
      expect(find.text('Unlockable Store PFPs'), findsOneWidget);
      expect(find.text('Save & Equip'), findsOneWidget);
    });
  });
}
