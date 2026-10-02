import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../domain/entities/store_item.dart';

class StoreItemCard extends StatelessWidget {
  final StoreItem item;
  final VoidCallback onPurchase;
  final VoidCallback? onEquip;

  const StoreItemCard({
    super.key,
    required this.item,
    required this.onPurchase,
    this.onEquip,
  });

  IconData _getIconData(String iconType) {
    switch (iconType) {
      case 'shield':
        return Icons.shield_outlined;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'palette':
        return Icons.palette_outlined;
      case 'brush':
        return Icons.brush_outlined;
      case 'military_tech':
        return Icons.military_tech_outlined;
      case 'code':
        return Icons.code_rounded;
      case 'local_cafe':
        return Icons.local_cafe_outlined;
      default:
        return Icons.stars_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 30 : 8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Squircle
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.darkMatchaPrimary.withAlpha(30)
                      : MatchaColors.softMint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? MatchaColors.darkMatchaPrimary.withAlpha(50)
                        : MatchaColors.matchaPrimary.withAlpha(40),
                    width: 1,
                  ),
                ),
                child: Icon(
                  _getIconData(item.iconType),
                  color: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.matchaDeep,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),

              // Title and Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: GoogleFonts.lexend(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? MatchaColors.darkTextPrimary
                                  : MatchaColors.lightTextPrimary,
                            ),
                          ),
                        ),
                        // Sleek Info "i" Tooltip Button
                        InfoTooltipButton(
                          title: item.title,
                          description: item.description,
                          bulletPoints: item.perks,
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: isDark
                            ? MatchaColors.darkTextSecondary
                            : MatchaColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Bottom Action Row (Price / Status + Action CTA)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Price Tag or Status Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF24221A)
                      : const Color(0xFFFFF8E7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withAlpha(100),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.electric_bolt_rounded,
                      size: 14,
                      color: Color(0xFFD97706),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${item.sparksCost} Sparks',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFD97706),
                      ),
                    ),
                  ],
                ),
              ),

              // Action Button
              if (!item.isPurchased)
                ElevatedButton(
                  onPressed: onPurchase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaPrimary,
                    foregroundColor:
                        isDark ? MatchaColors.obsidian : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    minimumSize: const Size(80, 34),
                    elevation: 0,
                  ),
                  child: Text(
                    'Unlock',
                    style: GoogleFonts.lexend(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else if (item.category == 'Themes')
                OutlinedButton.icon(
                  onPressed: onEquip,
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    side: BorderSide(
                      color: item.isEquipped
                          ? (isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep)
                          : (isDark
                              ? MatchaColors.darkBorder
                              : MatchaColors.lightBorder),
                    ),
                  ),
                  icon: Icon(
                    item.isEquipped
                        ? Icons.check_circle_rounded
                        : Icons.palette_outlined,
                    size: 14,
                    color: item.isEquipped
                        ? (isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaDeep)
                        : (isDark
                            ? MatchaColors.darkTextSecondary
                            : MatchaColors.lightTextSecondary),
                  ),
                  label: Text(
                    item.isEquipped ? 'Active' : 'Equip',
                    style: GoogleFonts.lexend(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: item.isEquipped
                          ? (isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep)
                          : (isDark
                              ? MatchaColors.darkTextSecondary
                              : MatchaColors.lightTextSecondary),
                    ),
                  ),
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? MatchaColors.darkMatchaPrimary.withAlpha(30)
                        : MatchaColors.softMint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaDeep,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Unlocked',
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
