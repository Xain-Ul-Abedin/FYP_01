import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/syncra_alert_banner.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  String _selectedCategory = 'All';

  final List<Map<String, dynamic>> _notifications = [
    {
      'id': 'notif_1',
      'title': 'Class Reminder: CS-401 Lab',
      'body': 'Advanced Software Engineering lecture starts in 15 minutes at Lab 3.',
      'category': 'Academic',
      'time': '10m ago',
      'isRead': false,
      'icon': Icons.school_outlined,
      'color': const Color(0xFF5B8A3C),
    },
    {
      'id': 'notif_2',
      'title': 'Streak Freeze Warning',
      'body': 'You have 1 pending habit remaining today. Complete your 25m Focus Sprint to defend your 14-day streak!',
      'category': 'Habits',
      'time': '1h ago',
      'isRead': false,
      'icon': Icons.local_fire_department_rounded,
      'color': const Color(0xFFEA580C),
    },
    {
      'id': 'notif_3',
      'title': 'Squad Milestone Unlocked',
      'body': 'Team Alpha reached 100 collective focus hours! +50 Sparks added to all team members.',
      'category': 'Squads',
      'time': '3h ago',
      'isRead': true,
      'icon': Icons.groups_rounded,
      'color': MatchaColors.royalIris,
    },
    {
      'id': 'notif_4',
      'title': 'Admin Broadcast: Campus Schedule Update',
      'body': 'University Registrar released the finalized Spring 2026 examination timetable.',
      'category': 'System',
      'time': '1d ago',
      'isRead': true,
      'icon': Icons.campaign_rounded,
      'color': const Color(0xFF0284C7),
    },
  ];

  void _markAllAsRead() {
    HapticFeedback.lightImpact();
    setState(() {
      for (var n in _notifications) {
        n['isRead'] = true;
      }
    });
    SyncraAlertBanner.show(
      context,
      message: 'All notifications marked as read.',
      type: SyncraAlertType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? MatchaColors.obsidian : MatchaColors.lightBg;
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderCol =
        isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    final categories = ['All', 'Academic', 'Habits', 'Squads', 'System'];

    final filtered = _notifications.where((n) {
      if (_selectedCategory == 'All') return true;
      return n['category'] == _selectedCategory;
    }).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textPrimary,
            size: 20,
          ),
        ),
        title: Text(
          'Notification Center',
          style: GoogleFonts.lexend(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _markAllAsRead,
            child: Text(
              'Read All',
              style: GoogleFonts.lexend(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? MatchaColors.darkMatchaAccent
                    : MatchaColors.matchaDeep,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Category Filter Bar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        cat,
                        style: GoogleFonts.lexend(
                          fontSize: 12.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? (isDark ? MatchaColors.obsidian : Colors.white)
                              : textSecondary,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (val) {
                        if (val) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedCategory = cat);
                        }
                      },
                      selectedColor: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.pillDark,
                      backgroundColor: cardBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? Colors.transparent : borderCol,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 18),

            // Notification List
            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(40),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 48,
                      color: textSecondary.withAlpha(120),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No notifications in this tab.',
                      style: GoogleFonts.lexend(
                        fontSize: 14,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...filtered.map((n) {
                final isRead = n['isRead'] as bool;
                final color = n['color'] as Color;

                return GestureDetector(
                  onTap: () {
                    setState(() => n['isRead'] = true);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isRead
                          ? cardBg
                          : (isDark
                              ? MatchaColors.surfaceCharcoal.withAlpha(250)
                              : Colors.white),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isRead
                            ? borderCol
                            : (isDark
                                ? MatchaColors.darkMatchaPrimary.withAlpha(120)
                                : MatchaColors.matchaPrimary.withAlpha(120)),
                        width: isRead ? 1.0 : 1.5,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: color.withAlpha(isDark ? 40 : 25),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            n['icon'] as IconData,
                            size: 20,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      n['title'] as String,
                                      style: GoogleFonts.lexend(
                                        fontSize: 13.5,
                                        fontWeight: isRead
                                            ? FontWeight.w600
                                            : FontWeight.w800,
                                        color: textPrimary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    n['time'] as String,
                                    style: GoogleFonts.lexend(
                                      fontSize: 10.5,
                                      color: textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                n['body'] as String,
                                style: GoogleFonts.lexend(
                                  fontSize: 12,
                                  color: textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
