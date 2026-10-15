import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../habits/presentation/widgets/delete_confirmation_modal.dart';
import '../../domain/entities/habit_item.dart';

class HabitListCard extends StatelessWidget {
  final List<HabitItem> habits;
  final Function(String habitId) onToggle;
  final VoidCallback onAddNew;
  final Function(HabitItem habit)? onEdit;
  final Function(HabitItem habit)? onDelete;
  final Function(HabitItem habit)? onTap;

  const HabitListCard({
    super.key,
    required this.habits,
    required this.onToggle,
    required this.onAddNew,
    this.onEdit,
    this.onDelete,
    this.onTap,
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
                        totalCount > 0
                            ? '$completedCount of $totalCount completed today'
                            : 'Zero active sprints scheduled',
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
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onAddNew();
                },
                tooltip: 'Add new sprint',
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (habits.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF222B25) : MatchaColors.softMint,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                        ),
                      ),
                      child: Icon(
                        Icons.checklist_rounded,
                        size: 26,
                        color: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Start Your Daily Momentum',
                      style: GoogleFonts.lexend(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Add your first academic or wellness habit sprint to build consistency.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        onAddNew();
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add First Habit Sprint'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaPrimary,
                        foregroundColor: const Color(0xFF131715),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.swipe_rounded,
                    size: 13,
                    color: isDark ? MatchaColors.darkTextMuted : MatchaColors.lightTextMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Swipe right to delete • Swipe left to edit',
                    style: GoogleFonts.lexend(
                      fontSize: 10.5,
                      color: isDark ? MatchaColors.darkTextMuted : MatchaColors.lightTextMuted,
                    ),
                  ),
                ],
              ),
            ),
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
                return Dismissible(
                  key: Key('home_habit_${habit.id}'),
                  direction: DismissDirection.horizontal,
                  // Swipe Right (startToEnd): Delete
                  background: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 16),
                    decoration: BoxDecoration(
                      color: MatchaColors.alertDanger,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.delete_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          'Delete',
                          style: GoogleFonts.lexend(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Swipe Left (endToStart): Edit
                  secondaryBackground: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Edit',
                          style: GoogleFonts.lexend(
                            color: isDark ? MatchaColors.obsidian : Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.edit_note_rounded,
                          color: isDark ? MatchaColors.obsidian : Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.endToStart) {
                      // Edit trigger
                      if (onEdit != null) {
                        onEdit!(habit);
                      }
                      return false; // Don't dismiss row on edit
                    } else if (direction == DismissDirection.startToEnd) {
                      // Delete confirmation
                      bool shouldDelete = false;
                      await DeleteConfirmationModal.show(
                        context,
                        habitTitle: habit.title,
                        onConfirmDelete: () {
                          shouldDelete = true;
                        },
                      );
                      if (shouldDelete && onDelete != null) {
                        onDelete!(habit);
                      }
                      return shouldDelete;
                    }
                    return false;
                  },
                  child: _HabitRowItem(
                    habit: habit,
                    isDark: isDark,
                    onToggle: () {
                      HapticFeedback.selectionClick();
                      onToggle(habit.id);
                    },
                    onTap: () {
                      if (onTap != null) {
                        onTap!(habit);
                      } else if (onEdit != null) {
                        onEdit!(habit);
                      } else {
                        onToggle(habit.id);
                      }
                    },
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _HabitRowItem extends StatelessWidget {
  final HabitItem habit;
  final bool isDark;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const _HabitRowItem({
    required this.habit,
    required this.isDark,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            GestureDetector(
              onTap: onToggle,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: AnimatedContainer(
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
              ),
            ),
            const SizedBox(width: 10),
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
