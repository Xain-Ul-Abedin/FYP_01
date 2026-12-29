import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Populates SharedPreferences with 77 days of authentic student activity
/// for the offline test user (TestUser@Syncra.com).
/// Simulates a dedicated undergraduate software engineering student who has
/// actively utilized Syncra every single day for 77 continuous days.
class DemoDataSeeder {
  static const String _kHabitsKey = 'syncra_habits_catalog_v2';
  static const String _kDemoSeededKey = 'syncra_demo_seeded_77_days_v2';
  static const String _demoUserId = 'demo_syncra_testuser_v1';

  /// Seed all 77-day telemetry and habit data.
  static Future<void> seedIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_kDemoSeededKey) == true) return;

    await seed77DayUser(prefs);
    await prefs.setBool(_kDemoSeededKey, true);
  }

  /// Force re-seed (guarantees refreshed 77-day telemetry on login).
  static Future<void> resetAndReseed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kDemoSeededKey);
    await seed77DayUser(prefs);
    await prefs.setBool(_kDemoSeededKey, true);
  }

  static Future<void> seed77DayUser(SharedPreferences prefs) async {
    // 1. 8 realistic university habits representing 77 days of active coursework
    final habits = <Map<String, dynamic>>[
      {
        'id': 'habit_demo_001',
        'title': 'Algorithms Problem Set',
        'category': 'Algorithms',
        'streakDays': 77,
        'isDone': true,
        'targetDurationMinutes': 45,
        'iconName': 'code',
      },
      {
        'id': 'habit_demo_002',
        'title': 'Distributed Systems Lab',
        'category': 'Distributed Systems',
        'streakDays': 77,
        'isDone': true,
        'targetDurationMinutes': 60,
        'iconName': 'terminal',
      },
      {
        'id': 'habit_demo_003',
        'title': 'Mobile App Clean Architecture & Riverpod',
        'category': 'Mobile Dev',
        'streakDays': 64,
        'isDone': true,
        'targetDurationMinutes': 50,
        'iconName': 'phone_android',
      },
      {
        'id': 'habit_demo_004',
        'title': 'Software Architecture & IEEE Specs',
        'category': 'Architecture',
        'streakDays': 52,
        'isDone': true,
        'targetDurationMinutes': 40,
        'iconName': 'architecture',
      },
      {
        'id': 'habit_demo_005',
        'title': 'FYP Sprint Deliverables & Code Review',
        'category': 'FYP',
        'streakDays': 77,
        'isDone': true,
        'targetDurationMinutes': 35,
        'iconName': 'checklist',
      },
      {
        'id': 'habit_demo_006',
        'title': 'Deep Work Focus Sprint (50 min)',
        'category': 'Focus',
        'streakDays': 71,
        'isDone': true,
        'targetDurationMinutes': 50,
        'iconName': 'timer',
      },
      {
        'id': 'habit_demo_007',
        'title': 'Campus Hydration & Daily Walk (2.5L)',
        'category': 'Wellness',
        'streakDays': 77,
        'isDone': true,
        'targetDurationMinutes': 20,
        'iconName': 'water_drop',
      },
      {
        'id': 'habit_demo_008',
        'title': 'Evening Lecture Notes Synthesis',
        'category': 'Revision',
        'streakDays': 42,
        'isDone': false, // In-progress for tonight (7/8 completed = 88% goal)
        'targetDurationMinutes': 30,
        'iconName': 'menu_book',
      },
    ];

    await prefs.setString(_kHabitsKey, json.encode(habits));

    // 2. Realistic weekly focus hours (Mon..Sun) - fluctuating with real study load
    // Total weekly study: 32.2 hours, 6 out of 7 days meet the 4.0h target
    final weeklyStudyHours = [4.5, 5.2, 4.0, 6.0, 4.8, 3.5, 4.2];

    // 3. Living Home Summary state for the 77-day regular user
    final homeSummary = <String, dynamic>{
      'studentName': 'Zain Ahmed',
      'rollNo': '21-BSE-042',
      'university': 'Punjab Tianjin University of Technology',
      'sparksBalance': 3850,
      'currentStreak': 77,
      'streakShields': 2,
      'dailyGoalPercentage': 88,
      'completedHabitsCount': 7,
      'totalHabitsCount': 8,
      'weekDayStatuses': [true, true, true, true, true, true, true],
      'dailyStudyHours': weeklyStudyHours,
      'habits': habits,
      'heroSprintTitle': 'Coursework Sprint: Mid-Term Milestones',
      'heroSprintSubtitle': '7 of 8 habits completed today • 77-Day Active Momentum',
      'academicModules': [
        {
          'id': 'm_01',
          'title': 'Coursework Sprints',
          'subtitle': 'Active Syllabi',
          'countText': '1 Task Pending',
          'category': 'Deliverables',
          'badgeText': '1 ACTIVE',
          'accentColorHex': 4294937216,
          'iconKey': 'assignment',
        },
        {
          'id': 'm_02',
          'title': 'Timetable Radar',
          'subtitle': '75% Limit Guard',
          'countText': 'Class Schedule',
          'category': 'Attendance',
          'badgeText': 'AI PARSER',
          'accentColorHex': 4286764282,
          'iconKey': 'schedule',
        },
        {
          'id': 'm_03',
          'title': 'Daily Velocity',
          'subtitle': 'Momentum Index',
          'countText': '77 Day Streak',
          'category': 'Habits',
          'badgeText': '2.0x SPEED',
          'accentColorHex': 4289253248,
          'iconKey': 'trending_up',
        },
        {
          'id': 'm_04',
          'title': 'Study Squads',
          'subtitle': 'Peer Accountability',
          'countText': 'Campus Pods',
          'category': 'Squads',
          'badgeText': 'CAMPUS RADAR',
          'accentColorHex': 4291728344,
          'iconKey': 'group',
        },
      ],
    };

    final homeSummaryEncoded = json.encode(homeSummary);
    await prefs.setString('syncra_user_${_demoUserId}_home_summary', homeSummaryEncoded);
    await prefs.setString('syncra_home_summary_cache', homeSummaryEncoded);

    // 4. Student Profile state with 77 days of accumulated metrics
    final studentProfile = <String, dynamic>{
      'id': _demoUserId,
      'name': 'Zain Ahmed',
      'email': 'testuser@syncra.com',
      'rollNo': '21-BSE-042',
      'university': 'Punjab Tianjin University of Technology',
      'major': 'Software Engineering Technology',
      'academicYear': 'Junior Year',
      'semester': '5th Semester',
      'bio': 'Software Engineering Student @ PTUT | 77-Day Study & Code Velocity',
      'avatarUrl': '',
      'avatarPresetId': 'preset_botanical',
      'soundEffectsEnabled': true,
      'hapticFeedbackEnabled': true,
      'focusHours': 194.5,
      'sparksBalance': 3850,
      'completedTasks': 412,
      'currentStreak': 77,
      'isVerified': true,
    };

    final profileEncoded = json.encode(studentProfile);
    await prefs.setString('syncra_user_${_demoUserId}_profile', profileEncoded);
    await prefs.setString('syncra_student_profile_v1', profileEncoded);
  }
}
