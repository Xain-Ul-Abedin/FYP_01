/// Domain Entity: Habit Item
class HabitItem {
  final String id;
  final String title;
  final String category;
  final int streakDays;
  final bool isDone;
  final int targetDurationMinutes;
  final String iconName;

  const HabitItem({
    required this.id,
    required this.title,
    required this.category,
    this.streakDays = 0,
    this.isDone = false,
    this.targetDurationMinutes = 25,
    this.iconName = 'check',
  });

  bool get isCompleted => isDone;
  int get streakCount => streakDays;

  HabitItem copyWith({
    String? id,
    String? title,
    String? category,
    int? streakDays,
    bool? isDone,
    int? targetDurationMinutes,
    String? iconName,
    bool? isCompleted,
    int? streakCount,
  }) {
    return HabitItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      streakDays: streakCount ?? streakDays ?? this.streakDays,
      isDone: isCompleted ?? isDone ?? this.isDone,
      targetDurationMinutes:
          targetDurationMinutes ?? this.targetDurationMinutes,
      iconName: iconName ?? this.iconName,
    );
  }
}
