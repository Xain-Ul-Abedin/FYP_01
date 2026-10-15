import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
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
  ConsumerState<AvatarCustomizerSheet> createState() => _AvatarCustomizerSheetState();
}

class _AvatarCustomizerSheetState extends ConsumerState<AvatarCustomizerSheet> {
  @override
  Widget build(BuildContext context) {
    final avatarState = ref.watch(avatarProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // 1. Drag Handle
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

          // 2. Top Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose Avatar',
                        style: AppTypography.bubbleHeading(
                          fontSize: 19,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Pick a 3D Glass Bubble avatar or upload from device',
                        style: AppTypography.lexendText(
                          fontSize: 11.5,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF222B25)
                            : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? MatchaColors.darkBorder
                              : MatchaColors.lightBorder,
                        ),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: textSecondary,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 3. Live Fitting Room Avatar Hero Card
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161C18) : const Color(0xFFF3F7EE),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
              ),
            ),
            child: Row(
              children: [
                StudentAvatarWidget(
                  config: avatarState.currentConfig,
                  size: 72,
                  showBorder: true,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: MatchaColors.matchaPrimary.withAlpha(45),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          avatarState.currentConfig.isCustomPhoto
                              ? 'GALLERY PHOTO'
                              : '3D GLASS BUBBLE PFP',
                          style: GoogleFonts.lexend(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        avatarState.currentConfig.isCustomPhoto
                            ? 'Personal Photo'
                            : _getPfpTitle(avatarState.currentConfig.selectedPfp),
                        style: GoogleFonts.lexend(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Synced across mobile app and profile',
                        style: GoogleFonts.lexend(fontSize: 11, color: textSecondary),
                      ),
                    ],
                  ),
                ),
                // Gallery Upload Button
                IconButton(
                  tooltip: 'Upload from Gallery',
                  icon: const Icon(Icons.add_photo_alternate_rounded, color: MatchaColors.matchaPrimary),
                  onPressed: () {
                    ref.read(avatarProvider.notifier).pickImageFromGallery();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 4. Dedicated 3D Glass Bubble PFP Catalog
          Expanded(
            child: _buildPfpCatalog(avatarState, isDark, textPrimary, textSecondary),
          ),

          // 5. Bottom Action Bar with Material You 50% Radius Pills & Safe Insets
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131715) : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      icon: const Icon(Icons.shuffle_rounded, size: 18),
                      label: Text(
                        'Surprise Me',
                        style: GoogleFonts.lexend(fontWeight: FontWeight.w600),
                      ),
                      onPressed: () => _randomizeAvatar(avatarState),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary,
                        foregroundColor: const Color(0xFF151C16),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                        elevation: 0,
                      ),
                      icon: avatarState.isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF151C16)),
                            )
                          : const Icon(Icons.check_rounded, size: 20),
                      label: Text(
                        avatarState.isSaving ? 'Syncing...' : 'Save & Equip',
                        style: GoogleFonts.lexend(fontWeight: FontWeight.bold),
                      ),
                      onPressed: avatarState.isSaving
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final nav = Navigator.of(context);
                              await ref.read(avatarProvider.notifier).saveCurrentAvatar();
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: const Text('Avatar synchronized successfully!'),
                                    backgroundColor: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                                nav.pop();
                              }
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPfpCatalog(
    AvatarState avatarState,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    const pfps = AvatarController.glassBubbleCatalog;
    final unlockedPfpIds = avatarState.unlockedPfpIds;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Starter Essentials (Free)',
                style: GoogleFonts.lexend(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              Text(
                '5 of 5 Unlocked',
                style: GoogleFonts.lexend(fontSize: 11, color: MatchaColors.matchaPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Free Starters Grid with Calibrated Aspect Ratio
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.70,
            ),
            itemCount: 5,
            itemBuilder: (context, index) {
              final pfp = pfps[index];
              final isSelected = avatarState.currentConfig.isPfpMode &&
                  avatarState.currentConfig.selectedPfp == pfp.id;
              final accentColor = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary;

              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  ref.read(avatarProvider.notifier).selectPfp(pfp.id);
                },
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.topRight,
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? accentColor
                                  : (isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder),
                              width: isSelected ? 2.5 : 1.2,
                            ),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              pfp.assetPath,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 10,
                              color: Color(0xFF151C16),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pfp.title.split(' ').first,
                      style: GoogleFonts.lexend(
                        fontSize: 9.5,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? accentColor : textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Unlockable Store PFPs
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Unlockable Store PFPs',
                style: GoogleFonts.lexend(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              Text(
                'Unlock with Sparks',
                style: GoogleFonts.lexend(fontSize: 11, color: textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Premium Grid with Calibrated Aspect Ratio
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.76,
            ),
            itemCount: pfps.length - 5,
            itemBuilder: (context, index) {
              final pfp = pfps[index + 5];
              final isUnlocked = unlockedPfpIds.contains(pfp.id);
              final isSelected = avatarState.currentConfig.isPfpMode &&
                  avatarState.currentConfig.selectedPfp == pfp.id;
              final accentColor = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary;

              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  if (isUnlocked) {
                    ref.read(avatarProvider.notifier).selectPfp(pfp.id);
                  } else {
                    _showUnlockPfpDialog(context, pfp);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark ? const Color(0xFF1B231D) : const Color(0xFFE8F2D8))
                        : (isDark ? const Color(0xFF161C18) : const Color(0xFFF7FAF4)),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? accentColor
                          : (isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder),
                      width: isSelected ? 2.5 : 1.0,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(shape: BoxShape.circle),
                            child: ClipOval(
                              child: Image.asset(pfp.assetPath, fit: BoxFit.cover),
                            ),
                          ),
                          if (!isUnlocked)
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black.withAlpha(120),
                              ),
                              child: const Icon(Icons.lock_rounded, color: Colors.white, size: 20),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        pfp.title,
                        style: GoogleFonts.lexend(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      isUnlocked
                          ? Text(
                              'UNLOCKED',
                              style: GoogleFonts.lexend(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: MatchaColors.matchaPrimary,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.bolt_rounded, size: 12, color: Color(0xFFF59E0B)),
                                Text(
                                  '${pfp.sparksCost}',
                                  style: GoogleFonts.lexend(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFFF59E0B),
                                  ),
                                ),
                              ],
                            ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _randomizeAvatar(AvatarState avatarState) {
    final unlockedPfps = AvatarController.glassBubbleCatalog
        .where((pfp) => avatarState.unlockedPfpIds.contains(pfp.id))
        .toList();
    if (unlockedPfps.isNotEmpty) {
      unlockedPfps.shuffle();
      final randomPfp = unlockedPfps.first;
      ref.read(avatarProvider.notifier).selectPfp(randomPfp.id);
    }
  }

  String _getPfpTitle(String pfpId) {
    final found = AvatarController.glassBubbleCatalog.where((p) => p.id == pfpId).toList();
    return found.isNotEmpty ? found.first.title : 'Glass Bubble PFP';
  }

  void _showUnlockPfpDialog(BuildContext context, GlassBubblePfp pfp) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.auto_awesome_rounded, color: Color(0xFFF59E0B)),
            const SizedBox(width: 8),
            Text('Unlock ${pfp.title}?', style: GoogleFonts.lexend(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: ClipOval(child: Image.asset(pfp.assetPath, fit: BoxFit.cover)),
              ),
            ),
            const SizedBox(height: 12),
            Text(pfp.subtitle, style: GoogleFonts.lexend(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 12),
            Text(
              'Cost: ${pfp.sparksCost} Sparks',
              style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFF59E0B)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('Cancel', style: GoogleFonts.lexend(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary,
              foregroundColor: const Color(0xFF151C16),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              elevation: 0,
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(dialogCtx);
              final success = await ref.read(avatarProvider.notifier).unlockPfpWithSparks(pfp.id, pfp.sparksCost);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(success ? 'Unlocked ${pfp.title}!' : 'Insufficient Sparks balance'),
                  backgroundColor: success ? (isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary) : Colors.redAccent,
                ),
              );
            },
            child: Text('Unlock with Sparks', style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
