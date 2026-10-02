class StoreItem {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final int sparksCost;
  final String iconType;
  final String description;
  final List<String> perks;
  final bool isPurchased;
  final bool isEquipped;

  const StoreItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.sparksCost,
    required this.iconType,
    required this.description,
    this.perks = const [],
    this.isPurchased = false,
    this.isEquipped = false,
  });

  StoreItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? category,
    int? sparksCost,
    String? iconType,
    String? description,
    List<String>? perks,
    bool? isPurchased,
    bool? isEquipped,
  }) {
    return StoreItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      sparksCost: sparksCost ?? this.sparksCost,
      iconType: iconType ?? this.iconType,
      description: description ?? this.description,
      perks: perks ?? this.perks,
      isPurchased: isPurchased ?? this.isPurchased,
      isEquipped: isEquipped ?? this.isEquipped,
    );
  }
}
