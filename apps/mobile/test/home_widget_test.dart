import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncra_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:syncra_mobile/features/home/domain/entities/academic_module.dart';
import 'package:syncra_mobile/features/home/domain/entities/habit_item.dart';
import 'package:syncra_mobile/features/home/domain/entities/home_summary.dart';
import 'package:syncra_mobile/features/home/presentation/widgets/streak_status_bar.dart';
import 'package:syncra_mobile/features/home/presentation/widgets/hero_sprint_card.dart';
import 'package:syncra_mobile/features/home/presentation/widgets/daily_goal_card.dart';
import 'package:syncra_mobile/features/home/presentation/widgets/quick_tools_row.dart';
import 'package:syncra_mobile/features/home/presentation/widgets/bento_academic_grid.dart';
import 'package:syncra_mobile/features/home/presentation/widgets/habit_list_card.dart';
import 'package:syncra_mobile/features/home/presentation/widgets/weekly_study_bar_chart_card.dart';
import 'package:syncra_mobile/features/home/presentation/widgets/subject_distribution_pie_chart_card.dart';
import 'package:syncra_mobile/core/widgets/syncra_top_bar.dart';
import 'package:syncra_mobile/features/navigation/presentation/widgets/pinterest_floating_navbar.dart';
import 'package:syncra_mobile/features/navigation/presentation/screens/main_navigation_shell.dart';

