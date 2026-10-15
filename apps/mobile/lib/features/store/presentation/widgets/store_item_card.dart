import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/store_item.dart';
import 'product_detail_sheet.dart';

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
      case 'headset':
        return Icons.headphones_rounded;
      default:
        return Icons.stars_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final brandGreen = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary;
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderColor = isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        ProductDetailSheet.show(context, item);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: item.isPurchased ? brandGreen.withOpacity(0.5) : borderColor,
            width: item.isPurchased ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 30 : 8),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Graphic Image / Icon Squircle
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: isDark
                        ? brandGreen.withOpacity(0.18)
                        : MatchaColors.softMint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: brandGreen.withOpacity(0.4),
                      width: 1.2,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      _getIconData(item.iconType),
                      color: isDark ? brandGreen : MatchaColors.matchaDeep,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Title, Category & Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.lexend(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1F2922) : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.category,
                              style: GoogleFonts.lexend(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Bottom Action Row (Price & Action Pill)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Price Tag
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF24221A) : const Color(0xFFFFF8E7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFF59E0B).withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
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
                    const SizedBox(width: 8),
                    Text(
                      '\$${item.usdPrice.toStringAsFixed(2)}',
                      style: GoogleFonts.lexend(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),

                // Card Tap Indicator / Quick Unlock
                if (!item.isPurchased)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: brandGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View & Buy',
                          style: GoogleFonts.lexend(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF151C16),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 10, color: Color(0xFF151C16)),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: brandGreen.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded, size: 13, color: brandGreen),
                        const SizedBox(width: 4),
                        Text(
                          'Unlocked',
                          style: GoogleFonts.lexend(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: brandGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
