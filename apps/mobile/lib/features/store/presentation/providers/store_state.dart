import '../../domain/entities/store_item.dart';

class StoreState {
  final int sparksBalance;
  final String activeCategory;
  final List<StoreItem> items;
  final Set<String> wishlistedItemIds;
  final bool isVipUnlocked;
  final bool isLoading;
  final String? successMessage;
  final String? errorMessage;

  const StoreState({
    required this.sparksBalance,
    this.activeCategory = 'All',
    required this.items,
    this.wishlistedItemIds = const {},
    this.isVipUnlocked = false,
    this.isLoading = false,
    this.successMessage,
    this.errorMessage,
  });

  int get sparksVault => sparksBalance;

  List<StoreItem> get filteredItems {
    if (activeCategory == 'All') return items;
    if (activeCategory == 'Saved') {
      return items.where((item) => wishlistedItemIds.contains(item.id) || item.isSaved).toList();
    }
    return items
        .where((item) =>
            item.category.toLowerCase() == activeCategory.toLowerCase())
        .toList();
  }

  StoreState copyWith({
    int? sparksBalance,
    String? activeCategory,
    List<StoreItem>? items,
    Set<String>? wishlistedItemIds,
    bool? isVipUnlocked,
    bool? isLoading,
    String? successMessage,
    String? errorMessage,
  }) {
    return StoreState(
      sparksBalance: sparksBalance ?? this.sparksBalance,
      activeCategory: activeCategory ?? this.activeCategory,
      items: items ?? this.items,
      wishlistedItemIds: wishlistedItemIds ?? this.wishlistedItemIds,
      isVipUnlocked: isVipUnlocked ?? this.isVipUnlocked,
      isLoading: isLoading ?? this.isLoading,
      successMessage: successMessage,
      errorMessage: errorMessage,
    );
  }
}
