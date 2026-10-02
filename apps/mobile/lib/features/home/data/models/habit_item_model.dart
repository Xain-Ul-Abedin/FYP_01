import '../../domain/entities/habit_item.dart';

class HabitItemModel extends HabitItem {
  const HabitItemModel({
    required super.id,
    required super.title,
    required super.category,
    required super.streakDays,
    required super.isDone,
    super.targetDurationMinutes = 25,
    super.iconName = 'check',
  });

  factory HabitItemModel.fromJson(Map<String, dynamic> json) {
    return HabitItemModel(
      id: json['id'] ?? json['_id'] ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? 'Academic',
      streakDays: json['streakDays'] ?? json['streak_days'] ?? 0,
      isDone: json['isDone'] ?? json['is_done'] ?? false,
      targetDurationMinutes: json['targetDurationMinutes'] ?? json['target_duration_minutes'] ?? 25,
      iconName: json['iconName'] ?? json['icon'] ?? 'check',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'streakDays': streakDays,
      'isDone': isDone,
      'targetDurationMinutes': targetDurationMinutes,
      'iconName': iconName,
    };
  }

  factory HabitItemModel.fromEntity(HabitItem entity) {
    return HabitItemModel(
      id: entity.id,
      title: entity.title,
      category: entity.category,
      streakDays: entity.streakDays,
      isDone: entity.isDone,
      targetDurationMinutes: entity.targetDurationMinutes,
      iconName: entity.iconName,
    );
  }
}
