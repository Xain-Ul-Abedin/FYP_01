import 'dart:convert';

/// Domain Entity defining a student's fully customizable modular avatar configuration,
/// styled after bold, friendly, thick-outlined vector character artwork (Duolingo / Snapchat style).
class StudentAvatarConfig {
  final String gender; // 'male' | 'female'
  final String skinToneId;
  final String hairStyleId;
  final String hairColorHex;
  final String eyesId;
  final String eyebrowsId;
  final String mouthId;
  final String facialHairId; // 'none' | 'mustache' | 'goatee' | 'beard' (male only)
  final String glassesId;
  final String outfitId;
  final String bgCanvasColorHex;
  final String? customPhotoPath; // Local device photo path if uploaded

  const StudentAvatarConfig({
    this.gender = 'male',
    this.skinToneId = 'skin_warm',
    this.hairStyleId = 'male_slick_flick',
    this.hairColorHex = '#22262E',
    this.eyesId = 'eyes_capsule_normal',
    this.eyebrowsId = 'brows_classic',
    this.mouthId = 'mouth_smile',
    this.facialHairId = 'none',
    this.glassesId = 'none',
    this.outfitId = 'outfit_polo_cyan',
    this.bgCanvasColorHex = '#A7E26B',
    this.customPhotoPath,
  });

  bool get isCustomPhoto => customPhotoPath != null && customPhotoPath!.isNotEmpty;

  /// Default Male Scholar (Top Middle in reference)
  factory StudentAvatarConfig.defaultMale() {
    return const StudentAvatarConfig(
      gender: 'male',
      skinToneId: 'skin_warm',
      hairStyleId: 'male_slick_flick',
      hairColorHex: '#22262E',
      eyesId: 'eyes_capsule_normal',
      eyebrowsId: 'brows_classic',
      mouthId: 'mouth_smile',
      facialHairId: 'none',
      glassesId: 'none',
      outfitId: 'outfit_polo_cyan',
      bgCanvasColorHex: '#A7E26B',
    );
  }

  factory StudentAvatarConfig.defaultScholar() => StudentAvatarConfig.defaultMale();
  factory StudentAvatarConfig.botanical() => StudentAvatarConfig.curlyOrangeGlasses();
  factory StudentAvatarConfig.logicSystems() => StudentAvatarConfig.sidePartGlasses();
  factory StudentAvatarConfig.codeArchitect() => StudentAvatarConfig.femalePolkaDots();

  /// Default Female Scholar (Top Right in reference)
  factory StudentAvatarConfig.defaultFemale() {
    return const StudentAvatarConfig(
      gender: 'female',
      skinToneId: 'skin_warm',
      hairStyleId: 'female_long_wave',
      hairColorHex: '#22262E',
      eyesId: 'eyes_capsule_normal',
      eyebrowsId: 'brows_classic',
      mouthId: 'mouth_smile',
      facialHairId: 'none',
      glassesId: 'none',
      outfitId: 'outfit_scoop_yellow',
      bgCanvasColorHex: '#A7E26B',
    );
  }

  /// Preset Curly Afro with Glasses (Bottom Middle in reference)
  factory StudentAvatarConfig.curlyOrangeGlasses() {
    return const StudentAvatarConfig(
      gender: 'male',
      skinToneId: 'skin_fair',
      hairStyleId: 'male_afro_curly',
      hairColorHex: '#C86428',
      eyesId: 'eyes_capsule_normal',
      eyebrowsId: 'brows_classic',
      mouthId: 'mouth_smile',
      facialHairId: 'none',
      glassesId: 'glasses_round_retro',
      outfitId: 'outfit_striped_jersey',
      bgCanvasColorHex: '#A7E26B',
    );
  }

