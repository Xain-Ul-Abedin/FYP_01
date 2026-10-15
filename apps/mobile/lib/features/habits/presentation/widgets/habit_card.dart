import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../home/domain/entities/habit_item.dart';
import 'delete_confirmation_modal.dart';

class HabitCard extends StatelessWidget {
  final HabitItem habit;
  final bool isDark;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final Future<bool> Function() onDelete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.isDark,
    required this.onToggle,
    required this.onTap,
    this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final borderCol =
        isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final activeGreen =
        isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary;

    return Dismissible(
      key: Key('habit_${habit.id}'),
      direction: DismissDirection.horizontal,
      // Swipe Right (startToEnd): Delete Action
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.delete_sweep_rounded,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Delete Sprint',
              style: GoogleFonts.lexend(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      // Swipe Left (endToStart): Edit Action
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Edit Sprint',
              style: GoogleFonts.lexend(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.edit_note_rounded,
              color: Colors.white,
              size: 24,
            ),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          // Left swipe triggers edit
          if (onEdit != null) {
            onEdit!();
          } else {
            onTap();
          }
          return false;
        } else if (direction == DismissDirection.startToEnd) {
          // Right swipe triggers delete confirmation
          final confirmed = await DeleteConfirmationModal.show(
            context,
            habitTitle: habit.title,
            onConfirmDelete: () async {
              await onDelete();
            },
          );
          return confirmed == true;
        }
        return false;
      },
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: habit.isCompleted
                  ? activeGreen.withAlpha(80)
                  : borderCol,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 25 : 6),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Checkmark Circle Toggle
              GestureDetector(
                onTap: onToggle,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: habit.isCompleted
                        ? activeGreen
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
              const SizedBox(width: 14),

              // Title & Meta Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.title,
                      style: GoogleFonts.lexend(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        decoration: habit.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: habit.isCompleted
                            ? (isDark
                                ? MatchaColors.darkTextMuted
                                : MatchaColors.lightTextMuted)
                            : textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          size: 14,
                          color: Color(0xFFFF7A00),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${habit.streakCount}d streak',
                          style: GoogleFonts.lexend(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: textSecondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.timer_outlined,
                          size: 13,
                          color: isDark
                              ? MatchaColors.darkTextMuted
                              : MatchaColors.lightTextMuted,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${habit.targetDurationMinutes}m',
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

              // Category Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
      ),
    );
  }
}
