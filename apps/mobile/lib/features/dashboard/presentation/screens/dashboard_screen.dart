import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  final List<HabitItemData> _habits = [
    HabitItemData(title: 'Algorithms Problem Set', category: 'Academic', durationDays: 25, isDone: true),
    HabitItemData(title: 'Hydration Goal (2.5L)', category: 'Health', durationDays: 21, isDone: true),
    HabitItemData(title: 'Deep Work Session (45m)', category: 'Academic', durationDays: 25, isDone: true),
    HabitItemData(title: 'Evening Reflection & Notes', category: 'Mindfulness', durationDays: 14, isDone: false),
  ];

  @override
  Widget build(BuildContext context) {
    final completedCount = _habits.where((h) => h.isDone).length;
    final totalCount = _habits.length;
    final progressPct = totalCount > 0 ? (completedCount / totalCount * 100).round() : 0;

    return Scaffold(
      backgroundColor: MatchaColors.lightBg,
      appBar: AppBar(
        backgroundColor: MatchaColors.lightBg,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: MatchaColors.matchaDeep,
                borderRadius: BorderRadius.circular(19),
              ),
              child: const Center(
                child: Icon(Icons.person, color: Colors.white, size: 22),
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zain-Ul-Abedin',
                  style: TextStyle(
                    color: MatchaColors.lightTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  'Welcome Back',
                  style: TextStyle(
                    color: MatchaColors.lightTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: MatchaColors.lightBorder),
            ),
            child: const Row(
              children: [
                Icon(Icons.bolt, color: MatchaColors.matchaDeep, size: 16),
                SizedBox(width: 4),
                Text(
                  '250 Sparks',
                  style: TextStyle(
                    color: MatchaColors.lightTextPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Daily Goal Capsule Card (Matching reference image)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: MatchaColors.pillDark,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daily Goal',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: MatchaColors.matchaLime,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$progressPct%',
                          style: const TextStyle(
                            color: MatchaColors.pillDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 7-Day Day Strip (Mon..Sun)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildDayCapsule('Mon', true),
                      _buildDayCapsule('Tue', true),
                      _buildDayCapsule('Wed', true),
                      _buildDayCapsule('Thr', true),
                      _buildDayCapsule('Fri', false, isToday: true),
                      _buildDayCapsule('Sat', false),
                      _buildDayCapsule('Sun', false),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bento Grid Row: Habit Card + Streak Days Card
            Row(
              children: [
                // Left Habit Summary Card
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC7E298),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Habits',
                          style: TextStyle(
                            color: MatchaColors.pillDark,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.check_circle_outline, color: MatchaColors.matchaDeep, size: 24),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$completedCount of $totalCount',
                                  style: const TextStyle(
                                    color: MatchaColors.pillDark,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Text(
                                  'Completed',
                                  style: TextStyle(
                                    color: Color(0xFF3B5E28),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Right Streak Days Card
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: MatchaColors.pillDark,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '25',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Icon(Icons.local_fire_department_rounded, color: Color(0xFFFF7A00), size: 26),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Streak Days',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '1 Shield Active',
                          style: TextStyle(
                            color: MatchaColors.matchaLime,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Timetable & Attendance Radar Card (FR-10)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: MatchaColors.lightBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: MatchaColors.lightCardAccent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.schedule_rounded, color: MatchaColors.matchaDeep, size: 24),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Software Engineering Lab',
                          style: TextStyle(
                            color: MatchaColors.lightTextPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Attendance: 85% • 2 absences allowed before 75% limit',
                          style: TextStyle(
                            color: MatchaColors.lightTextSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'SAFE',
                      style: TextStyle(
                        color: Color(0xFF2E7D32),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Task Board & Habits Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'TODAYS FOCUS',
                  style: TextStyle(
                    color: MatchaColors.lightTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                Text(
                  '$completedCount Done',
                  style: const TextStyle(
                    color: MatchaColors.matchaDeep,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ..._habits.map((habit) => _buildHabitRow(habit)),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: MatchaColors.lightBorder, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.white,
          selectedItemColor: MatchaColors.pillDark,
          unselectedItemColor: MatchaColors.lightTextMuted,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.check_circle_outline),
              activeIcon: Icon(Icons.check_circle_rounded),
              label: 'Habits',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today_rounded),
              label: 'Timetable',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront_rounded),
              label: 'Store',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCapsule(String label, bool isDone, {bool isToday = false}) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: isToday ? MatchaColors.matchaLime : Colors.white60,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isDone
                ? MatchaColors.matchaLime
                : (isToday ? Colors.white24 : Colors.transparent),
            shape: BoxShape.circle,
            border: Border.all(
              color: isDone ? MatchaColors.matchaLime : Colors.white30,
              width: 1.5,
            ),
          ),
          child: isDone
              ? const Center(
                  child: Icon(Icons.check, size: 18, color: MatchaColors.pillDark),
                )
              : (isToday
                  ? const Center(
                      child: Text('C', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    )
                  : null),
        ),
      ],
    );
  }

  Widget _buildHabitRow(HabitItemData habit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: habit.isDone ? MatchaColors.matchaLime.withAlpha(150) : MatchaColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                habit.isDone = !habit.isDone;
              });
            },
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: habit.isDone ? MatchaColors.matchaDeep : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: habit.isDone ? MatchaColors.matchaDeep : MatchaColors.lightBorder,
                  width: 2,
                ),
              ),
              child: habit.isDone
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  style: TextStyle(
                    color: MatchaColors.lightTextPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    decoration: habit.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${habit.category} • ${habit.durationDays} Days Streak',
                  style: const TextStyle(
                    color: MatchaColors.lightTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: MatchaColors.lightCardAccent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${habit.durationDays}d',
              style: const TextStyle(
                color: MatchaColors.matchaDeep,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HabitItemData {
  String title;
  String category;
  int durationDays;
  bool isDone;

  HabitItemData({
    required this.title,
    required this.category,
    required this.durationDays,
    required this.isDone,
  });
}
