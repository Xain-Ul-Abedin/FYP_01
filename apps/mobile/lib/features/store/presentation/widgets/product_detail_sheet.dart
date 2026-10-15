import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../domain/entities/store_item.dart';
import '../providers/store_provider.dart';
import 'payment_gateway_sheet.dart';

class ProductDetailSheet extends ConsumerWidget {
  final StoreItem item;

  const ProductDetailSheet({
    super.key,
    required this.item,
  });

  static Future<void> show(BuildContext context, StoreItem item) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductDetailSheet(item: item),
    );
  }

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
  Widget build(BuildContext context, WidgetRef ref) {
    final storeState = ref.watch(storeControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final brandGreen = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary;
    final borderColor = isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;

    final isSaved = storeState.wishlistedItemIds.contains(item.id) || item.isSaved;
    final isPurchased = storeState.items.firstWhere((i) => i.id == item.id, orElse: () => item).isPurchased;
    final hasEnoughSparks = storeState.sparksBalance >= item.sparksCost;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Header with Category Pill & Close
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: brandGreen.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.category.toUpperCase(),
                    style: GoogleFonts.lexend(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  color: textSecondary,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Scrollable Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Icon Container
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF161C18) : const Color(0xFFF3F7EE),
                        shape: BoxShape.circle,
                        border: Border.all(color: brandGreen.withOpacity(0.4), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: brandGreen.withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        _getIconData(item.iconType),
                        size: 38,
                        color: brandGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title & Subtitle
                  Center(
                    child: Text(
                      item.title,
                      textAlign: TextAlign.center,
                      style: AppTypography.bubbleHeading(
                        fontSize: 22,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      item.subtitle,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lexend(
                        fontSize: 13,
                        color: textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Price Bar
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1B231D) : const Color(0xFFE8F2D8),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: brandGreen.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.bolt_rounded, size: 20, color: Color(0xFFF59E0B)),
                            const SizedBox(width: 6),
                            Text(
                              '${item.sparksCost} Sparks',
                              style: GoogleFonts.lexend(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFF59E0B),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '\$${item.usdPrice.toStringAsFixed(2)} USD',
                            style: GoogleFonts.lexend(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  Text(
                    'Product Overview',
                    style: GoogleFonts.lexend(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    style: GoogleFonts.lexend(
                      fontSize: 13,
                      height: 1.5,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Perks & Guarantees
                  if (item.perks.isNotEmpty) ...[
                    Text(
                      'Perks & Guaranteed Privileges',
                      style: GoogleFonts.lexend(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...item.perks.map((perk) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.check_circle_rounded, size: 16, color: brandGreen),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  perk,
                                  style: GoogleFonts.lexend(
                                    fontSize: 12.5,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),

          // Bottom Action Buttons (Save Wishlist & Buy)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF131715) : Colors.white,
              border: Border(top: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: [
                // Save / Wishlist Button
                IconButton.filledTonal(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    ref.read(storeControllerProvider.notifier).toggleWishlist(item.id);
                  },
                  icon: Icon(
                    isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                    color: isSaved ? brandGreen : textSecondary,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: isDark ? const Color(0xFF1F2922) : const Color(0xFFF1F5F9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.all(14),
                  ),
                ),
                const SizedBox(width: 12),

                // Buy / Unlock Action
                Expanded(
                  child: isPurchased
                      ? Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: brandGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: brandGreen),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle_rounded, color: brandGreen, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                'Unlocked in Vault',
                                style: GoogleFonts.lexend(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: brandGreen,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ElevatedButton(
                          onPressed: () async {
                            HapticFeedback.mediumImpact();
                            if (hasEnoughSparks) {
                              final success = ref.read(storeControllerProvider.notifier).purchaseItem(item.id);
                              if (success) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Successfully unlocked ${item.title}!'),
                                    backgroundColor: brandGreen,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } else {
                              final result = await PaymentGatewaySheet.show(
                                context,
                                productName: item.title,
                                productType: 'store_item',
                                sparksAmount: item.sparksCost,
                                priceUsd: item.usdPrice,
                              );
                              if (result == true) {
                                ref.read(storeControllerProvider.notifier).creditSparks(item.sparksCost);
                                ref.read(storeControllerProvider.notifier).purchaseItem(item.id);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandGreen,
                            foregroundColor: const Color(0xFF151C16),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(hasEnoughSparks ? Icons.bolt_rounded : Icons.shopping_bag_outlined, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                hasEnoughSparks
                                    ? 'Unlock with ${item.sparksCost} Sparks'
                                    : 'Buy for \$${item.usdPrice.toStringAsFixed(2)}',
                                style: GoogleFonts.lexend(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