void main() {
  late SharedPreferences testPrefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    testPrefs = await SharedPreferences.getInstance();
  });

  const testSummary = HomeSummary(
    studentName: 'Zain Ul Abedin',
    rollNo: 'PTUT-F21-BSE-042',
    university: 'Punjab Tianjin University of Technology',
    sparksBalance: 350,
    currentStreak: 7,
    streakShields: 2,
    dailyGoalPercentage: 75,
    completedHabitsCount: 3,
    totalHabitsCount: 4,
    weekDayStatuses: [true, true, true, true, true, false, false],
    habits: [
      HabitItem(
        id: 'h-1',
        title: 'Algorithms: Dynamic Programming Set',
        category: 'Study',
        streakDays: 5,
        isDone: true,
        targetDurationMinutes: 45,
      ),
      HabitItem(
        id: 'h-2',
        title: 'Software Architecture Review',
        category: 'Revision',
        streakDays: 3,
        isDone: false,
        targetDurationMinutes: 30,
      ),
    ],
    academicModules: [
      AcademicModule(
        id: 'mod-1',
        title: 'Coursework Sprints',
        subtitle: 'Finals Prep & Milestones',
        countText: '3 Active Sprints',
        category: 'Assignments',
        badgeText: 'Due in 4 Days',
        accentColorHex: 0xFFFFE4DE,
        iconKey: 'assignment',
      ),
      AcademicModule(
        id: 'mod-2',
        title: 'Timetable Radar',
        subtitle: 'Lab 4 • CS Department',
        countText: 'Next: 02:00 PM',
        category: 'Schedule',
        badgeText: 'Live Room 302',
        accentColorHex: 0xFFE3F2FD,
        iconKey: 'schedule',
      ),
    ],
    heroSprintTitle: 'Coursework Sprint: Finals Prep',
    heroSprintSubtitle: '3 milestones due in 4 days • Sync with Squad',
  );

  Widget createTestWidget(Widget child) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(testPrefs),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  group('Home Presentation Widget Tests', () {
    testWidgets('StreakStatusBar renders student profile, flame streak, and sparks', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          Scaffold(
            body: StreakStatusBar.fromSummary(summary: testSummary),
          ),
        ),
      );

      expect(find.textContaining('Zain'), findsWidgets);
      expect(find.textContaining('7'), findsWidgets);
      expect(find.textContaining('350'), findsOneWidget);
    });

    testWidgets('WeeklyStudyBarChartCard renders focus analytics and daily total', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const Scaffold(
            body: WeeklyStudyBarChartCard(
              dailyHours: [4.2, 5.5, 3.8, 6.0, 4.5, 2.5, 3.2],
            ),
          ),
        ),
      );

      expect(find.text('Focus Analytics'), findsOneWidget);
      expect(find.text('Weekly Study Distribution'), findsOneWidget);
      expect(find.text('29.7h'), findsOneWidget);
    });

    testWidgets('SubjectDistributionPieChartCard renders donut split and courses', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          Scaffold(
            body: SubjectDistributionPieChartCard(
              habits: testSummary.habits,
            ),
          ),
        ),
      );

      expect(find.text('Coursework Split'), findsOneWidget);
      expect(find.text('2 Courses'), findsOneWidget);
      expect(find.text('Study'), findsOneWidget);
      expect(find.text('Revision'), findsOneWidget);
    });

    testWidgets('SyncraTopBar renders top bar with stats and hamburger menu', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const Scaffold(
            body: SyncraTopBar(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
      expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
      expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
    });

    testWidgets('HeroSprintCard renders title and start sprint button', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        createTestWidget(
          Scaffold(
            body: HeroSprintCard.fromSummary(
              summary: testSummary,
              onStartSprint: () => pressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Coursework Sprint: Finals Prep'), findsOneWidget);
      expect(find.text('Start Sprint'), findsOneWidget);

      await tester.tap(find.text('Start Sprint'));
      expect(pressed, isTrue);
    });

    testWidgets('DailyGoalCard renders 7-day capsule streak strip and percentage', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          Scaffold(
            body: DailyGoalCard.fromSummary(summary: testSummary),
          ),
        ),
      );

      expect(find.text('Daily Goal'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);
    });

    testWidgets('QuickToolsRow renders squircle study tools', (tester) async {
      String? tappedTool;
      await tester.pumpWidget(
        createTestWidget(
          Scaffold(
            body: QuickToolsRow(
              onToolTap: (id) => tappedTool = id,
            ),
          ),
        ),
      );

      expect(find.text('Doc Vault'), findsOneWidget);
      expect(find.text('Focus Timer'), findsOneWidget);
      expect(find.text('Ask via Link'), findsOneWidget);
      expect(find.text('AI Summary'), findsOneWidget);

      await tester.tap(find.text('Focus Timer'));
      expect(tappedTool, 'Focus Timer');
    });

    testWidgets('BentoAcademicGrid renders academic command modules', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          Scaffold(
            body: BentoAcademicGrid(
              modules: testSummary.academicModules,
              onModuleTap: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Coursework Sprints'), findsOneWidget);
      expect(find.text('Timetable Radar'), findsOneWidget);
      expect(find.text('Due in 4 Days'), findsOneWidget);
      expect(find.text('Live Room 302'), findsOneWidget);
    });

    testWidgets('HabitListCard renders interactive habits and calls toggle callback', (tester) async {
      String? toggledId;
      await tester.pumpWidget(
        createTestWidget(
          Scaffold(
            body: HabitListCard(
              habits: testSummary.habits,
              onToggle: (id) => toggledId = id,
              onAddNew: () {},
            ),
          ),
        ),
      );

      expect(find.text('Focus & Habit Sprints'), findsOneWidget);
      expect(find.text('Algorithms: Dynamic Programming Set'), findsOneWidget);
      expect(find.text('Software Architecture Review'), findsOneWidget);

      await tester.tap(find.text('Software Architecture Review'));
      expect(toggledId, 'h-2');
    });

    testWidgets('PinterestFloatingNavbar renders 5 items including Store tab', (tester) async {
      int selected = 0;

      await tester.pumpWidget(
        createTestWidget(
          Scaffold(
            body: PinterestFloatingNavbar(
              currentIndex: selected,
              onTap: (i) => selected = i,
            ),
          ),
        ),
      );

      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Habits'), findsOneWidget);
      expect(find.text('Store'), findsOneWidget);
      expect(find.text('Squads'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.byIcon(Icons.storefront_rounded), findsOneWidget);

      await tester.tap(find.text('Store'));
      expect(selected, 3);
    });

    testWidgets('MainNavigationShell renders tabs and switches navigation cleanly', (tester) async {
      await tester.pumpWidget(
        createTestWidget(const MainNavigationShell()),
      );
      await tester.pumpAndSettle();

      // Dashboard tab initial render
      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Focus & Habit Sprints'), findsOneWidget);

      // Switch to Habits tab
      await tester.tap(find.text('Habits'));
      await tester.pumpAndSettle();
      expect(find.text('Habit & Focus Sprints'), findsOneWidget);

      // Switch to Store tab
      await tester.tap(find.text('Store'));
      await tester.pumpAndSettle();
      expect(find.text('Sparks Store'), findsWidgets);

      // Switch to Squads tab
      await tester.tap(find.text('Squads'));
      await tester.pumpAndSettle();
      expect(find.text('Study Squads'), findsWidgets);

      // Switch to Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Student Profile'), findsWidgets);
    });
  });
}
