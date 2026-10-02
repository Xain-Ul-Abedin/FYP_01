import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';

class PinterestFloatingNavbar extends StatelessWidget {
  final int currentIndex;
  final Function(int index) onTap;
  final VoidCallback onCenterAction;

  const PinterestFloatingNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onCenterAction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: isDark
                  ? MatchaColors.surfaceCharcoal.withAlpha(240)
                  : Colors.white.withAlpha(240),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(
                color: isDark
                    ? MatchaColors.darkBorder.withAlpha(180)
                    : MatchaColors.lightBorder.withAlpha(220),
                width: 1.2,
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
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _NavItem(
                  index: 0,
                  currentIndex: currentIndex,
                  icon: Icons.home_rounded,
                  label: 'Home',
                  isDark: isDark,
                  onTap: () => onTap(0),
                ),
                _NavItem(
                  index: 1,
                  currentIndex: currentIndex,
                  icon: Icons.track_changes_rounded,
                  label: 'Habits',
                  isDark: isDark,
                  onTap: () => onTap(1),
                ),
                // Center Action Button (+)
                GestureDetector(
                  onTap: onCenterAction,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                MatchaColors.darkMatchaPrimary,
                                MatchaColors.darkMatchaSecondary,
                              ]
                            : [
                                MatchaColors.matchaPrimary,
                                MatchaColors.matchaDeep,
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isDark
                                  ? MatchaColors.darkMatchaPrimary
                                  : MatchaColors.matchaPrimary)
                              .withAlpha(80),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
                _NavItem(
                  index: 2,
                  currentIndex: currentIndex,
                  icon: Icons.groups_rounded,
                  label: 'Squads',
                  isDark: isDark,
                  onTap: () => onTap(2),
                ),
                _NavItem(
                  index: 3,
                  currentIndex: currentIndex,
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  isDark: isDark,
                  onTap: () => onTap(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _NavItem({
    required this.index,
    required this.currentIndex,
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;
    final activeColor = isDark
        ? MatchaColors.darkMatchaPrimary
        : MatchaColors.matchaDeep;
    final inactiveColor = isDark
        ? MatchaColors.darkTextMuted
        : MatchaColors.lightTextMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      splashColor: activeColor.withAlpha(20),
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark
                        ? MatchaColors.darkMatchaPrimary.withAlpha(35)
                        : MatchaColors.softMint.withAlpha(120))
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
            Text(
              label,
              style: GoogleFonts.lexend(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
