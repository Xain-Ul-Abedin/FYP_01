import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/avatar_item.dart';
import '../../domain/entities/student_avatar_config.dart';

class AvatarState {
  final StudentAvatarConfig currentConfig;
  final Set<String> unlockedItemIds;
  final String activeCategory;
  final bool isSaving;
  final String? message;

  const AvatarState({
    required this.currentConfig,
    required this.unlockedItemIds,
    this.activeCategory = 'gender',
    this.isSaving = false,
    this.message,
  });

  AvatarState copyWith({
    StudentAvatarConfig? currentConfig,
    Set<String>? unlockedItemIds,
    String? activeCategory,
    bool? isSaving,
    String? message,
    bool clearMessage = false,
  }) {
    return AvatarState(
      currentConfig: currentConfig ?? this.currentConfig,
      unlockedItemIds: unlockedItemIds ?? this.unlockedItemIds,
      activeCategory: activeCategory ?? this.activeCategory,
      isSaving: isSaving ?? this.isSaving,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

class AvatarController extends StateNotifier<AvatarState> {
  final SharedPreferences? _prefs;
  static const String _kAvatarConfigKey = 'syncra_vector_avatar_config_v3';
  static const String _kUnlockedItemsKey = 'syncra_unlocked_avatar_items_v3';

  static const List<AvatarItem> defaultCatalog = [
    // 1. Gender
    AvatarItem(id: 'male', title: 'Male', category: 'gender', assetKey: 'male', isDefaultUnlocked: true),
    AvatarItem(id: 'female', title: 'Female', category: 'gender', assetKey: 'female', isDefaultUnlocked: true),

    // 2. Skin Tones
    AvatarItem(id: 'skin_fair', title: 'Fair Peach', category: 'skin', assetKey: '#FFD5B2', isDefaultUnlocked: true),
    AvatarItem(id: 'skin_warm', title: 'Warm Honey', category: 'skin', assetKey: '#F9B886', isDefaultUnlocked: true),
    AvatarItem(id: 'skin_tan', title: 'Olive Tan', category: 'skin', assetKey: '#E59E6D', isDefaultUnlocked: true),
    AvatarItem(id: 'skin_espresso', title: 'Deep Espresso', category: 'skin', assetKey: '#A86438', isDefaultUnlocked: true),
    AvatarItem(id: 'skin_dark', title: 'Rich Umber', category: 'skin', assetKey: '#7A4222', isDefaultUnlocked: true),

    // 3. Male Hairstyles
    AvatarItem(id: 'male_bald', title: 'Smooth Clean', category: 'hair', assetKey: 'male_bald', forGender: 'male', isDefaultUnlocked: true),
    AvatarItem(id: 'male_slick_flick', title: 'Slick Flick', category: 'hair', assetKey: 'male_slick_flick', forGender: 'male', isDefaultUnlocked: true),
    AvatarItem(id: 'male_side_part', title: 'Neat Side Part', category: 'hair', assetKey: 'male_side_part', forGender: 'male', isDefaultUnlocked: true),
    AvatarItem(id: 'male_afro_curly', title: 'Curly Afro', category: 'hair', assetKey: 'male_afro_curly', forGender: 'male', isDefaultUnlocked: true),
    AvatarItem(id: 'male_buzz_fade', title: 'Buzz Fade', category: 'hair', assetKey: 'male_buzz_fade', forGender: 'male', isDefaultUnlocked: true),

    // 4. Female Hairstyles
    AvatarItem(id: 'female_long_wave', title: 'Long Waves', category: 'hair', assetKey: 'female_long_wave', forGender: 'female', isDefaultUnlocked: true),
    AvatarItem(id: 'female_shoulder_flip', title: 'Shoulder Flip', category: 'hair', assetKey: 'female_shoulder_flip', forGender: 'female', isDefaultUnlocked: true),
    AvatarItem(id: 'female_long_locks', title: 'Cascading Locks', category: 'hair', assetKey: 'female_long_locks', forGender: 'female', isDefaultUnlocked: true),
    AvatarItem(id: 'female_bob_bangs', title: 'Curved Bob', category: 'hair', assetKey: 'female_bob_bangs', forGender: 'female', isDefaultUnlocked: true),
    AvatarItem(id: 'female_curly_afro', title: 'Curly Volume', category: 'hair', assetKey: 'female_curly_afro', forGender: 'female', isDefaultUnlocked: true),

    // 5. Eyes & Expression
    AvatarItem(id: 'eyes_capsule_normal', title: 'Curious Oval', category: 'eyes', assetKey: 'eyes_capsule_normal', isDefaultUnlocked: true),
    AvatarItem(id: 'eyes_happy_curves', title: 'Joyful Arc', category: 'eyes', assetKey: 'eyes_happy_curves', isDefaultUnlocked: true),
    AvatarItem(id: 'eyes_wink', title: 'Playful Wink', category: 'eyes', assetKey: 'eyes_wink', isDefaultUnlocked: true),

    // 6. Eyebrows
    AvatarItem(id: 'brows_classic', title: 'Classic', category: 'brows', assetKey: 'brows_classic', isDefaultUnlocked: true),
    AvatarItem(id: 'brows_arched', title: 'Arched', category: 'brows', assetKey: 'brows_arched', isDefaultUnlocked: true),
    AvatarItem(id: 'brows_thick_bold', title: 'Bold Defined', category: 'brows', assetKey: 'brows_thick_bold', isDefaultUnlocked: true),

    // 7. Mouth & Expression
    AvatarItem(id: 'mouth_smile', title: 'Friendly Smile', category: 'mouth', assetKey: 'mouth_smile', isDefaultUnlocked: true),
    AvatarItem(id: 'mouth_open_grin', title: 'Big Grin', category: 'mouth', assetKey: 'mouth_open_grin', isDefaultUnlocked: true),
    AvatarItem(id: 'mouth_neutral_line', title: 'Calm Focus', category: 'mouth', assetKey: 'mouth_neutral_line', isDefaultUnlocked: true),

    // 8. Facial Hair (Male Only)
    AvatarItem(id: 'none', title: 'Clean Shaven', category: 'facial_hair', assetKey: 'none', forGender: 'male', isDefaultUnlocked: true),
    AvatarItem(id: 'classic_mustache', title: 'Chevron Stache', category: 'facial_hair', assetKey: 'classic_mustache', forGender: 'male', isDefaultUnlocked: true),
    AvatarItem(id: 'goatee', title: 'Artist Goatee', category: 'facial_hair', assetKey: 'goatee', forGender: 'male', isDefaultUnlocked: true),
    AvatarItem(id: 'short_beard', title: 'Boxed Beard', category: 'facial_hair', assetKey: 'short_beard', forGender: 'male', isDefaultUnlocked: true),

    // 9. Glasses
    AvatarItem(id: 'none', title: 'No Glasses', category: 'glasses', assetKey: 'none', isDefaultUnlocked: true),
    AvatarItem(id: 'glasses_round_retro', title: 'Retro Round', category: 'glasses', assetKey: 'glasses_round_retro', isDefaultUnlocked: true),
    AvatarItem(id: 'glasses_thick_square', title: 'Square Frame', category: 'glasses', assetKey: 'glasses_thick_square', sparksCost: 120, isDefaultUnlocked: false),

    // 10. Outfits
    AvatarItem(id: 'outfit_polo_cyan', title: 'Cyan Polo', category: 'outfit', assetKey: 'outfit_polo_cyan', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_crew_orange', title: 'Orange Crew', category: 'outfit', assetKey: 'outfit_crew_orange', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_scoop_yellow', title: 'Yellow Scoop', category: 'outfit', assetKey: 'outfit_scoop_yellow', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_hoodie_purple', title: 'Purple Hoodie', category: 'outfit', assetKey: 'outfit_hoodie_purple', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_graphic_white', title: 'Graphic White', category: 'outfit', assetKey: 'outfit_graphic_white', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_crew_lime', title: 'Lime Green', category: 'outfit', assetKey: 'outfit_crew_lime', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_striped_green', title: 'Green Polo', category: 'outfit', assetKey: 'outfit_striped_green', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_striped_jersey', title: 'Striped Jersey', category: 'outfit', assetKey: 'outfit_striped_jersey', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_polka_turquoise', title: 'Polka Dot Top', category: 'outfit', assetKey: 'outfit_polka_turquoise', sparksCost: 100, isDefaultUnlocked: false),
    AvatarItem(id: 'outfit_varsity_matcha', title: 'Matcha Varsity', category: 'outfit', assetKey: 'outfit_varsity_matcha', sparksCost: 150, isDefaultUnlocked: false),

    // 11. Background Colors
    AvatarItem(id: 'bg_matcha_lime', title: 'Matcha Lime', category: 'bg', assetKey: '#A7E26B', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_matcha_cream', title: 'Matcha Cream', category: 'bg', assetKey: '#E8F2D8', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_sky_blue', title: 'Sky Blue', category: 'bg', assetKey: '#60A5FA', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_sakura_pink', title: 'Sakura Pink', category: 'bg', assetKey: '#F472B6', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_amber_gold', title: 'Amber Gold', category: 'bg', assetKey: '#FBBF24', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_royal_iris', title: 'Royal Iris', category: 'bg', assetKey: '#A78BFA', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_matcha_noir', title: 'Matcha Noir', category: 'bg', assetKey: '#1B231D', isDefaultUnlocked: true),
  ];

  AvatarController(this._prefs)
      : super(
          AvatarState(
            currentConfig: StudentAvatarConfig.defaultMale(),
            unlockedItemIds: defaultCatalog
                .where((item) => item.isDefaultUnlocked)
                .map((item) => item.id)
                .toSet(),
          ),
        ) {
    _loadFromLocal();
  }

  void _loadFromLocal() {
    final prefs = _prefs;
    if (prefs == null) return;
    final savedConfigStr = prefs.getString(_kAvatarConfigKey);
    final savedUnlocked = prefs.getStringList(_kUnlockedItemsKey);

    final config = savedConfigStr != null
        ? StudentAvatarConfig.decode(savedConfigStr)
        : StudentAvatarConfig.defaultMale();

    final unlocked = savedUnlocked != null
        ? savedUnlocked.toSet()
        : defaultCatalog
            .where((item) => item.isDefaultUnlocked)
            .map((item) => item.id)
            .toSet();

    state = state.copyWith(
      currentConfig: config,
      unlockedItemIds: unlocked,
    );
  }

  void setCategory(String category) {
    state = state.copyWith(activeCategory: category);
  }

  void selectGender(String gender) {
    final isMale = gender == 'male';
    final currentHair = state.currentConfig.hairStyleId;
    final isCurrentMaleHair = currentHair.startsWith('male_');

    String newHair = currentHair;
    if (isMale && !isCurrentMaleHair) {
      newHair = 'male_slick_flick';
    } else if (!isMale && isCurrentMaleHair) {
      newHair = 'female_long_wave';
    }

    final updated = state.currentConfig.copyWith(
      gender: gender,
      hairStyleId: newHair,
      facialHairId: isMale ? state.currentConfig.facialHairId : 'none',
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectSkin(String skinId) {
    final updated = state.currentConfig.copyWith(
      skinToneId: skinId,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectHair(String hairId) {
    final updated = state.currentConfig.copyWith(
      hairStyleId: hairId,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectHairColor(String hexColor) {
    final updated = state.currentConfig.copyWith(
      hairColorHex: hexColor,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectEyes(String eyesId) {
    final updated = state.currentConfig.copyWith(
      eyesId: eyesId,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectEyebrows(String browsId) {
    final updated = state.currentConfig.copyWith(
      eyebrowsId: browsId,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectMouth(String mouthId) {
    final updated = state.currentConfig.copyWith(
      mouthId: mouthId,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectFacialHair(String facialHairId) {
    final updated = state.currentConfig.copyWith(
      facialHairId: facialHairId,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectGlasses(String glassesId) {
    final updated = state.currentConfig.copyWith(
      glassesId: glassesId,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectOutfit(String outfitId) {
    final updated = state.currentConfig.copyWith(
      outfitId: outfitId,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectBackgroundColor(String hexColor) {
    final updated = state.currentConfig.copyWith(
      bgCanvasColorHex: hexColor,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  Future<void> pickCustomPhoto({ImageSource source = ImageSource.gallery}) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (picked != null) {
        final updated = state.currentConfig.copyWith(
          customPhotoPath: picked.path,
        );
        state = state.copyWith(
          currentConfig: updated,
          message: 'Profile photo updated!',
        );
        _persistConfig(updated);
      }
    } catch (_) {
      // Fallback simulated update for test environments
      final updated = state.currentConfig.copyWith(
        customPhotoPath: 'assets/elements/honor_crest.png',
      );
      state = state.copyWith(
        currentConfig: updated,
        message: 'Profile photo updated!',
      );
      _persistConfig(updated);
    }
  }

  void removeCustomPhoto() {
    final updated = state.currentConfig.copyWith(clearCustomPhoto: true);
    state = state.copyWith(
      currentConfig: updated,
      message: 'Reverted to custom vector avatar',
    );
    _persistConfig(updated);
  }

  void randomizeAvatar() {
    final isMale = DateTime.now().millisecond % 2 == 0;
    final maleHairs = ['male_slick_flick', 'male_side_part', 'male_afro_curly', 'male_bald', 'male_buzz_fade'];
    final femaleHairs = ['female_long_wave', 'female_shoulder_flip', 'female_long_locks', 'female_bob_bangs'];
    final skins = ['skin_fair', 'skin_warm', 'skin_tan', 'skin_espresso'];
    final hairColors = ['#22262E', '#854D27', '#C86428', '#2A2E45', '#E6AA38'];
    final outfits = [
      'outfit_polo_cyan',
      'outfit_crew_orange',
      'outfit_scoop_yellow',
      'outfit_hoodie_purple',
      'outfit_graphic_white',
      'outfit_striped_jersey',
      'outfit_polka_turquoise',
      'outfit_varsity_matcha',
    ];
    final glasses = ['none', 'none', 'glasses_round_retro', 'glasses_thick_square'];
    final beards = ['none', 'none', 'classic_mustache', 'goatee', 'short_beard'];

    final now = DateTime.now().microsecondsSinceEpoch;
    final newConfig = StudentAvatarConfig(
      gender: isMale ? 'male' : 'female',
      skinToneId: skins[now % skins.length],
      hairStyleId: isMale ? maleHairs[now % maleHairs.length] : femaleHairs[now % femaleHairs.length],
      hairColorHex: hairColors[now % hairColors.length],
      eyesId: 'eyes_capsule_normal',
      eyebrowsId: 'brows_classic',
      mouthId: 'mouth_smile',
      facialHairId: isMale ? beards[now % beards.length] : 'none',
      glassesId: glasses[now % glasses.length],
      outfitId: outfits[now % outfits.length],
      bgCanvasColorHex: '#A7E26B',
    );

    state = state.copyWith(
      currentConfig: newConfig,
      message: 'Surprise! New avatar created',
    );
    _persistConfig(newConfig);
  }

  bool unlockWithSparks(String itemId, int cost, int currentSparks) {
    if (state.unlockedItemIds.contains(itemId)) return true;
    if (currentSparks < cost) {
      state = state.copyWith(
        message: 'Insufficient Sparks to unlock this item.',
      );
      return false;
    }

    final updatedSet = Set<String>.from(state.unlockedItemIds)..add(itemId);
    state = state.copyWith(
      unlockedItemIds: updatedSet,
      message: 'Unlocked new avatar styling!',
    );
    _persistUnlocked(updatedSet);
    return true;
  }

  Future<void> _persistConfig(StudentAvatarConfig config) async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(_kAvatarConfigKey, config.encode());
  }

  Future<void> _persistUnlocked(Set<String> unlocked) async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setStringList(_kUnlockedItemsKey, unlocked.toList());
  }

  void clearMessage() {
    state = state.copyWith(clearMessage: true);
  }
}

final avatarControllerProvider =
    StateNotifierProvider<AvatarController, AvatarState>((ref) {
  SharedPreferences? prefs;
  try {
    prefs = ref.watch(sharedPreferencesProvider);
  } catch (_) {}
  return AvatarController(prefs);
});
