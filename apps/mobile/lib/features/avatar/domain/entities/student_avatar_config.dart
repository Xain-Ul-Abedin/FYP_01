import 'dart:convert';

/// Domain Entity defining a student's fully customizable modular avatar configuration.
class StudentAvatarConfig {
  final String skinToneId;
  final String hairStyleId;
  final String hairColorHex;
  final String eyesId;
  final String outfitId;
  final String? headwearId;
  final String? eyewearId;
  final String? auraId;

  const StudentAvatarConfig({
    this.skinToneId = 'skin_warm',
    this.hairStyleId = 'hair_curly',
    this.hairColorHex = '#2B231D',
    this.eyesId = 'eyes_cheerful',
    this.outfitId = 'outfit_varsity_emerald',
    this.headwearId,
    this.eyewearId,
    this.auraId,
  });

  /// Default Scholar Avatar Configuration
  factory StudentAvatarConfig.defaultScholar() {
    return const StudentAvatarConfig(
      skinToneId: 'skin_warm',
      hairStyleId: 'hair_curly',
      hairColorHex: '#2B231D',
      eyesId: 'eyes_cheerful',
      outfitId: 'outfit_varsity_emerald',
      headwearId: null,
      eyewearId: null,
      auraId: 'aura_botanical',
    );
  }

  /// Preset Botanical
  factory StudentAvatarConfig.botanical() {
    return const StudentAvatarConfig(
      skinToneId: 'skin_fair',
      hairStyleId: 'hair_taper',
      hairColorHex: '#1B3820',
      eyesId: 'eyes_focus',
      outfitId: 'outfit_varsity_emerald',
      auraId: 'aura_botanical',
    );
  }

  /// Preset Code Architect
  factory StudentAvatarConfig.codeArchitect() {
    return const StudentAvatarConfig(
      skinToneId: 'skin_tan',
      hairStyleId: 'hair_afro',
      hairColorHex: '#181A20',
      eyesId: 'eyes_smart',
      outfitId: 'outfit_hoodie_slate',
      eyewearId: 'eyewear_retro_glasses',
      auraId: 'aura_neon',
    );
  }

  /// Preset Logic & Systems
  factory StudentAvatarConfig.logicSystems() {
    return const StudentAvatarConfig(
      skinToneId: 'skin_espresso',
      hairStyleId: 'hair_topknot',
      hairColorHex: '#312E81',
      eyesId: 'eyes_determined',
      outfitId: 'outfit_lab_coat',
      headwearId: 'headwear_crown_gold',
      auraId: 'aura_celestial',
    );
  }

  StudentAvatarConfig copyWith({
    String? skinToneId,
    String? hairStyleId,
    String? hairColorHex,
    String? eyesId,
    String? outfitId,
    String? headwearId,
    String? eyewearId,
    String? auraId,
    bool clearHeadwear = false,
    bool clearEyewear = false,
    bool clearAura = false,
  }) {
    return StudentAvatarConfig(
      skinToneId: skinToneId ?? this.skinToneId,
      hairStyleId: hairStyleId ?? this.hairStyleId,
      hairColorHex: hairColorHex ?? this.hairColorHex,
      eyesId: eyesId ?? this.eyesId,
      outfitId: outfitId ?? this.outfitId,
      headwearId: clearHeadwear ? null : (headwearId ?? this.headwearId),
      eyewearId: clearEyewear ? null : (eyewearId ?? this.eyewearId),
      auraId: clearAura ? null : (auraId ?? this.auraId),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'skinToneId': skinToneId,
      'hairStyleId': hairStyleId,
      'hairColorHex': hairColorHex,
      'eyesId': eyesId,
      'outfitId': outfitId,
      'headwearId': headwearId,
      'eyewearId': eyewearId,
      'auraId': auraId,
    };
  }

  factory StudentAvatarConfig.fromJson(Map<String, dynamic> json) {
    return StudentAvatarConfig(
      skinToneId: json['skinToneId'] as String? ?? 'skin_warm',
      hairStyleId: json['hairStyleId'] as String? ?? 'hair_curly',
      hairColorHex: json['hairColorHex'] as String? ?? '#2B231D',
      eyesId: json['eyesId'] as String? ?? 'eyes_cheerful',
      outfitId: json['outfitId'] as String? ?? 'outfit_varsity_emerald',
      headwearId: json['headwearId'] as String?,
      eyewearId: json['eyewearId'] as String?,
      auraId: json['auraId'] as String?,
    );
  }

  String encode() => jsonEncode(toJson());

  static StudentAvatarConfig decode(String jsonStr) {
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return StudentAvatarConfig.fromJson(map);
    } catch (_) {
      return StudentAvatarConfig.defaultScholar();
    }
  }
}
