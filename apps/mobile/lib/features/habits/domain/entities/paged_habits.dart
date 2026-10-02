import '../../../home/domain/entities/habit_item.dart';

class PagedHabits {
  final List<HabitItem> items;
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final bool hasNextPage;
  final bool hasPrevPage;

  const PagedHabits({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory PagedHabits.empty() {
    return const PagedHabits(
      items: [],
      currentPage: 1,
      totalPages: 1,
      totalCount: 0,
      hasNextPage: false,
      hasPrevPage: false,
    );
  }
}
