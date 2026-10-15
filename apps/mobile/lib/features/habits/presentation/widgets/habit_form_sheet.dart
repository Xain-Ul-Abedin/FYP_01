import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../home/domain/entities/habit_item.dart';

class HabitFormSheet extends StatefulWidget {
  final HabitItem? initialHabit;
  final Function({
    required String title,
    required String category,
    required int durationMinutes,
  }) onSave;
  final VoidCallback? onDelete;

  const HabitFormSheet({
    super.key,
    this.initialHabit,
    required this.onSave,
    this.onDelete,
  });

  static Future<void> show(
    BuildContext context, {
    HabitItem? initialHabit,
    required Function({
      required String title,
      required String category,
      required int durationMinutes,
    }) onSave,
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => HabitFormSheet(
        initialHabit: initialHabit,
        onSave: onSave,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late String _selectedCategory;
  late int _selectedDuration;

  final List<String> _categories = [
    'Study',
    'Coding',
    'Assignment',
    'Revision',
    'Wellness',
    'Research',
  ];

  final List<int> _durations = [15, 25, 30, 45, 60, 90];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialHabit?.title ?? '');
    _selectedCategory = widget.initialHabit?.category ?? 'Study';
    _selectedDuration = widget.initialHabit?.targetDurationMinutes ?? 25;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSave(
        title: _titleCtrl.text.trim(),
        category: _selectedCategory,
        durationMinutes: _selectedDuration,
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final isEditing = widget.initialHabit != null;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: surfaceBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(60),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? MatchaColors.darkBorder
                          : MatchaColors.lightBorder,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEditing ? 'Edit Habit Sprint' : 'Create Habit Sprint',
                            style: GoogleFonts.lexend(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Set target duration and category for daily momentum',
                            style: GoogleFonts.lexend(
                              fontSize: 12.5,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (isEditing && widget.onDelete != null)
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            widget.onDelete!();
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: MatchaColors.alertDanger.withAlpha(25),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: MatchaColors.alertDanger,
                              size: 19,
                            ),
                          ),
                        ),
                      )
                    else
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
                              size: 18,
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                // Title Input
                TextFormField(
                  controller: _titleCtrl,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a habit title';
                    }
                    if (value.trim().length < 3) {
                      return 'Title must be at least 3 characters';
                    }
                    return null;
                  },
                  style: GoogleFonts.lexend(
                    fontSize: 14,
                    color: textPrimary,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Sprint Title',
                    hintText: 'e.g. Solve 3 LeetCode problems',
                    prefixIcon: Icon(
                      Icons.flag_rounded,
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaDeep,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: isDark
                        ? MatchaColors.cardSurface
                        : MatchaColors.lightCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Category Selector
                Text(
                  'Category',
                  style: GoogleFonts.lexend(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(
                        cat,
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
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
                          ? MatchaColors.cardSurface
                          : MatchaColors.lightCard,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedCategory = cat);
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Target Duration Selector
                Text(
                  'Target Sprint Duration (Minutes)',
                  style: GoogleFonts.lexend(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _durations.map((dur) {
                      final isSelected = _selectedDuration == dur;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: isSelected
                                ? (isDark ? MatchaColors.obsidian : Colors.white)
                                : (isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaDeep),
                          ),
                          label: Text(
                            '$dur min',
                            style: GoogleFonts.lexend(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? (isDark
                                      ? MatchaColors.obsidian
                                      : Colors.white)
                                  : textPrimary,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.pillDark,
                          backgroundColor: isDark
                              ? MatchaColors.cardSurface
                              : MatchaColors.lightCard,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedDuration = dur);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 22),

                // Submit Button
                ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.pillDark,
                    foregroundColor:
                        isDark ? MatchaColors.obsidian : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    isEditing ? 'Save Changes' : 'Create Sprint',
                    style: GoogleFonts.lexend(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
