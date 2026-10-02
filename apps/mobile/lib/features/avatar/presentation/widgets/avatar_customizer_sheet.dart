import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../store/presentation/providers/store_provider.dart';
import '../../domain/entities/avatar_item.dart';
import '../../domain/entities/student_avatar_config.dart';
import '../providers/avatar_provider.dart';
import 'student_avatar_widget.dart';

class AvatarCustomizerSheet extends ConsumerStatefulWidget {
  const AvatarCustomizerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AvatarCustomizerSheet(),
    );
  }

  @override
  ConsumerState<AvatarCustomizerSheet> createState() =>
      _AvatarCustomizerSheetState();
}

class _AvatarCustomizerSheetState extends ConsumerState<AvatarCustomizerSheet> {
  String _selectedTab = 'hair';

  final List<Map<String, String>> _categories = const [
    {'id': 'hair', 'title': 'Hair & Dye'},
    {'id': 'skin', 'title': 'Skin Tone'},
    {'id': 'eyes', 'title': 'Expression'},
    {'id': 'outfit', 'title': 'Outfit'},
    {'id': 'headwear', 'title': 'Headwear'},
    {'id': 'aura', 'title': 'Aura FX'},
  ];

  final List<String> _hairColors = const [
    '#2B231D',
    '#D97706',
    '#7C3AED',
    '#2563EB',
    '#DC2626',
    '#059669',
    '#E2E8F0',
  ];

