import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';

class QuickActionModal extends StatefulWidget {
  final Function(String title, String category, int durationMinutes) onAddHabit;

  const QuickActionModal({
    super.key,
    required this.onAddHabit,
  });

  static Future<void> show(
    BuildContext context, {
    required Function(String title, String category, int durationMinutes) onAddHabit,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QuickActionModal(onAddHabit: onAddHabit),
    );
  }

  @override
  State<QuickActionModal> createState() => _QuickActionModalState();
}

class _QuickActionModalState extends State<QuickActionModal> {
  final _titleController = TextEditingController();
  String _selectedCategory = 'Study';
  int _selectedDuration = 25;

  final List<String> _categories = [
    'Study',
    'Revision',
    'Assignment',
    'Coding',
    'Wellness',
  ];

  final List<int> _durations = [15, 25, 45, 60, 90];

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a sprint or habit title'),
          backgroundColor: MatchaColors.alertDanger,
        ),
      );
      return;
    }
    widget.onAddHabit(title, _selectedCategory, _selectedDuration);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1,
        ),
      ),
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.darkBorder
                      : MatchaColors.lightBorder,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Academic Action',
                        style: GoogleFonts.lexend(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? MatchaColors.darkTextPrimary
                              : MatchaColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Schedule a focus sprint or log active progress',
                        style: GoogleFonts.lexend(
                          fontSize: 12.5,
                          color: isDark
                              ? MatchaColors.darkTextSecondary
                              : MatchaColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF222B25)
                            : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? MatchaColors.darkBorder
                              : MatchaColors.lightBorder,
                        ),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: isDark
                            ? MatchaColors.darkTextSecondary
                            : MatchaColors.lightTextSecondary,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Sprint Name',
              style: GoogleFonts.lexend(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? MatchaColors.darkTextPrimary
                    : MatchaColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              autofocus: false,
              style: GoogleFonts.lexend(
                fontSize: 14,
                color: isDark
                    ? MatchaColors.darkTextPrimary
                    : MatchaColors.lightTextPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'e.g. Solve Data Structures Assignment #3',
                prefixIcon: Icon(
                  Icons.edit_note_rounded,
                  color: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.matchaPrimary,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Category',
              style: GoogleFonts.lexend(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? MatchaColors.darkTextPrimary
                    : MatchaColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(
                    category,
                    style: GoogleFonts.lexend(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? (isDark ? MatchaColors.obsidian : Colors.white)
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
                      ? MatchaColors.cardSurfaceLight
                      : MatchaColors.lightBgSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
                      setState(() => _selectedCategory = category);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Text(
              'Target Duration',
              style: GoogleFonts.lexend(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? MatchaColors.darkTextPrimary
                    : MatchaColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: _durations.map((duration) {
                final isSelected = _selectedDuration == duration;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => setState(() => _selectedDuration = duration),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaDeep)
                            : (isDark
                                ? MatchaColors.cardSurfaceLight
                                : MatchaColors.lightBgSurface),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : (isDark
                                  ? MatchaColors.darkBorder
                                  : MatchaColors.lightBorder),
                        ),
                      ),
                      child: Text(
                        '${duration}m',
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? (isDark ? MatchaColors.obsidian : Colors.white)
                              : (isDark
                                  ? MatchaColors.darkTextSecondary
                                  : MatchaColors.lightTextSecondary),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.pillDark,
                  foregroundColor:
                      isDark ? MatchaColors.obsidian : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Add Focus Sprint',
                  style: GoogleFonts.lexend(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
