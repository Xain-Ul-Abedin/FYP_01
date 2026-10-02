import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../home/presentation/widgets/quick_action_modal.dart';
import '../widgets/focus_timer_sheet.dart';
import '../widgets/habit_edit_dialog.dart';
import '../widgets/streak_shield_banner.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Study', 'Assignment', 'Coding', 'Revision', 'Wellness'];

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? MatchaColors.obsidian : MatchaColors.lightBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with Focus Timer & Add Habit CTAs
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Habit & Focus Sprints',
                        style: GoogleFonts.lexend(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? MatchaColors.darkTextPrimary
                              : MatchaColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Build consistent daily momentum',
                        style: GoogleFonts.lexend(
                          fontSize: 13,
                          color: isDark
                              ? MatchaColors.darkTextSecondary
                              : MatchaColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const InfoTooltipButton(
                        title: 'Habit & Focus Sprint System',
                        description:
                            'Syncra combines daily micro-habits with timed Pomodoro focus intervals to maintain academic velocity.',
                        bulletPoints: [
                          'Completed habits contribute to daily goal progress and +15 Sparks',
                          'Focus sessions award +25 to +60 Sparks and level XP',
                          'Tap any habit card to edit or customize durations',
                        ],
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Launch Focus Timer',
                        icon: Icon(
                          Icons.timer_outlined,
                          color: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaPrimary,
                          size: 26,
                        ),
                        onPressed: () {
                          FocusTimerSheet.show(
                            context,
                            onSessionCompleted: (duration, mode) {
                              ref
                                  .read(homeControllerProvider.notifier)
                                  .logFocusSession(duration, mode);
                            },
                          );
                        },
                      ),
                      IconButton(
                        tooltip: 'Add New Sprint',
                        icon: Icon(
                          Icons.add_circle_rounded,
                          color: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaPrimary,
                          size: 28,
                        ),
                        onPressed: () {
                          QuickActionModal.show(
                            context,
                            onAddHabit: (title, category, duration) {
                              ref
                                  .read(homeControllerProvider.notifier)
                                  .addHabit(title, category, duration);
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Streak & Analytics Banner
              homeState.when(
                initial: () => const SizedBox.shrink(),
                loading: () => const SizedBox.shrink(),
                error: (_) => const SizedBox.shrink(),
                loaded: (summary) => Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [
                                  MatchaColors.surfaceCharcoal,
                                  MatchaColors.cardSurface,
                                ]
                              : [
                                  MatchaColors.lightCard,
                                  MatchaColors.lightCardAccent.withAlpha(100),
                                ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark
                              ? MatchaColors.darkBorder
                              : MatchaColors.lightBorder,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatColumn(
                            icon: Icons.local_fire_department_rounded,
                            iconColor: MatchaColors.alertWarning,
                            value: '${summary.currentStreak} Days',
                            label: 'Current Streak',
                            isDark: isDark,
                          ),
                          Container(
                            height: 38,
                            width: 1,
                            color: isDark
                                ? MatchaColors.darkBorder
                                : MatchaColors.lightBorder,
                          ),
                          _StatColumn(
                            icon: Icons.track_changes_rounded,
                            iconColor: isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaPrimary,
                            value: '${summary.dailyGoalPercentage}%',
                            label: 'Daily Velocity',
                            isDark: isDark,
                          ),
                          Container(
                            height: 38,
                            width: 1,
                            color: isDark
                                ? MatchaColors.darkBorder
                                : MatchaColors.lightBorder,
                          ),
                          _StatColumn(
                            icon: Icons.bolt_rounded,
                            iconColor: const Color(0xFFF9A825),
                            value: '${summary.sparksBalance}',
                            label: 'Sparks Balance',
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Streak Shield Grace Banner
                    StreakShieldBanner(
                      streakShields: summary.streakShields,
                      sparksBalance: summary.sparksBalance,
                      onRepairStreak: () {
                        ref.read(homeControllerProvider.notifier).repairStreak();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Streak Shield applied! Active momentum protected.',
                              style: GoogleFonts.lexend(),
                            ),
                            backgroundColor: isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaDeep,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Prominent Start Focus Sprint Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    FocusTimerSheet.show(
                      context,
                      onSessionCompleted: (duration, mode) {
                        ref
                            .read(homeControllerProvider.notifier)
                            .logFocusSession(duration, mode);
                      },
                    );
                  },
                  icon: const Icon(Icons.play_circle_fill_rounded, size: 22),
                  label: const Text('Start Focus Sprint (Pomodoro)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.pillDark,
                    foregroundColor:
                        isDark ? MatchaColors.obsidian : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          filter,
                          style: GoogleFonts.lexend(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? (isDark
                                    ? MatchaColors.obsidian
                                    : Colors.white)
                                : (isDark
                                    ? MatchaColors.darkTextSecondary
                                    : MatchaColors.lightTextSecondary),
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.pillDark,
                        backgroundColor: isDark
                            ? MatchaColors.surfaceCharcoal
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected
                                ? Colors.transparent
                                : (isDark
                                    ? MatchaColors.darkBorder
                                    : MatchaColors.lightBorder),
                          ),
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedFilter = filter);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Habits List
              homeState.when(
                initial: () => const Center(child: CircularProgressIndicator()),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (msg) => Center(child: Text(msg)),
                loaded: (summary) {
                  final filteredHabits = _selectedFilter == 'All'
                      ? summary.habits
                      : summary.habits
                          .where((h) =>
                              h.category.toLowerCase() ==
                              _selectedFilter.toLowerCase())
                          .toList();

                  if (filteredHabits.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.checklist_rounded,
                              size: 48,
                              color: isDark
                                  ? MatchaColors.darkTextMuted
                                  : MatchaColors.lightTextMuted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No sprints in this category',
                              style: GoogleFonts.lexend(
                                fontSize: 14,
                                color: isDark
                                    ? MatchaColors.darkTextMuted
                                    : MatchaColors.lightTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredHabits.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final habit = filteredHabits[index];
                      return InkWell(
                        onTap: () {
                          HabitEditDialog.show(
                            context,
                            habit: habit,
                            onSave: (title, category, duration) {
                              ref
                                  .read(homeControllerProvider.notifier)
                                  .updateHabit(habit.id, title, category, duration);
                            },
                            onDelete: () {
                              ref
                                  .read(homeControllerProvider.notifier)
                                  .deleteHabit(habit.id);
                            },
                          );
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? MatchaColors.surfaceCharcoal
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? MatchaColors.darkBorder
                                  : MatchaColors.lightBorder,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  ref
                                      .read(homeControllerProvider.notifier)
                                      .toggleHabit(habit.id);
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: habit.isCompleted
                                        ? (isDark
                                            ? MatchaColors.darkMatchaPrimary
                                            : MatchaColors.matchaPrimary)
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: habit.isCompleted
                                          ? Colors.transparent
                                          : (isDark
                                              ? MatchaColors.darkTextMuted
                                              : MatchaColors.lightTextMuted),
                                      width: 2,
                                    ),
                                  ),
                                  child: habit.isCompleted
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 20,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      habit.title,
                                      style: GoogleFonts.lexend(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        decoration: habit.isCompleted
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                        color: habit.isCompleted
                                            ? (isDark
                                                ? MatchaColors.darkTextMuted
                                                : MatchaColors.lightTextMuted)
                                            : (isDark
                                                ? MatchaColors.darkTextPrimary
                                                : MatchaColors.lightTextPrimary),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          'Streak: ${habit.streakCount} days',
                                          style: GoogleFonts.lexend(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: isDark
                                                ? MatchaColors.darkTextSecondary
                                                : MatchaColors.lightTextSecondary,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          '${habit.targetDurationMinutes} min',
                                          style: GoogleFonts.lexend(
                                            fontSize: 12,
                                            color: isDark
                                                ? MatchaColors.darkTextMuted
                                                : MatchaColors.lightTextMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? MatchaColors.cardSurfaceLight
                                      : MatchaColors.lightCardAccent.withAlpha(120),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  habit.category,
                                  style: GoogleFonts.lexend(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? MatchaColors.darkMatchaAccent
                                        : MatchaColors.matchaDeep,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final bool isDark;

  const _StatColumn({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.lexend(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: isDark
                ? MatchaColors.darkTextPrimary
                : MatchaColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.lexend(
            fontSize: 11,
            color: isDark
                ? MatchaColors.darkTextSecondary
                : MatchaColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}
