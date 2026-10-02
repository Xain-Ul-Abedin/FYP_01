import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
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
  String _selectedTab = 'gender';

  final List<Map<String, String>> _categories = const [
    {'id': 'gender', 'title': 'Gender'},
    {'id': 'skin', 'title': 'Skin Tone'},
    {'id': 'hair', 'title': 'Hair & Dye'},
    {'id': 'eyes', 'title': 'Eyes'},
    {'id': 'brows', 'title': 'Eyebrows'},
    {'id': 'mouth', 'title': 'Mouth'},
    {'id': 'facial_hair', 'title': 'Facial Hair'},
    {'id': 'glasses', 'title': 'Glasses'},
    {'id': 'outfit', 'title': 'Outfits'},
    {'id': 'bg', 'title': 'Background'},
    {'id': 'photo', 'title': 'Device Photo'},
  ];

  final List<String> _hairColors = const [
    '#22262E',
    '#854D27',
    '#C86428',
    '#2A2E45',
    '#E6AA38',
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

    // Filter items based on active tab and current gender
    final isMale = avatarState.currentConfig.gender == 'male';
    final items = AvatarController.defaultCatalog.where((item) {
      if (item.category != _selectedTab) return false;
      if (item.forGender != 'all') {
        return item.forGender == avatarState.currentConfig.gender;
      }
      return true;
    }).toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 90 : 35),
            blurRadius: 28,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Top Drag Handle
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

          // 2. Header Bar with Title & Randomize Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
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
                      'Design your vector scholar identity',
                      style: AppTypography.lexendText(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Surprise Me',
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        avatarNotifier.randomizeAvatar();
                      },
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? MatchaColors.cardSurface
                              : MatchaColors.softMint.withAlpha(100),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark
                                ? MatchaColors.darkBorder
                                : MatchaColors.lightBorder,
                          ),
                        ),
                        child: Icon(
                          Icons.casino_rounded,
                          size: 20,
                          color: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // 3. Live Fitting Room Canvas Preview
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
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
                    showBorder: true,
                    showBackground: true,
                  ),
                ),
                if (avatarState.currentConfig.isCustomPhoto)
                  Positioned(
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: MatchaColors.appleMint,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        'Photo Active',
                        style: GoogleFonts.lexend(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: MatchaColors.obsidian,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 4. Horizontal Category Tab Scroll
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _categories.map((cat) {
                // Disable Facial hair tab if gender is female
                if (cat['id'] == 'facial_hair' && !isMale) {
                  return const SizedBox.shrink();
                }

                final isSelected = _selectedTab == cat['id'];
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(
                      cat['title']!,
                      style: AppTypography.lexendText(
                        fontSize: 12,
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
                    selectedColor: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaDeep,
                    backgroundColor: isDark
                        ? MatchaColors.cardSurface
                        : const Color(0xFFF1F5F9),
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: isSelected
                            ? (isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaDeep)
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

          // 5. Hair Dye Palette (If Hair Tab)
          if (_selectedTab == 'hair') ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    'Dye Tint:',
                    style: AppTypography.lexendText(
                      fontSize: 11.5,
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
                          final isCurrent = avatarState
                                  .currentConfig.hairColorHex
                                  .toUpperCase() ==
                              hex.toUpperCase();
                          final color = Color(int.parse(
                              'FF${hex.replaceAll('#', '')}',
                              radix: 16));
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              avatarNotifier.selectHairColor(hex);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 7),
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isCurrent
                                      ? (isDark
                                          ? MatchaColors.darkMatchaPrimary
                                          : MatchaColors.matchaDeep)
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

          const SizedBox(height: 8),

          // 6. Tab Content Area
          Expanded(
            child: _selectedTab == 'photo'
                ? _buildDevicePhotoSection(context, avatarState, avatarNotifier, isDark, textPrimary, textSecondary)
                : _buildGridOptions(items, avatarState, avatarNotifier, storeState.sparksBalance, isDark, textPrimary, textSecondary),
          ),

          // 7. Bottom Action Button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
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
                    backgroundColor: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaDeep,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark
                    ? MatchaColors.darkMatchaPrimary
                    : MatchaColors.matchaDeep,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 0,
              ),
              child: Text(
                'Save & Equip Avatar',
                style: AppTypography.lexendText(
                  fontSize: 14.5,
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

  Widget _buildGridOptions(
    List<AvatarItem> items,
    AvatarState avatarState,
    AvatarController avatarNotifier,
    int sparksBalance,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isUnlocked = avatarState.unlockedItemIds.contains(item.id);
        final isEquipped = _isItemEquipped(item, avatarState.currentConfig);

        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            if (!isUnlocked) {
              _showUnlockDialog(
                context,
                item,
                sparksBalance,
                avatarNotifier,
              );
            } else {
              _applyItem(item, avatarNotifier);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isEquipped
                  ? (isDark
                      ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                      : MatchaColors.softMint)
                  : (isDark
                      ? MatchaColors.cardSurface
                      : const Color(0xFFF8FAFC)),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isEquipped
                    ? (isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaDeep)
                    : (isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder),
                width: isEquipped ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                _buildThumbnailPreview(item, isEquipped, isDark),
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
                            fontSize: 9.5,
                            color: isEquipped
                                ? (isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaDeep)
                                : MatchaColors.appleMint,
                            fontWeight: FontWeight.w600,
                          ),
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
                                fontSize: 9.5,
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
    );
  }

  Widget _buildThumbnailPreview(AvatarItem item, bool isEquipped, bool isDark) {
    if (item.category == 'skin' || item.category == 'bg') {
      final color = Color(int.parse(
          'FF${item.assetKey.replaceAll('#', '')}',
          radix: 16));
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isEquipped ? Colors.black : Colors.white,
            width: 1.5,
          ),
        ),
      );
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isEquipped
            ? (isDark
                ? MatchaColors.darkMatchaPrimary.withAlpha(80)
                : MatchaColors.softMint.withAlpha(200))
            : (isDark
                ? const Color(0xFF2E384D)
                : const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        _getCategoryIcon(item.category),
        size: 16,
        color: isEquipped
            ? (isDark ? Colors.white : MatchaColors.matchaDeep)
            : (isDark
                ? MatchaColors.darkTextSecondary
                : MatchaColors.lightTextSecondary),
      ),
    );
  }

  Widget _buildDevicePhotoSection(
    BuildContext context,
    AvatarState avatarState,
    AvatarController avatarNotifier,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    final hasCustomPhoto = avatarState.currentConfig.isCustomPhoto;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark
                  ? MatchaColors.cardSurface
                  : MatchaColors.lightBgSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? MatchaColors.darkBorder
                    : MatchaColors.lightBorder,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  hasCustomPhoto ? Icons.photo_camera_front_rounded : Icons.add_photo_alternate_rounded,
                  size: 40,
                  color: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep,
                ),
                const SizedBox(height: 8),
                Text(
                  hasCustomPhoto ? 'Custom Profile Photo Loaded' : 'Upload Real Profile Photo',
                  style: GoogleFonts.lexend(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasCustomPhoto
                      ? 'You are currently displaying a custom photo on your profile & top bar.'
                      : 'Choose an image from your device gallery or take a quick photo.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lexend(
                    fontSize: 11.5,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    avatarNotifier.pickCustomPhoto(source: ImageSource.gallery);
                  },
                  icon: const Icon(Icons.photo_library_rounded, size: 18),
                  label: const Text('Choose Photo'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    avatarNotifier.pickCustomPhoto(source: ImageSource.camera);
                  },
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: const Text('Take Photo'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (hasCustomPhoto) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () {
                HapticFeedback.mediumImpact();
                avatarNotifier.removeCustomPhoto();
              },
              icon: const Icon(Icons.delete_outline_rounded,
                  color: MatchaColors.alertDanger, size: 18),
              label: Text(
                'Remove Photo & Restore Vector Avatar',
                style: GoogleFonts.lexend(
                  fontSize: 12.5,
                  color: MatchaColors.alertDanger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool _isItemEquipped(AvatarItem item, StudentAvatarConfig config) {
    switch (item.category) {
      case 'gender':
        return config.gender == item.id;
      case 'skin':
        return config.skinToneId == item.id;
      case 'hair':
        return config.hairStyleId == item.id;
      case 'eyes':
        return config.eyesId == item.id;
      case 'brows':
        return config.eyebrowsId == item.id;
      case 'mouth':
        return config.mouthId == item.id;
      case 'facial_hair':
        return config.facialHairId == item.id;
      case 'glasses':
        return config.glassesId == item.id;
      case 'outfit':
        return config.outfitId == item.id;
      case 'bg':
        return config.bgCanvasColorHex.toUpperCase() ==
            item.assetKey.toUpperCase();
      default:
        return false;
    }
  }

  void _applyItem(AvatarItem item, AvatarController notifier) {
    switch (item.category) {
      case 'gender':
        notifier.selectGender(item.id);
        break;
      case 'skin':
        notifier.selectSkin(item.id);
        break;
      case 'hair':
        notifier.selectHair(item.id);
        break;
      case 'eyes':
        notifier.selectEyes(item.id);
        break;
      case 'brows':
        notifier.selectEyebrows(item.id);
        break;
      case 'mouth':
        notifier.selectMouth(item.id);
        break;
      case 'facial_hair':
        notifier.selectFacialHair(item.id);
        break;
      case 'glasses':
        notifier.selectGlasses(item.id);
        break;
      case 'outfit':
        notifier.selectOutfit(item.id);
        break;
      case 'bg':
        notifier.selectBackgroundColor(item.assetKey);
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
                ? 'This exclusive item is available in the Sparks Store or via Scholar Prestige drops.'
                : 'Unlock this avatar item for ${item.sparksCost} Sparks. Your balance is $sparksBalance Sparks.',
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
                  backgroundColor: MatchaColors.matchaDeep,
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
      case 'gender':
        return Icons.people_outline_rounded;
      case 'skin':
        return Icons.palette_outlined;
      case 'hair':
        return Icons.face_retouching_natural_rounded;
      case 'eyes':
        return Icons.visibility_outlined;
      case 'brows':
        return Icons.linear_scale_rounded;
      case 'mouth':
        return Icons.sentiment_satisfied_rounded;
      case 'facial_hair':
        return Icons.face_rounded;
      case 'glasses':
        return Icons.visibility_rounded;
      case 'outfit':
        return Icons.checkroom_outlined;
      case 'bg':
        return Icons.circle_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}
