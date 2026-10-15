import 'dart:convert';

/// Enum defining the student's active avatar display mode.
enum AvatarMode {
  vector, // Custom layered vector character painter
  pfp,    // Curated 3D Glass Bubble PFP (Pinterest style)
  customPhoto, // Device camera / gallery upload
}

/// Domain Entity defining a student's fully customizable modular avatar configuration.
class StudentAvatarConfig {
  final AvatarMode avatarMode;
  final String selectedPfp; // e.g. 'pfp_glass_bubble_01', 'pfp_emerald_sage'
  final List<String> unlockedPfps;

  // Vector Customizer Attributes
  final String gender; // 'male' | 'female'
  final String skinToneId;
  final String hairStyleId;
  final String hairColorHex;
  final String eyesId;
  final String eyebrowsId;
  final String mouthId;
  final String facialHairId; // 'none' | 'mustache' | 'goatee' | 'beard'
  final String glassesId;
  final String outfitId;
  final String bgCanvasColorHex;
  final String? customPhotoPath; // Local device photo path if uploaded

  const StudentAvatarConfig({
    this.avatarMode = AvatarMode.pfp,
    this.selectedPfp = 'pfp_glass_bubble_01',
    this.unlockedPfps = const [
      'pfp_glass_bubble_01',
      'pfp_glass_bubble_02',
      'pfp_glass_bubble_03',
      'pfp_glass_bubble_04',
      'pfp_glass_bubble_05',
    ],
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

  bool get isPfpMode => avatarMode == AvatarMode.pfp;
  bool get isVectorMode => avatarMode == AvatarMode.vector;
  bool get isCustomPhoto => avatarMode == AvatarMode.customPhoto && (customPhotoPath?.isNotEmpty ?? false);

  String get pfpAssetPath => 'assets/avatars/$selectedPfp.png';

  /// Default Starter Avatar (Minimalist Glass Bubble)
  factory StudentAvatarConfig.defaultScholar() {
    return const StudentAvatarConfig(
      avatarMode: AvatarMode.pfp,
      selectedPfp: 'pfp_glass_bubble_01',
      unlockedPfps: [
        'pfp_glass_bubble_01',
        'pfp_glass_bubble_02',
        'pfp_glass_bubble_03',
        'pfp_glass_bubble_04',
        'pfp_glass_bubble_05',
      ],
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

  factory StudentAvatarConfig.defaultMale() => StudentAvatarConfig.defaultScholar();

  /// Default Female Scholar
  factory StudentAvatarConfig.defaultFemale() {
    return const StudentAvatarConfig(
      avatarMode: AvatarMode.pfp,
      selectedPfp: 'pfp_glass_bubble_03',
      unlockedPfps: [
        'pfp_glass_bubble_01',
        'pfp_glass_bubble_02',
        'pfp_glass_bubble_03',
        'pfp_glass_bubble_04',
        'pfp_glass_bubble_05',
      ],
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

  factory StudentAvatarConfig.botanical() {
    return const StudentAvatarConfig(
      avatarMode: AvatarMode.pfp,
      selectedPfp: 'pfp_emerald_sage',
      gender: 'female',
      skinToneId: 'skin_warm',
      hairStyleId: 'female_long_wave',
      hairColorHex: '#22262E',
      eyesId: 'eyes_capsule_normal',
      eyebrowsId: 'brows_classic',
      mouthId: 'mouth_smile',
      facialHairId: 'none',
      glassesId: 'none',
      outfitId: 'outfit_varsity_matcha',
      bgCanvasColorHex: '#A8CF80',
    );
  }

  factory StudentAvatarConfig.logicSystems() {
    return const StudentAvatarConfig(
      avatarMode: AvatarMode.pfp,
      selectedPfp: 'pfp_amethyst_dream',
      gender: 'male',
      skinToneId: 'skin_fair',
      hairStyleId: 'male_side_part',
      hairColorHex: '#22262E',
      eyesId: 'eyes_capsule_normal',
      eyebrowsId: 'brows_classic',
      mouthId: 'mouth_smile',
      facialHairId: 'none',
      glassesId: 'glasses_round_retro',
      outfitId: 'outfit_hoodie_purple',
      bgCanvasColorHex: '#5856D6',
    );
  }

  factory StudentAvatarConfig.codeArchitect() {
    return const StudentAvatarConfig(
      avatarMode: AvatarMode.pfp,
      selectedPfp: 'pfp_cyber_neon',
      gender: 'male',
      skinToneId: 'skin_tan',
      hairStyleId: 'male_slick_flick',
      hairColorHex: '#22262E',
      eyesId: 'eyes_capsule_normal',
      eyebrowsId: 'brows_classic',
      mouthId: 'mouth_smile',
      facialHairId: 'none',
      glassesId: 'none',
      outfitId: 'outfit_polo_cyan',
      bgCanvasColorHex: '#32ADE6',
    );
  }

  StudentAvatarConfig copyWith({
    AvatarMode? avatarMode,
    String? selectedPfp,
    List<String>? unlockedPfps,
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
      avatarMode: avatarMode ?? this.avatarMode,
      selectedPfp: selectedPfp ?? this.selectedPfp,
      unlockedPfps: unlockedPfps ?? this.unlockedPfps,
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
      'avatarMode': avatarMode.name,
      'selectedPfp': selectedPfp,
      'unlockedPfps': unlockedPfps,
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
    AvatarMode mode = AvatarMode.pfp;
    final modeStr = json['avatarMode'] as String?;
    if (modeStr == 'vector') {
      mode = AvatarMode.vector;
    } else if (modeStr == 'customPhoto' || modeStr == 'custom') {
      mode = AvatarMode.customPhoto;
    } else {
      mode = AvatarMode.pfp;
    }

    final rawPfps = json['unlockedPfps'] as List<dynamic>?;
    final unlocked = rawPfps != null
        ? rawPfps.map((e) => e.toString()).toList()
        : const [
            'pfp_glass_bubble_01',
            'pfp_glass_bubble_02',
            'pfp_glass_bubble_03',
            'pfp_glass_bubble_04',
            'pfp_glass_bubble_05',
          ];

    return StudentAvatarConfig(
      avatarMode: mode,
      selectedPfp: json['selectedPfp'] as String? ?? 'pfp_glass_bubble_01',
      unlockedPfps: unlocked,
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
      return StudentAvatarConfig.defaultScholar();
    }
  }
}
