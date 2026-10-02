/// Domain Entity defining an available avatar customization item or layer component.
class AvatarItem {
  final String id;
  final String title;
  final String category; // 'skin', 'hair', 'eyes', 'outfit', 'headwear', 'aura'
  final String assetKey;
  final int sparksCost;
  final bool isPaywallExclusive;
  final bool isDefaultUnlocked;
  final String description;

  const AvatarItem({
    required this.id,
    required this.title,
    required this.category,
    required this.assetKey,
    this.sparksCost = 0,
    this.isPaywallExclusive = false,
    this.isDefaultUnlocked = true,
    this.description = '',
  });

  bool get isFree => sparksCost == 0 && !isPaywallExclusive;
}
