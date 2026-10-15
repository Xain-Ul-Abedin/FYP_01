import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';

class HabitsEmptyState extends StatelessWidget {
  final String category;
  final String searchQuery;
  final bool isDark;
  final VoidCallback onAddNew;
  final Function(String title, String category, int duration)? onAddTemplate;

  const HabitsEmptyState({
    super.key,
    required this.category,
    required this.searchQuery,
    required this.isDark,
    required this.onAddNew,
    this.onAddTemplate,
  });

  static const List<Map<String, dynamic>> starterTemplates = [
    {
      'title': 'Algorithms Problem Set',
      'category': 'Academic',
      'duration': 45,
      'icon': Icons.code_rounded,
    },
    {
      'title': 'Hydration Goal (2.5L)',
      'category': 'Health',
      'duration': 15,
      'icon': Icons.water_drop_rounded,
    },
    {
      'title': 'Deep Work Study Session',
      'category': 'Focus',
      'duration': 50,
      'icon': Icons.timer_rounded,
    },
    {
      'title': 'Evening Reflection Notes',
      'category': 'Mindfulness',
      'duration': 20,
      'icon': Icons.edit_note_rounded,
    },
  ];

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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: brandGreen.withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFiltered ? Icons.search_off_rounded : Icons.checklist_rounded,
              color: brandGreen,
              size: 30,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isFiltered ? 'No Sprints Found' : 'Zero Active Habits',
            style: GoogleFonts.lexend(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isFiltered
                ? 'No habits match "$category" ${searchQuery.isNotEmpty ? 'or "$searchQuery"' : ''}.'
                : 'Start your daily streak by selecting a starter template or creating a custom habit.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lexend(
              fontSize: 12,
              color: textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          if (!isFiltered && onAddTemplate != null) ...[
            Text(
              '1-TAP STARTER TEMPLATES',
              style: GoogleFonts.lexend(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: brandGreen,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: starterTemplates.map((t) {
                return ActionChip(
                  avatar: Icon(t['icon'] as IconData, size: 14, color: brandGreen),
                  label: Text(
                    '+ ${t['title']} (${t['duration']}m)',
                    style: GoogleFonts.lexend(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  backgroundColor: isDark ? const Color(0xFF1B231D) : const Color(0xFFE8F2D8),
                  side: BorderSide(
                    color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onPressed: () => onAddTemplate?.call(
                    t['title'] as String,
                    t['category'] as String,
                    t['duration'] as int,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],

          ElevatedButton.icon(
            onPressed: onAddNew,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(
              isFiltered ? 'Create Habit in $category' : 'Create Custom Habit',
              style: GoogleFonts.lexend(
                fontSize: 13,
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
