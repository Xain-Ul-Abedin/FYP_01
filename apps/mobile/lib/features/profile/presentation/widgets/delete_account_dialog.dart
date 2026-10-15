import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/validators/profile_validators.dart';

class DeleteAccountDialog extends StatefulWidget {
  final String studentEmail;
  final Future<bool> Function(String confirmationCode) onDeleteConfirmed;

  const DeleteAccountDialog({
    super.key,
    required this.studentEmail,
    required this.onDeleteConfirmed,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String studentEmail,
    required Future<bool> Function(String confirmationCode) onDeleteConfirmed,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeleteAccountDialog(
        studentEmail: studentEmail,
        onDeleteConfirmed: onDeleteConfirmed,
      ),
    );
  }

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isDeleting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleDelete() async {
    if (_isDeleting) return;

    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isDeleting = true;
        _errorMessage = null;
      });

      try {
        final success = await widget.onDeleteConfirmed(_confirmCtrl.text.trim());
        if (mounted) {
          if (success) {
            Navigator.of(context).pop(true);
          } else {
            setState(() {
              _isDeleting = false;
              _errorMessage = 'Account deletion could not be completed. Please check your connection and try again.';
            });
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isDeleting = false;
            _errorMessage = 'Unable to delete account right now: ${e.toString().replaceAll('Exception:', '').trim()}';
          });
        }
      }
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
    final textMuted =
        isDark ? MatchaColors.darkTextMuted : MatchaColors.lightTextMuted;

    return Dialog(
      backgroundColor: surfaceBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Celestial Danger Icon Orb
              Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF381919)
                        : const Color(0xFFFEE2E2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: MatchaColors.alertDanger.withAlpha(isDark ? 90 : 60),
                      width: 1.5,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.delete_forever_rounded,
                      color: MatchaColors.alertDanger,
                      size: 30,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Delete Student Account?',
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'This action permanently erases your student profile, login credentials, and academic data from Syncra. You will not be able to log back into this account.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontSize: 12.5,
                  height: 1.45,
                  color: textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // Summary of Erased Records
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.cardSurface
                      : const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF2E3530)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Column(
                  children: [
                    _buildErasedRow(
                      icon: Icons.badge_outlined,
                      label: 'Student profile & university verification',
                      color: textSecondary,
                    ),
                    const SizedBox(height: 8),
                    _buildErasedRow(
                      icon: Icons.bolt_rounded,
                      label: 'Active streaks, sparks balance & study records',
                      color: textSecondary,
                    ),
                    const SizedBox(height: 8),
                    _buildErasedRow(
                      icon: Icons.task_alt_rounded,
                      label: 'Habits, timetable tasks & documents',
                      color: textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Confirmation Prompt
              Text(
                'To confirm deletion, type DELETE below:',
                style: GoogleFonts.lexend(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              TextFormField(
                controller: _confirmCtrl,
                enabled: !_isDeleting,
                validator: (val) =>
                    ProfileValidators.validateAccountDeletionConfirmation(
                  val,
                  widget.studentEmail,
                ),
                style: GoogleFonts.lexend(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Type DELETE',
                  hintStyle: GoogleFonts.lexend(
                    fontSize: 13,
                    color: textMuted,
                  ),
                  prefixIcon: const Icon(
                    Icons.shield_outlined,
                    size: 18,
                    color: MatchaColors.alertDanger,
                  ),
                  filled: true,
                  fillColor: isDark
                      ? MatchaColors.cardSurface
                      : const Color(0xFFF3F4F6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF2E3530)
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF2E3530)
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: MatchaColors.alertDanger,
                      width: 1.5,
                    ),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),

              // Error Banner (if any)
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF381919)
                        : const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: MatchaColors.alertDanger.withAlpha(80),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 16,
                        color: MatchaColors.alertDanger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: GoogleFonts.lexend(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? const Color(0xFFFCA5A5)
                                : MatchaColors.alertDanger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 22),

              // Celestial Material You 50% Radius Capsule Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isDeleting
                          ? null
                          : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close_rounded, size: 17),
                      label: Text(
                        'Cancel',
                        style: GoogleFonts.lexend(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF3E4742)
                              : const Color(0xFFD1D5DB),
                        ),
                        foregroundColor: textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isDeleting ? null : _handleDelete,
                      style: ElevatedButton.styleFrom(
                        shape: const StadiumBorder(),
                        backgroundColor: MatchaColors.alertDanger,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            MatchaColors.alertDanger.withAlpha(160),
                        disabledForegroundColor: Colors.white.withAlpha(180),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                      ),
                      child: _isDeleting
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Deleting...',
                                  style: GoogleFonts.lexend(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.delete_forever_rounded,
                                  size: 17,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Delete Forever',
                                  style: GoogleFonts.lexend(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErasedRow({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 15, color: MatchaColors.alertDanger),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.lexend(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
