/// Represents a custom avatar accessory, styling option, or swatch item
class AvatarItem {
  final String id;
  final String title;
  final String category; // 'gender' | 'skin' | 'hair' | 'eyes' | 'brows' | 'mouth' | 'facial_hair' | 'glasses' | 'outfit' | 'bg' | 'custom_photo'
  final String assetKey; // Color hex code, style code, or asset identifier
  final int sparksCost;
  final bool isDefaultUnlocked;
  final bool isPaywallExclusive;
  final String forGender; // 'all' | 'male' | 'female'

  const AvatarItem({
    required this.id,
    required this.title,
    required this.category,
    required this.assetKey,
    this.sparksCost = 0,
    this.isDefaultUnlocked = true,
    this.isPaywallExclusive = false,
    this.forGender = 'all',
  });
}
