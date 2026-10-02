import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../home/domain/entities/habit_item.dart';

class HabitEditDialog extends StatefulWidget {
  final HabitItem habit;
  final Function(String title, String category, int duration) onSave;
  final VoidCallback onDelete;

  const HabitEditDialog({
    super.key,
    required this.habit,
    required this.onSave,
    required this.onDelete,
  });

  static Future<void> show(
    BuildContext context, {
    required HabitItem habit,
    required Function(String title, String category, int duration) onSave,
    required VoidCallback onDelete,
  }) {
    return showDialog(
      context: context,
      builder: (context) => HabitEditDialog(
        habit: habit,
        onSave: onSave,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<HabitEditDialog> createState() => _HabitEditDialogState();
}

class _HabitEditDialogState extends State<HabitEditDialog> {
  late TextEditingController _titleController;
  late String _selectedCategory;
  late int _selectedDuration;

  final List<String> _categories = [
    'Study',
    'Revision',
    'Assignment',
    'Coding',
    'Wellness',
  ];

  final List<int> _durations = [15, 25, 45, 60, 90];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.habit.title);
    _selectedCategory = widget.habit.category;
    _selectedDuration = widget.habit.targetDurationMinutes > 0 ? widget.habit.targetDurationMinutes : 25;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    widget.onSave(title, _selectedCategory, _selectedDuration);
    Navigator.of(context).pop();
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Focus Sprint?', style: GoogleFonts.lexend(fontWeight: FontWeight.w700)),
        content: Text(
          'Are you sure you want to remove "${widget.habit.title}" from your daily sprints?',
          style: GoogleFonts.lexend(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: MatchaColors.alertDanger),
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
              widget.onDelete();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Edit Focus Sprint',
            style: GoogleFonts.lexend(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: MatchaColors.alertDanger),
            onPressed: _confirmDelete,
            tooltip: 'Delete Sprint',
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sprint Title',
              style: GoogleFonts.lexend(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              style: GoogleFonts.lexend(fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Enter sprint title',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Category',
              style: GoogleFonts.lexend(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _categories.map((c) {
                final isSelected = _selectedCategory == c;
                return ChoiceChip(
                  label: Text(c, style: GoogleFonts.lexend(fontSize: 11)),
                  selected: isSelected,
                  selectedColor: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.pillDark,
                  onSelected: (val) {
                    if (val) setState(() => _selectedCategory = c);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Target Duration',
              style: GoogleFonts.lexend(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: _durations.map((d) {
                final isSelected = _selectedDuration == d;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('${d}m', style: GoogleFonts.lexend(fontSize: 11)),
                    selected: isSelected,
                    selectedColor: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep,
                    onSelected: (val) {
                      if (val) setState(() => _selectedDuration = d);
                    },
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _handleSave,
          child: const Text('Save Changes'),
        ),
      ],
    );
  }
}
