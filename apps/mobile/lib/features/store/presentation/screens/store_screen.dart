import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../../../core/widgets/syncra_top_bar.dart';
import '../../../avatar/presentation/providers/avatar_provider.dart';
import '../../../avatar/presentation/widgets/avatar_customizer_sheet.dart';
import '../../../avatar/presentation/widgets/student_avatar_widget.dart';
import '../../domain/entities/store_item.dart';
import '../providers/store_provider.dart';
import '../widgets/purchase_sheet.dart';
import '../widgets/store_item_card.dart';

class StoreScreen extends ConsumerWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final storeState = ref.watch(storeControllerProvider);
    final storeNotifier = ref.read(storeControllerProvider.notifier);
    final avatarState = ref.watch(avatarControllerProvider);

    final categories = ['All', 'Boosters', 'Themes', 'Badges', 'Perks'];

    return Scaffold(
      backgroundColor: isDark ? MatchaColors.obsidian : MatchaColors.lightBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 0. Unified Global Top Bar
              const SyncraTopBar(
                customTitle: 'Sparks Store',
                customSubtitle: 'Rewards & Power-ups',
              ),
              const SizedBox(height: 16),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sparks Store',
                        style: AppTypography.bubbleHeading(
                          fontSize: 24,
                          color: isDark
                              ? MatchaColors.darkTextPrimary
                              : MatchaColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Redeem academic boosts & gear',
                        style: AppTypography.lexendText(
                          fontSize: 13,
                          color: isDark
                              ? MatchaColors.darkTextSecondary
                              : MatchaColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  const InfoTooltipButton(
                    title: 'Sparks Rewards Economy',
                    description:
                        'Sparks are reward points earned through disciplined academic study and habit consistency.',
                    bulletPoints: [
                      '+25 Sparks per 25-minute Pomodoro focus session',
                      '+60 Sparks per 50-minute Deep Work sprint',
                      '+15 Sparks for each completed daily habit',
                      'Redeem Sparks for streak shields, boosters, avatar gear, and custom themes',
                    ],
                    size: 22,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Hero Sparks Balance Card
              _buildHeroSparksCard(context, isDark, storeState.sparksBalance),
              const SizedBox(height: 16),

              // Avatar Fitting Room & Studio Bento Card (Duolingo / Gamified Style)
              _buildAvatarStudioBento(context, isDark, avatarState),
              const SizedBox(height: 20),

              // Category Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: categories.map((cat) {
                    final isSelected = storeState.activeCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          cat,
                          style: AppTypography.lexendText(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? (isDark ? MatchaColors.obsidian : Colors.white)
                                : (isDark
                                    ? MatchaColors.darkTextSecondary
                                    : MatchaColors.lightTextSecondary),
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            HapticFeedback.selectionClick();
                            storeNotifier.setCategory(cat);
                          }
                        },
                        selectedColor: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.pillDark,
                        backgroundColor: isDark
                            ? MatchaColors.surfaceCharcoal
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? Colors.transparent
                                : (isDark
                                    ? MatchaColors.darkBorder
                                    : MatchaColors.lightBorder),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),

              // Catalog Items
              if (storeState.filteredItems.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  alignment: Alignment.center,
                  child: Text(
                    'No store items found in this category.',
                    style: AppTypography.lexendText(
                      fontSize: 13,
                      color: isDark
                          ? MatchaColors.darkTextSecondary
                          : MatchaColors.lightTextSecondary,
                    ),
                  ),
                )
              else
                ...storeState.filteredItems.map(
                  (item) => StoreItemCard(
                    item: item,
                    onPurchase: () {
                      _handlePurchase(
                        context,
                        item,
                        storeState.sparksBalance,
                        storeNotifier,
                        isDark,
                      );
                    },
                    onEquip: () {
                      storeNotifier.equipTheme(item.id);
                    },
                  ),
                ),

              // Bottom Padding for Floating Navbar
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSparksCard(
      BuildContext context, bool isDark, int sparksBalance) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  const Color(0xFF222B25),
                  const Color(0xFF1B231D),
                ]
              : [
                  const Color(0xFFF0F7E6),
                  const Color(0xFFE2EED0),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark
              ? MatchaColors.darkBorder
              : const Color(0xFFD3E7B7),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 50 : 15),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -20,
            bottom: -30,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark
                      ? MatchaColors.darkMatchaPrimary.withAlpha(25)
                      : MatchaColors.matchaPrimary.withAlpha(25),
                  width: 16,
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary.withAlpha(35)
                          : MatchaColors.softMint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'AVAILABLE BALANCE',
                      style: AppTypography.lexendText(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaDeep,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.school_rounded,
                        size: 16,
                        color: isDark
                            ? MatchaColors.darkTextSecondary
                            : MatchaColors.lightTextSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Level 3 Scholar',
                        style: AppTypography.lexendText(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? MatchaColors.darkTextSecondary
                              : MatchaColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  const Icon(
                    Icons.electric_bolt_rounded,
                    size: 30,
                    color: Color(0xFFD97706),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$sparksBalance',
                    style: AppTypography.bubbleHeading(
                      fontSize: 36,
                      color: isDark
                          ? MatchaColors.darkTextPrimary
                          : MatchaColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Sparks',
                    style: AppTypography.lexendText(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? MatchaColors.darkTextSecondary
                          : MatchaColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Complete focus sprints and daily habits to accumulate sparks',
                style: AppTypography.lexendText(
                  fontSize: 12,
                  color: isDark
                      ? MatchaColors.darkTextSecondary
                      : MatchaColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarStudioBento(
      BuildContext context, bool isDark, AvatarState avatarState) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 40 : 10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Interactive Avatar Circular Preview Frame
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.cardSurface
                      : MatchaColors.lightBgSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: MatchaColors.royalIris,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: MatchaColors.royalIris.withAlpha(50),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Center(
                  child: StudentAvatarWidget(
                    config: avatarState.currentConfig,
                    size: 52,
                    showAura: true,
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Title and Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Avatar Fitting Room',
                          style: AppTypography.bubbleHeading(
                            fontSize: 17,
                            color: isDark
                                ? MatchaColors.darkTextPrimary
                                : MatchaColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: MatchaColors.royalIris.withAlpha(30),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'NEW',
                            style: AppTypography.lexendText(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: MatchaColors.royalIris,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Customize your hairstyle, varsity outfits, and aura FX',
                      style: AppTypography.lexendText(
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
          const SizedBox(height: 16),

          // Action Button to Launch Fitting Room Sheet
          ElevatedButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              AvatarCustomizerSheet.show(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MatchaColors.royalIris,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.checkroom_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Enter Avatar Studio',
                  style: AppTypography.lexendText(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handlePurchase(
    BuildContext context,
    StoreItem item,
    int currentBalance,
    StoreController storeNotifier,
    bool isDark,
  ) async {
    await PurchaseConfirmationSheet.show(
      context,
      item: item,
      currentBalance: currentBalance,
      onConfirm: () {
        final success = storeNotifier.purchaseItem(item.id);
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Unlocked ${item.title}!',
                style: AppTypography.lexendText(fontWeight: FontWeight.w600),
              ),
              backgroundColor: isDark
                  ? MatchaColors.darkMatchaPrimary
                  : MatchaColors.matchaDeep,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
    );
  }
}
