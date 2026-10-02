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
      _NavDescriptor(icon: Icons.home_rounded, label: 'Home'),
      _NavDescriptor(icon: Icons.track_changes_rounded, label: 'Habits'),
      _NavDescriptor(icon: Icons.storefront_rounded, label: 'Store', isProminent: true),
      _NavDescriptor(icon: Icons.groups_rounded, label: 'Squads'),
      _NavDescriptor(icon: Icons.person_rounded, label: 'Profile'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: isDark
                  ? MatchaColors.surfaceCharcoal.withAlpha(235)
                  : Colors.white.withAlpha(235),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isDark
                    ? MatchaColors.darkBorder.withAlpha(200)
                    : MatchaColors.lightBorder.withAlpha(240),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 100 : 30),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(navItems.length, (index) {
                final item = navItems[index];
                final isSelected = currentIndex == index;

                return _FloatingDockItem(
                  index: index,
                  isSelected: isSelected,
                  icon: item.icon,
                  label: item.label,
                  isProminent: item.isProminent,
                  isDark: isDark,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTap(index);
                  },
                );
              }),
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
  final bool isProminent;

  const _NavDescriptor({
    required this.icon,
    required this.label,
    this.isProminent = false,
  });
}

class _FloatingDockItem extends StatelessWidget {
  final int index;
  final bool isSelected;
  final IconData icon;
  final String label;
  final bool isProminent;
  final bool isDark;
  final VoidCallback onTap;

  const _FloatingDockItem({
    required this.index,
    required this.isSelected,
    required this.icon,
    required this.label,
    required this.isDark,
    this.isProminent = false,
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
                horizontal: isSelected ? 14 : 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark
                        ? MatchaColors.darkMatchaPrimary.withAlpha(45)
                        : MatchaColors.softMint)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: activeColor.withAlpha(isDark ? 40 : 25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                icon,
                color: isSelected ? activeColor : inactiveColor,
                size: isProminent ? 23 : 21,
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
