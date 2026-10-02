import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/colors.dart';

class QuickToolsRow extends StatelessWidget {
  final bool isDark;
  final void Function(String toolName)? onToolTap;

  const QuickToolsRow({
    super.key,
    this.isDark = false,
    this.onToolTap,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;

    final tools = [
      _ToolData(
        title: 'Doc Vault',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF8EB665),
      ),
      _ToolData(
        title: 'Focus Timer',
        icon: Icons.timer_outlined,
        color: const Color(0xFFA8CF80),
      ),
      _ToolData(
        title: 'Ask via Link',
        icon: Icons.link_rounded,
        color: const Color(0xFF5B8A3C),
      ),
      _ToolData(
        title: 'AI Summary',
        icon: Icons.auto_awesome_outlined,
        color: const Color(0xFF9CCC65),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Study Tools',
              style: TextStyle(
                color: textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            GestureDetector(
              onTap: () => onToolTap?.call('All Tools'),
              child: Text(
                'View All',
                style: TextStyle(
                  color: isDark ? MatchaColors.darkMatchaAccent : MatchaColors.matchaDeep,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Horizontal Grid of 4 Consistent Squircles
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: tools.map((tool) {
            return _buildToolItem(tool, textPrimary);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildToolItem(_ToolData tool, Color textPrimary) {
    final squircleBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderCol = isDark
        ? const Color(0xFF2E3B32)
        : MatchaColors.lightBorder.withAlpha(220);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onToolTap?.call(tool.title);
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: squircleBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: borderCol,
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 35 : 10),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: tool.color.withAlpha(isDark ? 45 : 35),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: tool.color.withAlpha(isDark ? 80 : 60),
                      width: 1.0,
                    ),
                  ),
                  child: Icon(
                    tool.icon,
                    color: tool.color,
                    size: 22,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tool.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                color: textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolData {
  final String title;
  final IconData icon;
  final Color color;

  _ToolData({
    required this.title,
    required this.icon,
    required this.color,
  });
}
