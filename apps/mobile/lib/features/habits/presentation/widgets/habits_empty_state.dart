import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';

class HabitsEmptyState extends StatelessWidget {
  final String category;
  final String searchQuery;
  final bool isDark;
  final VoidCallback onAddNew;

  const HabitsEmptyState({
    super.key,
    required this.category,
    required this.searchQuery,
    required this.isDark,
    required this.onAddNew,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final cardBg =
        isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCard;
    final borderCol =
        isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final brandGreen =
        isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep;

    final isFiltered = category != 'All' || searchQuery.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: brandGreen.withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFiltered ? Icons.search_off_rounded : Icons.checklist_rounded,
              color: brandGreen,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isFiltered ? 'No Sprints Found' : 'No Active Habits Yet',
            style: GoogleFonts.lexend(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isFiltered
                ? 'No habits match "$category" ${searchQuery.isNotEmpty ? 'or "$searchQuery"' : ''}. Try adjusting your filter.'
                : 'Build your daily momentum by creating your first academic study or coding habit.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lexend(
              fontSize: 12.5,
              color: textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onAddNew,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(
              isFiltered ? 'Create Habit in $category' : 'Create First Habit',
              style: GoogleFonts.lexend(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark
                  ? MatchaColors.darkMatchaPrimary
                  : MatchaColors.pillDark,
              foregroundColor:
                  isDark ? MatchaColors.obsidian : Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
