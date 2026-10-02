import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';

class PinterestFloatingNavbar extends StatelessWidget {
  final int currentIndex;
  final Function(int index) onTap;

  const PinterestFloatingNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const navItems = [
      _NavDescriptor(icon: Icons.track_changes_rounded, label: 'Habits'),
      _NavDescriptor(icon: Icons.groups_rounded, label: 'Squads'),
      _NavDescriptor(icon: Icons.home_rounded, label: 'Home', isCenterHome: true),
      _NavDescriptor(icon: Icons.storefront_rounded, label: 'Store'),
      _NavDescriptor(icon: Icons.person_rounded, label: 'Profile'),
    ];

    return SafeArea(
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1B231D).withAlpha(235)
                    : Colors.white.withAlpha(240),
                borderRadius: BorderRadius.circular(36),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF2E3B32).withAlpha(220)
                      : MatchaColors.lightBorder.withAlpha(220),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 90 : 25),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(navItems.length, (index) {
                  final item = navItems[index];
                  final isSelected = currentIndex == index;

                  return _FloatingDockItem(
                    index: index,
                    isSelected: isSelected,
                    icon: item.icon,
                    label: item.label,
                    isCenterHome: item.isCenterHome,
                    isDark: isDark,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onTap(index);
                    },
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavDescriptor {
  final IconData icon;
  final String label;
  final bool isCenterHome;

  const _NavDescriptor({
    required this.icon,
    required this.label,
    this.isCenterHome = false,
  });
}

class _FloatingDockItem extends StatelessWidget {
  final int index;
  final bool isSelected;
  final IconData icon;
  final String label;
  final bool isCenterHome;
  final bool isDark;
  final VoidCallback onTap;

  const _FloatingDockItem({
    required this.index,
    required this.isSelected,
    required this.icon,
    required this.label,
    required this.isDark,
    this.isCenterHome = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isDark
        ? MatchaColors.darkMatchaPrimary
        : MatchaColors.matchaDeep;
    final inactiveColor = isDark
        ? MatchaColors.darkTextMuted
        : MatchaColors.lightTextMuted;

    if (isCenterHome) {
      // Center Home Button (Prominent elevated center capsule)
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0xFF8EB665), Color(0xFF5B8A3C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : (isDark
                    ? const LinearGradient(
                        colors: [Color(0xFF222B25), Color(0xFF1B231D)],
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFE8F2D8), Color(0xFFD5E8BC)],
                      )),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF8EB665)
                  : (isDark ? const Color(0xFF2E3B32) : const Color(0xFFD5E8BC)),
              width: 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF8EB665).withAlpha(80),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? const Color(0xFF131715)
                    : (isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep),
                size: 24,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.lexend(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isSelected
                      ? const Color(0xFF131715)
                      : (isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: isSelected ? 12 : 6,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark
                        ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                        : MatchaColors.softMint)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: isSelected ? activeColor : inactiveColor,
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.lexend(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
