import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/student_profile.dart';
import '../../domain/validators/profile_validators.dart';

class EditProfileDialog extends StatefulWidget {
  final StudentProfile profile;
  final Function({
    required String name,
    required String rollNo,
    required String university,
    required String major,
    required String academicYear,
    required String semester,
    required String bio,
  }) onSave;

  const EditProfileDialog({
    super.key,
    required this.profile,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required StudentProfile profile,
    required Function({
      required String name,
      required String rollNo,
      required String university,
      required String major,
      required String academicYear,
      required String semester,
      required String bio,
    }) onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditProfileDialog(
        profile: profile,
        onSave: onSave,
      ),
    );
  }

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _rollNoCtrl;
  late TextEditingController _universityCtrl;
  late TextEditingController _majorCtrl;
  late TextEditingController _academicYearCtrl;
  late TextEditingController _semesterCtrl;
  late TextEditingController _bioCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _rollNoCtrl = TextEditingController(text: widget.profile.rollNo);
    _universityCtrl = TextEditingController(text: widget.profile.university);
    _majorCtrl = TextEditingController(text: widget.profile.major);
    _academicYearCtrl =
        TextEditingController(text: widget.profile.academicYear);
    _semesterCtrl = TextEditingController(text: widget.profile.semester);
    _bioCtrl = TextEditingController(text: widget.profile.bio);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _rollNoCtrl.dispose();
    _universityCtrl.dispose();
    _majorCtrl.dispose();
    _academicYearCtrl.dispose();
    _semesterCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSave(
        name: _nameCtrl.text,
        rollNo: _rollNoCtrl.text,
        university: _universityCtrl.text,
        major: _majorCtrl.text,
        academicYear: _academicYearCtrl.text,
        semester: _semesterCtrl.text,
        bio: _bioCtrl.text,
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

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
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
                  children: [
                    Text(
                      'Edit Student Profile',
                      style: GoogleFonts.lexend(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Name Field
                _buildField(
                  controller: _nameCtrl,
                  label: 'Full Name',
                  hint: 'e.g. Zain Ul Abedin',
                  icon: Icons.person_outline_rounded,
                  validator: ProfileValidators.validateName,
                  isDark: isDark,
                ),
                const SizedBox(height: 12),

                // Roll No Field
                _buildField(
                  controller: _rollNoCtrl,
                  label: 'Roll No / Student ID',
                  hint: 'e.g. PTUT-F21-BSE-042',
                  icon: Icons.badge_outlined,
                  validator: ProfileValidators.validateRollNo,
                  isDark: isDark,
                ),
                const SizedBox(height: 12),

                // University Field
                _buildField(
                  controller: _universityCtrl,
                  label: 'Institution / University',
                  hint: 'e.g. Punjab Tianjin University of Technology',
                  icon: Icons.account_balance_outlined,
                  validator: ProfileValidators.validateUniversity,
                  isDark: isDark,
                ),
                const SizedBox(height: 12),

                // Major Field
                _buildField(
                  controller: _majorCtrl,
                  label: 'Degree & Major',
                  hint: 'e.g. BS Software Engineering',
                  icon: Icons.school_outlined,
                  validator: ProfileValidators.validateMajor,
                  isDark: isDark,
                ),
                const SizedBox(height: 12),

                // Semester & Academic Year Row
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        controller: _semesterCtrl,
                        label: 'Semester',
                        hint: 'e.g. Semester 7',
                        icon: Icons.calendar_month_outlined,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField(
                        controller: _academicYearCtrl,
                        label: 'Academic Year',
                        hint: 'e.g. Senior Year',
                        icon: Icons.school_rounded,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Bio Field
                _buildField(
                  controller: _bioCtrl,
                  label: 'Student Bio & Focus Area',
                  hint: 'Brief statement or research goal',
                  icon: Icons.edit_note_rounded,
                  maxLines: 2,
                  validator: ProfileValidators.validateBio,
                  isDark: isDark,
                ),
                const SizedBox(height: 20),

                // Action Buttons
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
                    'Save Profile Changes',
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

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
    required bool isDark,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      style: GoogleFonts.lexend(
        fontSize: 14,
        color: isDark
            ? MatchaColors.darkTextPrimary
            : MatchaColors.lightTextPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.lexend(
          fontSize: 13,
          color: isDark
              ? MatchaColors.darkTextSecondary
              : MatchaColors.lightTextSecondary,
        ),
        hintText: hint,
        hintStyle: GoogleFonts.lexend(
          fontSize: 13,
          color: isDark
              ? MatchaColors.darkTextMuted
              : MatchaColors.lightTextMuted,
        ),
        prefixIcon: Icon(
          icon,
          size: 20,
          color: isDark
              ? MatchaColors.darkMatchaPrimary
              : MatchaColors.matchaDeep,
        ),
        filled: true,
        fillColor:
            isDark ? MatchaColors.cardSurface : MatchaColors.lightCard,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark
                ? MatchaColors.darkBorder
                : MatchaColors.lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark
                ? MatchaColors.darkBorder
                : MatchaColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark
                ? MatchaColors.darkMatchaPrimary
                : MatchaColors.matchaPrimary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
