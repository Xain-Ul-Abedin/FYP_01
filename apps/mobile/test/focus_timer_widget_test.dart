import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncra_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:syncra_mobile/features/habits/presentation/screens/streak_calendar_screen.dart';
import 'package:syncra_mobile/features/habits/presentation/widgets/focus_timer_sheet.dart';
import 'package:syncra_mobile/features/habits/presentation/widgets/streak_shield_banner.dart';
import 'package:syncra_mobile/features/habits/presentation/widgets/habit_edit_dialog.dart';
import 'package:syncra_mobile/features/home/domain/entities/habit_item.dart';

void main() {
  late SharedPreferences testPrefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    testPrefs = await SharedPreferences.getInstance();
  });

  group('Habits & Focus Timer Widget Tests', () {
    testWidgets('FocusTimerSheet renders mode chips, circular timer, and controls', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FocusTimerSheet(
              onSessionCompleted: (_, __) {},
            ),
          ),
        ),
      );

      expect(find.text('Focus Sprint Engine'), findsOneWidget);
      expect(find.text('Pomodoro Sprint (25m)'), findsOneWidget);
      expect(find.text('Deep Work (50m)'), findsOneWidget);
      expect(find.text('Start Focus Sprint'), findsOneWidget);
      expect(find.text('25:00'), findsOneWidget);
      expect(find.text('Acoustic Focus Mode'), findsOneWidget);
    });

    testWidgets('StreakShieldBanner renders shield count and grace period badge', (tester) async {
      bool repairTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StreakShieldBanner(
              streakShields: 2,
              sparksBalance: 350,
              onRepairStreak: () => repairTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('2 Active Shields'), findsOneWidget);
      expect(find.text('48H GRACE'), findsOneWidget);
      expect(find.text('Repair'), findsOneWidget);

      await tester.tap(find.text('Repair'));
      expect(repairTapped, isTrue);
    });

    testWidgets('HabitEditDialog renders title field, category chips, and delete button', (tester) async {
      const habit = HabitItem(
        id: 'h-1',
        title: 'Review System Architecture',
        category: 'Study',
        streakDays: 4,
        isDone: false,
        targetDurationMinutes: 30,
      );

      bool saveCalled = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitEditDialog(
              habit: habit,
              onSave: (t, c, d) => saveCalled = true,
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('Edit Focus Sprint'), findsOneWidget);
      expect(find.text('Review System Architecture'), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);

      await tester.tap(find.text('Save Changes'));
      expect(saveCalled, isTrue);
    });

    testWidgets('StreakCalendarScreen renders momentum velocity hero, calendar tabs, and shield vault', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(testPrefs),
          ],
          child: const MaterialApp(
            home: StreakCalendarScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Streak & Heatmap Radar'), findsOneWidget);
      expect(find.text('Monthly Calendar'), findsOneWidget);
      expect(find.text('Activity Heatmap'), findsOneWidget);
      expect(find.text('Streak Milestones'), findsOneWidget);
    });
  });
}
