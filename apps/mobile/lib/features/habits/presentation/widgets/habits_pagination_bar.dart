import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/paged_habits.dart';

class HabitsPaginationBar extends StatelessWidget {
  final PagedHabits pagedHabits;
  final bool isDark;
  final Function(int targetPage) onPageSelected;

  const HabitsPaginationBar({
    super.key,
    required this.pagedHabits,
    required this.isDark,
    required this.onPageSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (pagedHabits.totalPages <= 1 && pagedHabits.totalCount <= 5) {
      return const SizedBox.shrink();
    }

    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final containerBg =
        isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCard;
    final borderCol =
        isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final brandGreen =
        isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep;

    final startItem =
        ((pagedHabits.currentPage - 1) * 5 + 1).clamp(1, pagedHabits.totalCount);
    final endItem =
        (startItem + pagedHabits.items.length - 1).clamp(0, pagedHabits.totalCount);

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderCol),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Page Button
          IconButton(
            onPressed: pagedHabits.hasPrevPage
                ? () => onPageSelected(pagedHabits.currentPage - 1)
                : null,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
            color: pagedHabits.hasPrevPage ? brandGreen : textSecondary.withAlpha(80),
            tooltip: 'Previous Page',
          ),

          // Page indicator & item range
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Page ${pagedHabits.currentPage} of ${pagedHabits.totalPages}',
                style: GoogleFonts.lexend(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Showing $startItem-$endItem of ${pagedHabits.totalCount} sprints',
                style: GoogleFonts.lexend(
                  fontSize: 11,
                  color: textSecondary,
                ),
              ),
            ],
          ),

          // Next Page Button
          IconButton(
            onPressed: pagedHabits.hasNextPage
                ? () => onPageSelected(pagedHabits.currentPage + 1)
                : null,
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            color: pagedHabits.hasNextPage ? brandGreen : textSecondary.withAlpha(80),
            tooltip: 'Next Page',
          ),
        ],
      ),
    );
  }
}
