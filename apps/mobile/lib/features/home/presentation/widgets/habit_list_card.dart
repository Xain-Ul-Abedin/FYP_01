import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/habit_item.dart';

class HabitListCard extends StatelessWidget {
  final List<HabitItem> habits;
  final Function(String habitId) onToggle;
  final VoidCallback onAddNew;

  const HabitListCard({
    super.key,
    required this.habits,
    required this.onToggle,
    required this.onAddNew,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final completedCount = habits.where((h) => h.isCompleted).length;
    final totalCount = habits.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                          : MatchaColors.matchaPrimary.withAlpha(30),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.task_alt_rounded,
                      size: 20,
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Focus & Habit Sprints',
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
                        '$completedCount of $totalCount completed today',
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          color: isDark
                              ? MatchaColors.darkTextSecondary
                              : MatchaColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              IconButton(
                icon: Icon(
                  Icons.add_circle_outline_rounded,
                  color: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.matchaPrimary,
                  size: 24,
                ),
                onPressed: onAddNew,
                tooltip: 'Add new sprint',
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (habits.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.checklist_rounded,
                      size: 40,
                      color: isDark
                          ? MatchaColors.darkTextMuted
                          : MatchaColors.lightTextMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No focus sprints scheduled',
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
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: habits.length,
              separatorBuilder: (context, index) => Divider(
                height: 16,
                color: isDark
                    ? MatchaColors.darkBorder.withAlpha(100)
                    : MatchaColors.lightBorder.withAlpha(120),
              ),
              itemBuilder: (context, index) {
                final habit = habits[index];
                return _HabitRowItem(
                  habit: habit,
                  isDark: isDark,
                  onToggle: () => onToggle(habit.id),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _HabitRowItem extends StatelessWidget {
  final HabitItem habit;
  final bool isDark;
  final VoidCallback onToggle;

  const _HabitRowItem({
    required this.habit,
    required this.isDark,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: habit.isCompleted
                    ? (isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaPrimary)
                    : Colors.transparent,
                border: Border.all(
                  color: habit.isCompleted
                      ? (isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaPrimary)
                      : (isDark
                          ? MatchaColors.darkTextMuted
                          : MatchaColors.lightTextMuted),
                  width: 2,
                ),
              ),
              child: habit.isCompleted
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.title,
                    style: GoogleFonts.lexend(
                      fontSize: 14,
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
                  if (habit.targetDurationMinutes > 0)
                    Text(
                      '${habit.targetDurationMinutes} min target',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: isDark
                            ? MatchaColors.darkTextSecondary
                            : MatchaColors.lightTextSecondary,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
  }
}
