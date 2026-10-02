import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    this.activeCategory = 'hair',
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
  static const String _kAvatarConfigKey = 'syncra_student_avatar_config_v2';
  static const String _kUnlockedItemsKey = 'syncra_unlocked_avatar_items_v2';

  static const List<AvatarItem> defaultCatalog = [
    // Skin Tones
    AvatarItem(id: 'skin_fair', title: 'Fair Porcelain', category: 'skin', assetKey: '#FFFFDFC4', isDefaultUnlocked: true),
    AvatarItem(id: 'skin_warm', title: 'Warm Honey', category: 'skin', assetKey: '#FFF0C5A0', isDefaultUnlocked: true),
    AvatarItem(id: 'skin_tan', title: 'Olive Tan', category: 'skin', assetKey: '#FFE0B088', isDefaultUnlocked: true),
    AvatarItem(id: 'skin_espresso', title: 'Deep Espresso', category: 'skin', assetKey: '#FF6B4423', isDefaultUnlocked: true),

    // Hairstyles
    AvatarItem(id: 'hair_curly', title: 'Campus Curls', category: 'hair', assetKey: 'curly', isDefaultUnlocked: true),
    AvatarItem(id: 'hair_taper', title: 'Clean Fade', category: 'hair', assetKey: 'taper', isDefaultUnlocked: true),
    AvatarItem(id: 'hair_topknot', title: 'Scholar Knot', category: 'hair', assetKey: 'topknot', isDefaultUnlocked: true),
    AvatarItem(id: 'hair_afro', title: 'Voluminous Afro', category: 'hair', assetKey: 'afro', isDefaultUnlocked: true),

    // Outfits
    AvatarItem(id: 'outfit_varsity_emerald', title: 'PTUT Varsity Jacket', category: 'outfit', assetKey: 'varsity', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_hoodie_slate', title: 'Midnight Tech Hoodie', category: 'outfit', assetKey: 'hoodie', isDefaultUnlocked: true),
    AvatarItem(id: 'outfit_lab_coat', title: 'Research Fellow Coat', category: 'outfit', assetKey: 'labcoat', sparksCost: 60, isDefaultUnlocked: false),

    // Headwear
    AvatarItem(id: 'headwear_none', title: 'None', category: 'headwear', assetKey: 'none', isDefaultUnlocked: true),
    AvatarItem(id: 'headwear_beanie', title: 'Coral Winter Beanie', category: 'headwear', assetKey: 'beanie', sparksCost: 40, isDefaultUnlocked: false),
    AvatarItem(id: 'headwear_crown_gold', title: "Dean's Velocity Crown", category: 'headwear', assetKey: 'crown', sparksCost: 120, isPaywallExclusive: true, isDefaultUnlocked: false),

    // Eyewear
    AvatarItem(id: 'eyewear_none', title: 'None', category: 'eyewear', assetKey: 'none', isDefaultUnlocked: true),
    AvatarItem(id: 'eyewear_retro_glasses', title: 'Retro Round Specs', category: 'eyewear', assetKey: 'specs', sparksCost: 35, isDefaultUnlocked: false),

    // Auras
    AvatarItem(id: 'aura_botanical', title: 'Botanical Matcha Aura', category: 'aura', assetKey: 'botanical', isDefaultUnlocked: true),
    AvatarItem(id: 'aura_celestial', title: 'Celestial Purple Pulse', category: 'aura', assetKey: 'celestial', sparksCost: 80, isDefaultUnlocked: false),
    AvatarItem(id: 'aura_neon', title: 'Cyber Cyan Horizon', category: 'aura', assetKey: 'neon', sparksCost: 100, isPaywallExclusive: true, isDefaultUnlocked: false),
  ];

  AvatarController([this._prefs])
      : super(
          AvatarState(
            currentConfig: StudentAvatarConfig.defaultScholar(),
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
        : StudentAvatarConfig.defaultScholar();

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

  void selectSkin(String skinId) {
    final updated = state.currentConfig.copyWith(skinToneId: skinId);
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectHair(String hairId) {
    final updated = state.currentConfig.copyWith(hairStyleId: hairId);
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectHairColor(String hexColor) {
    final updated = state.currentConfig.copyWith(hairColorHex: hexColor);
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectEyes(String eyesId) {
    final updated = state.currentConfig.copyWith(eyesId: eyesId);
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectOutfit(String outfitId) {
    final updated = state.currentConfig.copyWith(outfitId: outfitId);
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectHeadwear(String? headwearId) {
    final updated = state.currentConfig.copyWith(
      headwearId: headwearId,
      clearHeadwear: headwearId == null || headwearId == 'headwear_none',
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectEyewear(String? eyewearId) {
    final updated = state.currentConfig.copyWith(
      eyewearId: eyewearId,
      clearEyewear: eyewearId == null || eyewearId == 'eyewear_none',
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  void selectAura(String? auraId) {
    final updated = state.currentConfig.copyWith(
      auraId: auraId,
      clearAura: auraId == null || auraId == 'aura_none',
    );
    state = state.copyWith(currentConfig: updated);
    _persistConfig(updated);
  }

  bool unlockWithSparks(String itemId, int itemCost, int currentSparksBalance) {
    if (state.unlockedItemIds.contains(itemId)) return true;
    if (currentSparksBalance < itemCost) {
      state = state.copyWith(message: 'Insufficient Sparks balance to unlock this item.');
      return false;
    }

    final updatedSet = Set<String>.from(state.unlockedItemIds)..add(itemId);
    state = state.copyWith(
      unlockedItemIds: updatedSet,
      message: 'Unlocked new avatar item!',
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
