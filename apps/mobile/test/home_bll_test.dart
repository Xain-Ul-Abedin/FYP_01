import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncra_mobile/features/home/data/datasources/home_local_data_source.dart';
import 'package:syncra_mobile/features/home/data/models/academic_module_model.dart';
import 'package:syncra_mobile/features/home/data/models/habit_item_model.dart';
import 'package:syncra_mobile/features/home/data/models/home_summary_model.dart';
import 'package:syncra_mobile/features/home/domain/entities/academic_module.dart';
import 'package:syncra_mobile/features/home/domain/entities/habit_item.dart';
import 'package:syncra_mobile/features/home/domain/entities/home_summary.dart';

void main() {
  group('Home Domain & Entity Tests', () {
    test('HabitItem entity handles toggle state correctly', () {
      const habit = HabitItem(
        id: 'h-1',
        title: 'Review System Architecture',
        category: 'Study',
        streakDays: 4,
        isDone: false,
        targetDurationMinutes: 30,
      );

      expect(habit.id, 'h-1');
      expect(habit.title, 'Review System Architecture');
      expect(habit.isCompleted, isFalse);
      expect(habit.isDone, isFalse);
      expect(habit.streakDays, 4);
      expect(habit.streakCount, 4);

      final toggled = habit.copyWith(
        isDone: true,
        streakDays: 5,
      );

      expect(toggled.isCompleted, isTrue);
      expect(toggled.streakCount, 5);
    });

    test('AcademicModule entity preserves styling and metadata', () {
      const module = AcademicModule(
        id: 'mod-1',
        title: 'Coursework Sprints',
        subtitle: 'Finals Prep & Milestones',
        countText: '3 Active Sprints',
        category: 'Assignments',
        badgeText: 'Due in 4 Days',
        accentColorHex: 0xFFFFE4DE,
        iconKey: 'assignment',
      );

      expect(module.id, 'mod-1');
      expect(module.title, 'Coursework Sprints');
      expect(module.badgeText, 'Due in 4 Days');
      expect(module.accentColorHex, 0xFFFFE4DE);
    });

    test('HomeSummary entity computes completion and streaks', () {
      const habits = [
        HabitItem(
          id: 'h-1',
          title: 'Algorithms Revision',
          category: 'Study',
          streakDays: 5,
          isDone: true,
          targetDurationMinutes: 45,
        ),
        HabitItem(
          id: 'h-2',
          title: 'Database Lab Assignment',
          category: 'Assignment',
          streakDays: 3,
          isDone: false,
          targetDurationMinutes: 30,
        ),
      ];

      const summary = HomeSummary(
        studentName: 'Zain Ul Abedin',
        rollNo: 'PTUT-F21-BSE-042',
        university: 'Punjab Tianjin University of Technology',
        sparksBalance: 350,
        currentStreak: 7,
        streakShields: 2,
        dailyGoalPercentage: 50,
        completedHabitsCount: 1,
        totalHabitsCount: 2,
        weekDayStatuses: [true, true, true, true, true, false, false],
        habits: habits,
        academicModules: [],
        heroSprintTitle: 'Coursework Sprint: Finals Prep',
      );

      expect(summary.studentName, 'Zain Ul Abedin');
      expect(summary.currentStreak, 7);
      expect(summary.dailyGoalPercentage, 50);
      expect(summary.habits.length, 2);
      expect(summary.upcomingTaskTitle, 'Coursework Sprint: Finals Prep');
    });
  });

  group('Home DAL Local Data Source Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('HomeLocalDataSource saves and restores summary cache', () async {
      final prefs = await SharedPreferences.getInstance();
      final localDataSource = HomeLocalDataSourceImpl(sharedPreferences: prefs);

      const testModel = HomeSummaryModel(
        studentName: 'Zain Ul Abedin',
        rollNo: 'PTUT-F21-BSE-042',
        university: 'Punjab Tianjin University of Technology',
        sparksBalance: 350,
        currentStreak: 7,
        streakShields: 2,
        dailyGoalPercentage: 100,
        completedHabitsCount: 1,
        totalHabitsCount: 1,
        weekDayStatuses: [true, true, true, true, true, false, false],
        habits: [
          HabitItemModel(
            id: 'h-1',
            title: 'Test Habit',
            category: 'Study',
            streakDays: 1,
            isDone: false,
            targetDurationMinutes: 25,
          ),
        ],
        academicModules: [
          AcademicModuleModel(
            id: 'mod-1',
            title: 'Test Module',
            subtitle: 'Sub',
            countText: '1',
            category: 'Study',
            badgeText: 'Live',
            accentColorHex: 0xFFFFFFFF,
            iconKey: 'test',
          ),
        ],
      );

      await localDataSource.saveHomeSummary(testModel);
      final reloaded = await localDataSource.getHomeSummary();

      expect(reloaded, isNotNull);
      expect(reloaded!.studentName, 'Zain Ul Abedin');
      expect(reloaded.habits.length, 1);
      expect(reloaded.habits.first.title, 'Test Habit');
    });
  });
}
