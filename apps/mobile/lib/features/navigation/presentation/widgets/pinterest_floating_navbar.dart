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
      _NavDescriptor(icon: Icons.dashboard_rounded, label: 'Dashboard'),
      _NavDescriptor(icon: Icons.track_changes_rounded, label: 'Habits'),
      _NavDescriptor(icon: Icons.groups_rounded, label: 'Squads'),
      _NavDescriptor(icon: Icons.storefront_rounded, label: 'Store'),
      _NavDescriptor(icon: Icons.person_rounded, label: 'Profile'),
    ];

    return SafeArea(
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 8),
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

  const _NavDescriptor({
    required this.icon,
    required this.label,
  });
}

class _FloatingDockItem extends StatelessWidget {
  final int index;
  final bool isSelected;
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _FloatingDockItem({
    required this.index,
    required this.isSelected,
    required this.icon,
    required this.label,
    required this.isDark,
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
