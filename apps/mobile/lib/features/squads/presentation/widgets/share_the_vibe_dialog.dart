import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';

class ShareTheVibeDialog extends StatelessWidget {
  const ShareTheVibeDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => const ShareTheVibeDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(36),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 80 : 25),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Close Button Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: 20,
                  color: MatchaColors.sakuraBlush.withAlpha(140),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isDark
                          ? MatchaColors.cardSurface
                          : const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Whimsical Mascot Art Area (Matching Image 2 Style)
            Container(
              height: 140,
              decoration: BoxDecoration(
                color: isDark
                    ? MatchaColors.cardSurface
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Black Cloud Mascot
                    _buildCloudMascot(
                      color: const Color(0xFF1B1D24),
                      faceColor: Colors.white,
                      isLeft: true,
                    ),
                    const SizedBox(width: 18),
                    // Golden Yellow Sun Mascot
                    _buildCloudMascot(
                      color: const Color(0xFFFFCC00),
                      faceColor: const Color(0xFF1B1D24),
                      isLeft: false,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Bubble Title (Image 2 style)
            Text(
              'Share the vibe',
              textAlign: TextAlign.center,
              style: AppTypography.bubbleHeading(
                fontSize: 28,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),

            // Subtitle
            Text(
              "It's much more fun with friends. Invite them to join your Syncra study squad today.",
              textAlign: TextAlign.center,
              style: AppTypography.lexendText(
                fontSize: 13,
                color: textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),

            // Overlapping Friend Avatars Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildFriendAvatar(const Color(0xFFE0E7FF), Icons.face_rounded, const Color(0xFF6366F1)),
                const SizedBox(width: 10),
                _buildFriendAvatar(const Color(0xFFFCE7F3), Icons.face_3_rounded, const Color(0xFFEC4899)),
                const SizedBox(width: 10),
                _buildFriendAvatar(const Color(0xFFDCFCE7), Icons.face_4_rounded, const Color(0xFF22C55E)),
                const SizedBox(width: 10),
                _buildFriendAvatar(const Color(0xFFFEF3C7), Icons.face_6_rounded, const Color(0xFFF59E0B)),
              ],
            ),
            const SizedBox(height: 28),

            // Full-Width Black Pill CTA Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Squad invitation link copied to clipboard!',
                        style: GoogleFonts.lexend(),
                      ),
                      backgroundColor: MatchaColors.royalIris,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? MatchaColors.royalIris
                      : const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  '+ Invite friends',
                  style: AppTypography.lexendText(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCloudMascot({
    required Color color,
    required Color faceColor,
    required bool isLeft,
  }) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(60),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 4.5,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: faceColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 4.5,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: faceColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              width: 12,
              height: 3,
              decoration: BoxDecoration(
                color: faceColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendAvatar(Color bg, IconData icon, Color iconColor) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, size: 22, color: iconColor),
    );
  }
}