  /// Preset Brown Hair with Glasses (Middle Left in reference)
  factory StudentAvatarConfig.sidePartGlasses() {
    return const StudentAvatarConfig(
      gender: 'male',
      skinToneId: 'skin_fair',
      hairStyleId: 'male_side_part',
      hairColorHex: '#854D27',
      eyesId: 'eyes_capsule_normal',
      eyebrowsId: 'brows_classic',
      mouthId: 'mouth_smile',
      facialHairId: 'none',
      glassesId: 'glasses_thick_square',
      outfitId: 'outfit_hoodie_purple',
      bgCanvasColorHex: '#A7E26B',
    );
  }

  /// Preset Female Polka Dots (Bottom Right in reference)
  factory StudentAvatarConfig.femalePolkaDots() {
    return const StudentAvatarConfig(
      gender: 'female',
      skinToneId: 'skin_warm',
      hairStyleId: 'female_long_locks',
      hairColorHex: '#22262E',
      eyesId: 'eyes_capsule_normal',
      eyebrowsId: 'brows_classic',
      mouthId: 'mouth_smile',
      facialHairId: 'none',
      glassesId: 'none',
      outfitId: 'outfit_polka_turquoise',
      bgCanvasColorHex: '#A7E26B',
    );
  }

  StudentAvatarConfig copyWith({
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
    String? customPhotoPath,
    bool clearCustomPhoto = false,
  }) {
    return StudentAvatarConfig(
      gender: gender ?? this.gender,
      skinToneId: skinToneId ?? this.skinToneId,
      hairStyleId: hairStyleId ?? this.hairStyleId,
      hairColorHex: hairColorHex ?? this.hairColorHex,
      eyesId: eyesId ?? this.eyesId,
      eyebrowsId: eyebrowsId ?? this.eyebrowsId,
      mouthId: mouthId ?? this.mouthId,
      facialHairId: facialHairId ?? this.facialHairId,
      glassesId: glassesId ?? this.glassesId,
      outfitId: outfitId ?? this.outfitId,
      bgCanvasColorHex: bgCanvasColorHex ?? this.bgCanvasColorHex,
      customPhotoPath: clearCustomPhoto ? null : (customPhotoPath ?? this.customPhotoPath),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gender': gender,
      'skinToneId': skinToneId,
      'hairStyleId': hairStyleId,
      'hairColorHex': hairColorHex,
      'eyesId': eyesId,
      'eyebrowsId': eyebrowsId,
      'mouthId': mouthId,
      'facialHairId': facialHairId,
      'glassesId': glassesId,
      'outfitId': outfitId,
      'bgCanvasColorHex': bgCanvasColorHex,
      'customPhotoPath': customPhotoPath,
    };
  }

  factory StudentAvatarConfig.fromJson(Map<String, dynamic> json) {
    return StudentAvatarConfig(
      gender: json['gender'] as String? ?? 'male',
      skinToneId: json['skinToneId'] as String? ?? 'skin_warm',
      hairStyleId: json['hairStyleId'] as String? ?? 'male_slick_flick',
      hairColorHex: json['hairColorHex'] as String? ?? '#22262E',
      eyesId: json['eyesId'] as String? ?? 'eyes_capsule_normal',
      eyebrowsId: json['eyebrowsId'] as String? ?? 'brows_classic',
      mouthId: json['mouthId'] as String? ?? 'mouth_smile',
      facialHairId: json['facialHairId'] as String? ?? 'none',
      glassesId: json['glassesId'] as String? ?? 'none',
      outfitId: json['outfitId'] as String? ?? 'outfit_polo_cyan',
      bgCanvasColorHex: json['bgCanvasColorHex'] as String? ?? '#A7E26B',
      customPhotoPath: json['customPhotoPath'] as String?,
    );
  }

  String encode() => jsonEncode(toJson());

  static StudentAvatarConfig decode(String jsonStr) {
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return StudentAvatarConfig.fromJson(map);
    } catch (_) {
      return StudentAvatarConfig.defaultMale();
    }
  }
}
