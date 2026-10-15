class StoreItem {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final int sparksCost;
  final double usdPrice;
  final String iconType;
  final String description;
  final List<String> perks;
  final bool isPurchased;
  final bool isEquipped;
  final bool isSaved;

  const StoreItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.sparksCost,
    this.usdPrice = 0.99,
    required this.iconType,
    required this.description,
    this.perks = const [],
    this.isPurchased = false,
    this.isEquipped = false,
    this.isSaved = false,
  });

  StoreItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? category,
    int? sparksCost,
    double? usdPrice,
    String? iconType,
    String? description,
    List<String>? perks,
    bool? isPurchased,
    bool? isEquipped,
    bool? isSaved,
  }) {
    return StoreItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      sparksCost: sparksCost ?? this.sparksCost,
      usdPrice: usdPrice ?? this.usdPrice,
      iconType: iconType ?? this.iconType,
      description: description ?? this.description,
      perks: perks ?? this.perks,
      isPurchased: isPurchased ?? this.isPurchased,
      isEquipped: isEquipped ?? this.isEquipped,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
