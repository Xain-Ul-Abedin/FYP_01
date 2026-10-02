import 'package:flutter_test/flutter_test.dart';
import 'package:syncra_mobile/features/habits/domain/entities/focus_session.dart';
import 'package:syncra_mobile/features/home/domain/entities/habit_item.dart';

void main() {
  group('Habits & Focus Session Domain Tests', () {
    test('FocusSession entity calculates sparks and XP based on duration', () {
      final session25 = FocusSession.fromDuration(
        sessionType: 'pomodoro',
        durationMinutes: 25,
      );

      expect(session25.sparksEarned, 25);
      expect(session25.xpEarned, 50);
      expect(session25.sessionType, 'pomodoro');

      final session50 = FocusSession.fromDuration(
        sessionType: 'deep_work',
        durationMinutes: 50,
      );

      expect(session50.sparksEarned, 50);
      expect(session50.xpEarned, 100);
      expect(session50.sessionType, 'deep_work');
    });

    test('HabitItem entity allows custom duration and editing', () {
      const habit = HabitItem(
        id: 'h-101',
        title: 'Compiler Design Lecture 5 Review',
        category: 'Study',
        streakDays: 6,
        isDone: false,
        targetDurationMinutes: 45,
      );

      expect(habit.targetDurationMinutes, 45);
      expect(habit.isCompleted, isFalse);

      final updated = habit.copyWith(
        title: 'Compiler Design Lab 3 Assignment',
        category: 'Assignment',
        targetDurationMinutes: 60,
      );

      expect(updated.title, 'Compiler Design Lab 3 Assignment');
      expect(updated.category, 'Assignment');
      expect(updated.targetDurationMinutes, 60);
      expect(updated.streakDays, 6);
    });
  });
}
