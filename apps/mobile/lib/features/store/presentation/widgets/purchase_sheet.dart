import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/store_item.dart';

class PurchaseConfirmationSheet extends StatelessWidget {
  final StoreItem item;
  final int currentBalance;
  final VoidCallback onConfirm;

  const PurchaseConfirmationSheet({
    super.key,
    required this.item,
    required this.currentBalance,
    required this.onConfirm,
  });

  static Future<bool?> show(
    BuildContext context, {
    required StoreItem item,
    required int currentBalance,
    required VoidCallback onConfirm,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => PurchaseConfirmationSheet(
        item: item,
        currentBalance: currentBalance,
        onConfirm: onConfirm,
      ),
    );
  }

  String? _getImageAsset(String iconType) {
    switch (iconType) {
      case 'shield':
        return 'assets/elements/shield_booster.png';
      case 'bolt':
        return 'assets/elements/elixir_potion.png';
      case 'military_tech':
        return 'assets/elements/honor_crest.png';
      case 'code':
        return 'assets/elements/code_crest.png';
      case 'local_cafe':
        return 'assets/elements/cafe_voucher.png';
      case 'palette':
        return 'assets/elements/theme_sage.png';
      case 'brush':
        return 'assets/elements/theme_sakura.png';
      default:
        return null;
    }
  }

  Widget _buildItemVisual(String iconType, bool isDark) {
    final assetPath = _getImageAsset(iconType);
    if (assetPath != null) {
      return Image.asset(
        assetPath,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Icon(
          _getIconData(iconType),
          color: isDark
              ? MatchaColors.darkMatchaPrimary
              : MatchaColors.matchaDeep,
          size: 28,
        ),
      );
    }

    return Icon(
      _getIconData(iconType),
      color: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep,
      size: 28,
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
      default:
        return Icons.stars_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canAfford = currentBalance >= item.sparksCost;
    final remainingBalance = currentBalance - item.sparksCost;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          decoration: BoxDecoration(
            color: isDark
                ? MatchaColors.surfaceCharcoal.withAlpha(245)
                : Colors.white.withAlpha(245),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(32)),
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
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Item Icon & Title
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isDark
                            ? MatchaColors.darkMatchaPrimary.withAlpha(35)
                            : MatchaColors.softMint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: _buildItemVisual(item.iconType, isDark),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: GoogleFonts.lexend(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? MatchaColors.darkTextPrimary
                                : MatchaColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          style: GoogleFonts.lexend(
                            fontSize: 13,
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
              const SizedBox(height: 16),

              // Description
              Text(
                item.description,
                style: GoogleFonts.lexend(
                  fontSize: 13,
                  height: 1.45,
                  color: isDark
                      ? MatchaColors.darkTextSecondary
                      : MatchaColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 14),

              // Cost Calculation Bento Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.obsidian.withAlpha(150)
                      : MatchaColors.lightBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder,
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Current Balance',
                          style: GoogleFonts.lexend(
                            fontSize: 13,
                            color: isDark
                                ? MatchaColors.darkTextSecondary
                                : MatchaColors.lightTextSecondary,
                          ),
                        ),
                        Text(
                          '$currentBalance Sparks',
                          style: GoogleFonts.lexend(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? MatchaColors.darkTextPrimary
                                : MatchaColors.lightTextPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Item Cost',
                          style: GoogleFonts.lexend(
                            fontSize: 13,
                            color: isDark
                                ? MatchaColors.darkTextSecondary
                                : MatchaColors.lightTextSecondary,
                          ),
                        ),
                        Text(
                          '-${item.sparksCost} Sparks',
                          style: GoogleFonts.lexend(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFD97706),
                          ),
                        ),
                      ],
                    ),
                    Divider(
                      height: 20,
                      color: isDark
                          ? MatchaColors.darkBorder
                          : MatchaColors.lightBorder,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Remaining Balance',
                          style: GoogleFonts.lexend(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? MatchaColors.darkTextPrimary
                                : MatchaColors.lightTextPrimary,
                          ),
                        ),
                        Text(
                          '$remainingBalance Sparks',
                          style: GoogleFonts.lexend(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: canAfford
                                ? (isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaDeep)
                                : const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                          color: isDark
                              ? MatchaColors.darkBorder
                              : MatchaColors.lightBorder,
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.lexend(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: isDark
                              ? MatchaColors.darkTextPrimary
                              : MatchaColors.lightTextPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: canAfford
                          ? () {
                              Navigator.of(context).pop(true);
                              onConfirm();
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaPrimary,
                        foregroundColor:
                            isDark ? MatchaColors.obsidian : Colors.white,
                        disabledBackgroundColor: isDark
                            ? Colors.white12
                            : Colors.black12,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        canAfford ? 'Confirm Unlock' : 'Need More Sparks',
                        style: GoogleFonts.lexend(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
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
}
