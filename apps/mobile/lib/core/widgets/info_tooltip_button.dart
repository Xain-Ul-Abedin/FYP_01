import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/colors.dart';

class InfoTooltipButton extends StatelessWidget {
  final String title;
  final String description;
  final List<String>? bulletPoints;
  final double size;
  final Color? color;
  final EdgeInsetsGeometry padding;

  const InfoTooltipButton({
    super.key,
    required this.title,
    required this.description,
    this.bulletPoints,
    this.size = 18,
    this.color,
    this.padding = const EdgeInsets.all(4),
  });

  void _showInfoSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              decoration: BoxDecoration(
                color: isDark
                    ? MatchaColors.surfaceCharcoal.withAlpha(245)
                    : Colors.white.withAlpha(245),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(
                  color: isDark
                      ? MatchaColors.darkBorder
                      : MatchaColors.lightBorder,
                  width: 1.2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark
                            ? MatchaColors.darkBorder
                            : MatchaColors.lightBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                              : MatchaColors.softMint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.lexend(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? MatchaColors.darkTextPrimary
                                : MatchaColors.lightTextPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    description,
                    style: GoogleFonts.lexend(
                      fontSize: 13,
                      height: 1.45,
                      color: isDark
                          ? MatchaColors.darkTextSecondary
                          : MatchaColors.lightTextSecondary,
                    ),
                  ),
                  if (bulletPoints != null && bulletPoints!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ...bulletPoints!.map(
                      (point) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaPrimary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                point,
                                style: GoogleFonts.lexend(
                                  fontSize: 12.5,
                                  color: isDark
                                      ? MatchaColors.darkTextPrimary
                                      : MatchaColors.lightTextPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaPrimary,
                      foregroundColor:
                          isDark ? MatchaColors.obsidian : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Understood',
                      style: GoogleFonts.lexend(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor = isDark
        ? MatchaColors.darkTextMuted
        : MatchaColors.lightTextMuted;

    return Tooltip(
      message: title,
      child: InkWell(
        onTap: () => _showInfoSheet(context),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: padding,
          child: Icon(
            Icons.info_outline_rounded,
            size: size,
            color: color ?? defaultColor,
          ),
        ),
      ),
    );
  }
}
