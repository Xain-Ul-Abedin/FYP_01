class HabitFilter {
  final String category;
  final String searchQuery;
  final int page;
  final int pageSize;
  final String sortBy;

  const HabitFilter({
    this.category = 'All',
    this.searchQuery = '',
    this.page = 1,
    this.pageSize = 5,
    this.sortBy = 'priority',
  });

  HabitFilter copyWith({
    String? category,
    String? searchQuery,
    int? page,
    int? pageSize,
    String? sortBy,
  }) {
    return HabitFilter(
      category: category ?? this.category,
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}
