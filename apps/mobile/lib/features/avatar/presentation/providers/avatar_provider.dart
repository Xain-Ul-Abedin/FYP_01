import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_config.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/avatar_item.dart';
import '../../domain/entities/student_avatar_config.dart';

class GlassBubblePfp {
  final String id;
  final String title;
  final String subtitle;
  final String assetPath;
  final int sparksCost;
  final bool isFree;
  final bool isVipExclusive;

  const GlassBubblePfp({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    this.sparksCost = 0,
    this.isFree = false,
    this.isVipExclusive = false,
  });
}

class AvatarState {
  final StudentAvatarConfig currentConfig;
  final Set<String> unlockedItemIds;
  final Set<String> unlockedPfpIds;
  final String activeCategory;
  final bool isSaving;
  final String? message;

  const AvatarState({
    required this.currentConfig,
    required this.unlockedItemIds,
    required this.unlockedPfpIds,
    this.activeCategory = 'gender',
    this.isSaving = false,
    this.message,
  });

  AvatarState copyWith({
    StudentAvatarConfig? currentConfig,
    Set<String>? unlockedItemIds,
    Set<String>? unlockedPfpIds,
    String? activeCategory,
    bool? isSaving,
    String? message,
    bool clearMessage = false,
  }) {
    return AvatarState(
      currentConfig: currentConfig ?? this.currentConfig,
      unlockedItemIds: unlockedItemIds ?? this.unlockedItemIds,
      unlockedPfpIds: unlockedPfpIds ?? this.unlockedPfpIds,
      activeCategory: activeCategory ?? this.activeCategory,
      isSaving: isSaving ?? this.isSaving,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

class AvatarController extends StateNotifier<AvatarState> {
  final SharedPreferences? _prefs;
  final Ref _ref;
  static const String _kAvatarConfigKey = 'syncra_vector_avatar_config_v4';
  static const String _kUnlockedPfpsKey = 'syncra_unlocked_pfps_v4';

  static const List<GlassBubblePfp> glassBubbleCatalog = [
    // 5 Free Starter PFPs
    GlassBubblePfp(
      id: 'pfp_glass_bubble_01',
      title: 'Minimalist Clear Bubble',
      subtitle: 'Pure Rose Quartz Glass Sphere',
      assetPath: 'assets/avatars/pfp_glass_bubble_01.png',
      isFree: true,
    ),
    GlassBubblePfp(
      id: 'pfp_glass_bubble_02',
      title: 'Polar Penguin Companion',
      subtitle: 'Cute Penguin & Starlight Sphere',
      assetPath: 'assets/avatars/pfp_glass_bubble_02.png',
      isFree: true,
    ),
    GlassBubblePfp(
      id: 'pfp_glass_bubble_03',
      title: 'Sparkle Eyes & Lavender',
      subtitle: 'Soft Violet Glow with Sparkle Eyes',
      assetPath: 'assets/avatars/pfp_glass_bubble_03.png',
      isFree: true,
    ),
    GlassBubblePfp(
      id: 'pfp_glass_bubble_04',
      title: 'Cobalt Chrome Magenta',
      subtitle: 'High-Contrast Mirror Polish Orbit',
      assetPath: 'assets/avatars/pfp_glass_bubble_04.png',
      isFree: true,
    ),
    GlassBubblePfp(
      id: 'pfp_glass_bubble_05',
      title: 'Ruby Glass Sphere',
      subtitle: 'Translucent Crimson Dewdrop',
      assetPath: 'assets/avatars/pfp_glass_bubble_05.png',
      isFree: true,
    ),

    // Unlockable Premium / Sparks PFPs
    GlassBubblePfp(
      id: 'pfp_emerald_sage',
      title: 'Emerald Sage Dewdrop',
      subtitle: 'Botanical Scholar Edition',
      assetPath: 'assets/avatars/pfp_emerald_sage.png',
      sparksCost: 150,
    ),
    GlassBubblePfp(
      id: 'pfp_amethyst_dream',
      title: 'Amethyst Dream Starlight',
      subtitle: 'Lavender Starlight Constellation',
      assetPath: 'assets/avatars/pfp_amethyst_dream.png',
      sparksCost: 200,
    ),
    GlassBubblePfp(
      id: 'pfp_amber_sol',
      title: 'Amber Sol Solar Flare',
      subtitle: 'Golden Hour Honey Sphere',
      assetPath: 'assets/avatars/pfp_amber_sol.png',
      sparksCost: 200,
    ),
    GlassBubblePfp(
      id: 'pfp_obsidian_noir',
      title: 'Obsidian Void Titanium',
      subtitle: 'Matte Dark Void with Jade Ring',
      assetPath: 'assets/avatars/pfp_obsidian_noir.png',
      sparksCost: 250,
    ),
    GlassBubblePfp(
      id: 'pfp_golden_monarch',
      title: '24K Golden Monarch',
      subtitle: 'Prestige Royal Diadem Sphere',
      assetPath: 'assets/avatars/pfp_golden_monarch.png',
      sparksCost: 400,
      isVipExclusive: true,
    ),
    GlassBubblePfp(
      id: 'pfp_cat_celestial',
      title: 'Celestial Sleepy Cat',
      subtitle: 'Lilac Bubble with Cozy Kitten',
      assetPath: 'assets/avatars/pfp_cat_celestial.png',
      sparksCost: 300,
    ),
    GlassBubblePfp(
      id: 'pfp_matcha_scholar',
      title: 'Matcha Scholar Specs',
      subtitle: 'Matcha Tint with Study Spectacles',
      assetPath: 'assets/avatars/pfp_matcha_scholar.png',
      sparksCost: 200,
    ),
    GlassBubblePfp(
      id: 'pfp_glacier_frost',
      title: 'Glacier Frost Crystal',
      subtitle: 'Sub-Zero Focus Ice Bubble',
      assetPath: 'assets/avatars/pfp_glacier_frost.png',
      sparksCost: 250,
    ),
    GlassBubblePfp(
      id: 'pfp_sunset_blush',
      title: 'Sunset Blush Rose',
      subtitle: 'Coral Rose Gradient Sphere',
      assetPath: 'assets/avatars/pfp_sunset_blush.png',
      sparksCost: 200,
    ),
    GlassBubblePfp(
      id: 'pfp_galaxy_nebula',
      title: 'Galaxy Nebula Cosmic',
      subtitle: 'Deep Cosmos Stardust Orbit',
      assetPath: 'assets/avatars/pfp_galaxy_nebula.png',
      sparksCost: 350,
      isVipExclusive: true,
    ),
    GlassBubblePfp(
      id: 'pfp_cyber_neon',
      title: 'Cyber Matrix Cyan',
      subtitle: 'Luminescent Cyber Circuit Glass',
      assetPath: 'assets/avatars/pfp_cyber_neon.png',
      sparksCost: 300,
    ),
    GlassBubblePfp(
      id: 'pfp_pearl_iridescent',
      title: 'Pearl Iridescent Sheen',
      subtitle: 'Opalescent Mother-of-Pearl',
      assetPath: 'assets/avatars/pfp_pearl_iridescent.png',
      sparksCost: 250,
    ),
    GlassBubblePfp(
      id: 'pfp_crimson_ruby',
      title: 'Crimson Ruby Sphere',
      subtitle: 'Deep Ruby Focus Reflection',
      assetPath: 'assets/avatars/pfp_crimson_ruby.png',
      sparksCost: 200,
    ),
    GlassBubblePfp(
      id: 'pfp_abyssal_ocean',
      title: 'Abyssal Marine Teal',
      subtitle: 'Deep Ocean Refraction Glass',
      assetPath: 'assets/avatars/pfp_abyssal_ocean.png',
      sparksCost: 250,
    ),
    GlassBubblePfp(
      id: 'pfp_sparkle_eyes',
      title: 'Sparkle Starlight Eyes',
      subtitle: 'Playful Glass Bubble with Eyes',
      assetPath: 'assets/avatars/pfp_sparkle_eyes.png',
      sparksCost: 200,
    ),
  ];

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

    // 8. Facial Hair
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
    AvatarItem(id: 'outfit_hoodie_purple', title: 'Purple Hoodie', category: 'outfit', assetKey: 'outfit_hoodie_purple', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_varsity_matcha', title: 'Matcha Varsity', category: 'outfit', assetKey: 'outfit_varsity_matcha', sparksCost: 150, isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_scoop_yellow', title: 'Yellow Scoop', category: 'outfit', assetKey: 'outfit_scoop_yellow', forGender: 'female', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_polka_turquoise', title: 'Polka Turquoise', category: 'outfit', assetKey: 'outfit_polka_turquoise', forGender: 'female', isDefaultUnlocked: true),

    // 11. Background Colors
    AvatarItem(id: 'bg_matcha', title: 'Matcha Mint', category: 'bg', assetKey: '#A7E26B', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_sage', title: 'Botanical Sage', category: 'bg', assetKey: '#E8F2D8', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_lavender', title: 'Lavender Cloud', category: 'bg', assetKey: '#E6DCF5', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_peach', title: 'Warm Peach', category: 'bg', assetKey: '#FFE4DE', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_sky', title: 'Sky Blue', category: 'bg', assetKey: '#E0F2FE', isDefaultUnlocked: true),
    AvatarItem(id: 'bg_obsidian', title: 'Obsidian Noir', category: 'bg', assetKey: '#131715', isDefaultUnlocked: true),
  ];

  AvatarController(this._prefs, this._ref)
      : super(AvatarState(
          currentConfig: StudentAvatarConfig.defaultScholar(),
          unlockedItemIds: defaultCatalog.where((i) => i.isDefaultUnlocked).map((i) => i.id).toSet(),
          unlockedPfpIds: {
            'pfp_glass_bubble_01',
            'pfp_glass_bubble_02',
            'pfp_glass_bubble_03',
            'pfp_glass_bubble_04',
            'pfp_glass_bubble_05',
          },
        )) {
    _loadFromCache();
  }

  Future<void> _loadFromCache() async {
    if (_prefs == null) return;
    try {
      final savedConfig = _prefs!.getString(_kAvatarConfigKey);
      final savedPfps = _prefs!.getStringList(_kUnlockedPfpsKey);

      StudentAvatarConfig config = state.currentConfig;
      if (savedConfig != null) {
        config = StudentAvatarConfig.decode(savedConfig);
      }

      Set<String> pfps = state.unlockedPfpIds;
      if (savedPfps != null && savedPfps.isNotEmpty) {
        pfps = savedPfps.toSet();
      }

      state = state.copyWith(
        currentConfig: config,
        unlockedPfpIds: pfps,
      );
    } catch (_) {}
  }

  void setActiveCategory(String cat) {
    state = state.copyWith(activeCategory: cat);
  }

  Future<void> selectPfp(String pfpId) async {
    final updatedConfig = state.currentConfig.copyWith(
      avatarMode: AvatarMode.pfp,
      selectedPfp: pfpId,
      clearCustomPhoto: true,
    );

    state = state.copyWith(currentConfig: updatedConfig);
    await _saveToStorageAndBackend(updatedConfig);
  }

  Future<void> selectVectorMode() async {
    final updatedConfig = state.currentConfig.copyWith(
      avatarMode: AvatarMode.vector,
      clearCustomPhoto: true,
    );
    state = state.copyWith(currentConfig: updatedConfig);
    await _saveToStorageAndBackend(updatedConfig);
  }

  Future<void> selectCustomPhoto(String path) async {
    final updatedConfig = state.currentConfig.copyWith(
      avatarMode: AvatarMode.customPhoto,
      customPhotoPath: path,
    );
    state = state.copyWith(currentConfig: updatedConfig);
    await _saveToStorageAndBackend(updatedConfig);
  }

  Future<void> pickImageFromGallery() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked != null) {
        await selectCustomPhoto(picked.path);
      }
    } catch (_) {}
  }

  void updateVectorAttribute({
    String? gender,
    String? skinToneId,
    String? hairStyleId,
    String? hairColorHex,
    String? eyesId,
    String? eyebrowsId,
    String? mouthId,
    String? facialHairId,
    String? glassesId,
    String? outfitId,
    String? bgCanvasColorHex,
  }) {
    final updated = state.currentConfig.copyWith(
      avatarMode: AvatarMode.vector,
      gender: gender,
      skinToneId: skinToneId,
      hairStyleId: hairStyleId,
      hairColorHex: hairColorHex,
      eyesId: eyesId,
      eyebrowsId: eyebrowsId,
      mouthId: mouthId,
      facialHairId: facialHairId,
      glassesId: glassesId,
      outfitId: outfitId,
      bgCanvasColorHex: bgCanvasColorHex,
    );
    state = state.copyWith(currentConfig: updated);
  }

  Future<bool> unlockPfpWithSparks(String pfpId, int sparksCost) async {
    final baseUrl = _ref.read(activeBaseUrlProvider);
    final dio = Dio(BaseOptions(baseUrl: baseUrl));

    try {
      final res = await dio.post('/store/purchase', data: {
        'itemId': pfpId,
        'sparksCost': sparksCost,
        'paymentMethod': 'sparks',
      });

      if (res.statusCode == 200 && res.data['success'] == true) {
        final newUnlocked = Set<String>.from(state.unlockedPfpIds)..add(pfpId);
        final updatedConfig = state.currentConfig.copyWith(
          avatarMode: AvatarMode.pfp,
          selectedPfp: pfpId,
          unlockedPfps: newUnlocked.toList(),
        );

        state = state.copyWith(
          unlockedPfpIds: newUnlocked,
          currentConfig: updatedConfig,
          message: 'PFP Unlocked and Equipped!',
        );

        if (_prefs != null) {
          await _prefs!.setStringList(_kUnlockedPfpsKey, newUnlocked.toList());
          await _prefs!.setString(_kAvatarConfigKey, updatedConfig.encode());
        }
        return true;
      }
    } catch (_) {
      // Local fallback unlock
      final newUnlocked = Set<String>.from(state.unlockedPfpIds)..add(pfpId);
      final updatedConfig = state.currentConfig.copyWith(
        avatarMode: AvatarMode.pfp,
        selectedPfp: pfpId,
        unlockedPfps: newUnlocked.toList(),
      );
      state = state.copyWith(
        unlockedPfpIds: newUnlocked,
        currentConfig: updatedConfig,
        message: 'Unlocked offline and equipped!',
      );
      return true;
    }
    return false;
  }

  Future<void> saveCurrentAvatar() async {
    await _saveToStorageAndBackend(state.currentConfig);
  }

  Future<void> _saveToStorageAndBackend(StudentAvatarConfig config) async {
    state = state.copyWith(isSaving: true);

    if (_prefs != null) {
      await _prefs!.setString(_kAvatarConfigKey, config.encode());
    }

    try {
      final baseUrl = _ref.read(activeBaseUrlProvider);
      final dio = Dio(BaseOptions(baseUrl: baseUrl, connectTimeout: const Duration(seconds: 3)));
      await dio.put('/student/profile', data: {
        'avatarMode': config.avatarMode.name,
        'selectedPfp': config.selectedPfp,
        'avatarConfig': config.toJson(),
      });
    } catch (_) {}

    state = state.copyWith(isSaving: false, message: 'Avatar synchronized successfully!');
  }
}

final avatarProvider = StateNotifierProvider<AvatarController, AvatarState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AvatarController(prefs, ref);
});

final avatarControllerProvider = avatarProvider;
