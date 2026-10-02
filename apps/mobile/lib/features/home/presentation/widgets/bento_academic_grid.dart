import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../domain/entities/academic_module.dart';

class BentoAcademicGrid extends StatelessWidget {
  final List<AcademicModule> modules;
  final bool isDark;
  final void Function(AcademicModule module)? onModuleTap;

  const BentoAcademicGrid({
    super.key,
    required this.modules,
    this.isDark = false,
    this.onModuleTap,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Academic Command',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(width: 6),
                const InfoTooltipButton(
                  title: 'Academic Command Radar',
                  description:
                      'Live 2x2 bento overview linking your active coursework, timetable radar, velocity index, and study squads.',
                  bulletPoints: [
                    'Coursework Sprints tracks active module assignments and deadlines',
                    'Timetable Radar displays upcoming lectures and lab allocations',
                    'Daily Velocity shows your consistency index',
                    'Study Squads links your peer accountability pods',
                  ],
                  size: 17,
                ),
              ],
            ),
            Text(
              'Live Radar',
              style: TextStyle(
                color: isDark ? MatchaColors.darkMatchaAccent : MatchaColors.matchaDeep,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 2x2 Bento Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: modules.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.35,
          ),
          itemBuilder: (context, index) {
            final module = modules[index];
            return _buildBentoCard(module);
          },
        ),
      ],
    );
  }

  Widget _buildBentoCard(AcademicModule module) {
    // Pastel tint styling matching reference image
    Color cardBg;
    Color iconColor;
    Color badgeBg;

    switch (module.id) {
      case 'm_01': // Coursework / Tasks (Salmon/Peach)
        cardBg = isDark ? const Color(0xFF2B1D1C) : const Color(0xFFFFCCBC);
        iconColor = isDark ? const Color(0xFFFF8A80) : const Color(0xFFD84315);
        badgeBg = isDark ? const Color(0xFF3E2422) : const Color(0xFFFFAB91);
        break;
      case 'm_02': // Timetable / Attendance (Sky Blue)
        cardBg = isDark ? const Color(0xFF16252E) : const Color(0xFFB3E5FC);
        iconColor = isDark ? const Color(0xFF81D4FA) : const Color(0xFF0277BD);
        badgeBg = isDark ? const Color(0xFF1E3644) : const Color(0xFF81D4FA);
        break;
      case 'm_03': // Habits / Daily Velocity (Matcha Lime)
        cardBg = isDark ? const Color(0xFF1E281C) : const Color(0xFFDCEDC8);
        iconColor = isDark ? const Color(0xFFA8CF80) : const Color(0xFF33691E);
        badgeBg = isDark ? const Color(0xFF283825) : const Color(0xFFC5E1A5);
        break;
      case 'm_04': // Squads / Team (Soft Lavender)
      default:
        cardBg = isDark ? const Color(0xFF261D2B) : const Color(0xFFE1BEE7);
        iconColor = isDark ? const Color(0xFFCE93D8) : const Color(0xFF6A1B9A);
        badgeBg = isDark ? const Color(0xFF36243F) : const Color(0xFFCE93D8);
        break;
    }

    final cardTitleColor = isDark ? Colors.white : const Color(0xFF1B1D1E);
    final cardSubColor = isDark ? Colors.white70 : const Color(0xFF424242);

    return GestureDetector(
      onTap: () => onModuleTap?.call(module),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isDark ? iconColor.withAlpha(50) : Colors.black.withAlpha(10),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 25 : 8),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top Row: Category Badge & Status Metric
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    module.badgeText,
                    style: TextStyle(
                      color: isDark ? iconColor : Colors.black87,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Icon(_getIcon(module.iconKey), color: iconColor, size: 20),
              ],
            ),

            // Bottom Column: Title & Count
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  module.title,
                  style: TextStyle(
                    color: cardTitleColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  module.countText,
                  style: TextStyle(
                    color: cardSubColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon(String key) {
    switch (key) {
      case 'assignment':
        return Icons.assignment_outlined;
      case 'schedule':
        return Icons.radar_rounded;
      case 'speed':
        return Icons.speed_rounded;
      case 'groups':
        return Icons.groups_outlined;
      default:
        return Icons.dashboard_customize_outlined;
    }
  }
}