  @override
  Widget build(BuildContext context) {
    final avatarState = ref.watch(avatarControllerProvider);
    final avatarNotifier = ref.read(avatarControllerProvider.notifier);
    final storeState = ref.watch(storeControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    final items = AvatarController.defaultCatalog
        .where((item) => item.category == _selectedTab)
        .toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 80 : 30),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: isDark ? MatchaColors.darkBorder : const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Avatar Studio',
                      style: AppTypography.bubbleHeading(
                        fontSize: 22,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      'Craft your unique student scholar identity',
                      style: AppTypography.lexendText(
                        fontSize: 12.5,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Live Fitting Room Preview Canvas
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? MatchaColors.cardSurface
                    : MatchaColors.lightBgSurface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark
                      ? MatchaColors.darkBorder
                      : MatchaColors.lightBorder,
                  width: 2,
                ),
              ),
              child: StudentAvatarWidget(
                config: avatarState.currentConfig,
                size: 96,
                showAura: true,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Category Tab Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedTab == cat['id'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      cat['title']!,
                      style: AppTypography.lexendText(
                        fontSize: 12.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                ? MatchaColors.darkTextSecondary
                                : MatchaColors.lightTextSecondary),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: MatchaColors.royalIris,
                    backgroundColor: isDark
                        ? MatchaColors.cardSurface
                        : const Color(0xFFF1F5F9),
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? MatchaColors.royalIris
                            : Colors.transparent,
                      ),
                    ),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedTab = cat['id']!);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // Hair Color Palette (If Hair Tab)
          if (_selectedTab == 'hair') ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Text(
                    'Dye Tint: ',
                    style: AppTypography.lexendText(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _hairColors.map((hex) {
                          final isCurrent =
                              avatarState.currentConfig.hairColorHex.toUpperCase() ==
                                  hex.toUpperCase();
                          final color = Color(
                              int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              avatarNotifier.selectHairColor(hex);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isCurrent
                                      ? MatchaColors.royalIris
                                      : Colors.white,
                                  width: isCurrent ? 3 : 1.5,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Options Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isUnlocked =
                    avatarState.unlockedItemIds.contains(item.id);
                final isEquipped = _isItemEquipped(item, avatarState.currentConfig);

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    if (!isUnlocked) {
                      _showUnlockDialog(
                        context,
                        item,
                        storeState.sparksBalance,
                        avatarNotifier,
                      );
                    } else {
                      _applyItem(item, avatarNotifier);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isEquipped
                          ? MatchaColors.royalIris.withAlpha(25)
                          : (isDark
                              ? MatchaColors.cardSurface
                              : const Color(0xFFF8FAFC)),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isEquipped
                            ? MatchaColors.royalIris
                            : (isDark
                                ? MatchaColors.darkBorder
                                : MatchaColors.lightBorder),
                        width: isEquipped ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: isEquipped
                                ? MatchaColors.royalIris
                                : (isDark
                                    ? const Color(0xFF2E384D)
                                    : const Color(0xFFE2E8F0)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _getCategoryIcon(item.category),
                            size: 18,
                            color: isEquipped ? Colors.white : textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.lexendText(
                                  fontSize: 11.5,
                                  fontWeight: isEquipped
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              if (isUnlocked)
                                Text(
                                  isEquipped ? 'Equipped' : 'Unlocked',
                                  style: AppTypography.lexendText(
                                    fontSize: 10,
                                    color: isEquipped
                                        ? MatchaColors.royalIris
                                        : MatchaColors.appleMint,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              else if (item.isPaywallExclusive)
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded,
                                        size: 11, color: Color(0xFFFFB800)),
                                    const SizedBox(width: 2),
                                    Text(
                                      'Exclusive',
                                      style: AppTypography.lexendText(
                                        fontSize: 10,
                                        color: const Color(0xFFFFB800),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Row(
                                  children: [
                                    const Icon(Icons.bolt_rounded,
                                        size: 12,
                                        color: MatchaColors.radiantAmber),
                                    Text(
                                      '${item.sparksCost}',
                                      style: AppTypography.lexendText(
                                        fontSize: 10,
                                        color: MatchaColors.radiantAmber,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom Action Button
          Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Avatar customized & equipped!',
                      style: GoogleFonts.lexend(),
                    ),
                    backgroundColor: MatchaColors.royalIris,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: MatchaColors.royalIris,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 0,
              ),
              child: Text(
                'Save & Equip Avatar',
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
    );
  }

  bool _isItemEquipped(AvatarItem item, StudentAvatarConfig config) {
    switch (item.category) {
      case 'skin':
        return config.skinToneId == item.id;
      case 'hair':
        return config.hairStyleId == item.id;
      case 'eyes':
        return config.eyesId == item.id;
      case 'outfit':
        return config.outfitId == item.id;
      case 'headwear':
        return config.headwearId == item.id ||
            (config.headwearId == null && item.id == 'headwear_none');
      case 'eyewear':
        return config.eyewearId == item.id ||
            (config.eyewearId == null && item.id == 'eyewear_none');
      case 'aura':
        return config.auraId == item.id ||
            (config.auraId == null && item.id == 'aura_none');
      default:
        return false;
    }
  }

  void _applyItem(AvatarItem item, AvatarController notifier) {
    switch (item.category) {
      case 'skin':
        notifier.selectSkin(item.id);
        break;
      case 'hair':
        notifier.selectHair(item.id);
        break;
      case 'eyes':
        notifier.selectEyes(item.id);
        break;
      case 'outfit':
        notifier.selectOutfit(item.id);
        break;
      case 'headwear':
        notifier.selectHeadwear(item.id == 'headwear_none' ? null : item.id);
        break;
      case 'eyewear':
        notifier.selectEyewear(item.id == 'eyewear_none' ? null : item.id);
        break;
      case 'aura':
        notifier.selectAura(item.id == 'aura_none' ? null : item.id);
        break;
    }
  }

  void _showUnlockDialog(
    BuildContext context,
    AvatarItem item,
    int sparksBalance,
    AvatarController notifier,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            'Unlock ${item.title}?',
            style: GoogleFonts.lexend(fontWeight: FontWeight.w700),
          ),
          content: Text(
            item.isPaywallExclusive
                ? 'This exclusive limited-edition item is available in the Sparks Store or via Scholar Prestige drops.'
                : 'Unlock this avatar style for ${item.sparksCost} Sparks. Your current balance is $sparksBalance Sparks.',
            style: GoogleFonts.lexend(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            if (!item.isPaywallExclusive)
              ElevatedButton(
                onPressed: () {
                  final success = notifier.unlockWithSparks(
                    item.id,
                    item.sparksCost,
                    sparksBalance,
                  );
                  Navigator.of(context).pop();
                  if (success) {
                    _applyItem(item, notifier);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: MatchaColors.royalIris,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Unlock Now'),
              ),
          ],
        );
      },
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'skin':
        return Icons.palette_outlined;
      case 'hair':
        return Icons.brush_outlined;
      case 'eyes':
        return Icons.visibility_outlined;
      case 'outfit':
        return Icons.checkroom_outlined;
      case 'headwear':
        return Icons.military_tech_outlined;
      case 'aura':
        return Icons.auto_awesome_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}
