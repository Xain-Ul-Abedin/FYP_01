import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/syncra_shimmer.dart';
import '../../../../core/widgets/syncra_top_bar.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../avatar/presentation/providers/avatar_provider.dart';
import '../../../avatar/presentation/widgets/profile_picture_picker_sheet.dart';
import '../../../avatar/presentation/widgets/student_avatar_widget.dart';
import '../../../habits/presentation/providers/habits_provider.dart';
import '../../../habits/presentation/screens/focus_timer_screen.dart';
import '../../../habits/presentation/screens/habits_screen.dart';
import '../../../habits/presentation/screens/streak_calendar_screen.dart';
import '../../../habits/presentation/widgets/habit_form_sheet.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../profile/presentation/providers/profile_state.dart';
import '../../../squads/presentation/screens/squads_screen.dart';
import 'docs_to_todo_screen.dart';
import 'schedule_parser_screen.dart';
import '../providers/home_provider.dart';
import '../widgets/bento_academic_grid.dart';
import '../widgets/daily_goal_card.dart';
import '../widgets/habit_list_card.dart';
import '../widgets/hero_sprint_card.dart';
import '../widgets/quick_action_modal.dart';
import '../widgets/quick_tools_row.dart';
import '../widgets/subject_distribution_pie_chart_card.dart';
import '../widgets/weekly_study_bar_chart_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final profileState = ref.watch(profileControllerProvider);
    final avatarState = ref.watch(avatarControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Resolve Student Demographics
    String studentName = 'Zain-Ul-Abedin';
    String university = 'Punjab Tianjin University of Technology';
    String major = 'Software Engineering Technology';
    String rollNo = '24-ST-038';
    String semester = '4th Semester';

    if (profileState is ProfileLoaded) {
      studentName = profileState.profile.name;
      university = profileState.profile.university;
      major = profileState.profile.major;
      rollNo = profileState.profile.rollNo;
      semester = profileState.profile.semester.isNotEmpty
          ? profileState.profile.semester
          : '4th Semester';
    } else if (authState is Authenticated) {
      studentName = authState.user.fullName;
      university = authState.user.university;
      major = authState.user.major;
      rollNo = authState.user.rollNo;
      semester = authState.user.batch.contains('Sem')
          ? authState.user.batch
          : '4th Semester';
    }

    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderColor = isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final brandGreen = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary;

    return Scaffold(
      backgroundColor: isDark ? MatchaColors.obsidian : MatchaColors.lightBg,
      body: SafeArea(
        bottom: false,
        child: homeState.when(
          initial: () => const _LoadingView(),
          loading: () => const _LoadingView(),
          error: (message) => _ErrorView(
            message: message,
            onRetry: () => ref.read(homeControllerProvider.notifier).refresh(),
          ),
          loaded: (summary) => RefreshIndicator(
            onRefresh: () => ref.read(homeControllerProvider.notifier).refresh(),
            color: isDark
                ? MatchaColors.darkMatchaPrimary
                : MatchaColors.matchaPrimary,
            backgroundColor:
                isDark ? MatchaColors.surfaceCharcoal : Colors.white,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Clean Top Bar
                  const SyncraTopBar(customTitle: 'Dashboard', customSubtitle: 'Study Workspace')
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 14),

                  // 2. Dedicated Student Dossier Banner (Greeting, University, Semester below top bar)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: borderColor, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(isDark ? 50 : 12),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => ProfilePicturePickerSheet.show(context),
                              child: Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  StudentAvatarWidget(
                                    config: avatarState.currentConfig,
                                    size: 48,
                                    showAura: true,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: brandGreen,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: cardBg, width: 1.5),
                                    ),
                                    child: const Icon(Icons.edit, size: 10, color: Colors.black),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back, ${studentName.split(' ').first}',
                                    style: AppTypography.bubbleHeading(
                                      fontSize: 18,
                                      color: textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    university,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.lexend(
                                      fontSize: 12,
                                      color: textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // Academic Tags Row
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: brandGreen.withAlpha(isDark ? 35 : 40),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: brandGreen.withAlpha(100)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.school_rounded, size: 12, color: brandGreen),
                                  const SizedBox(width: 4),
                                  Text(
                                    semester,
                                    style: GoogleFonts.lexend(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: brandGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: MatchaColors.royalIris.withAlpha(25),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: MatchaColors.royalIris.withAlpha(80)),
                              ),
                              child: Text(
                                major,
                                style: GoogleFonts.lexend(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: MatchaColors.royalIris,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isDark ? MatchaColors.cardSurface : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                rollNo,
                                style: GoogleFonts.lexend(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 50.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 16),

                  // 3. Hero Sprint & Focus Bento Card (Dynamic Task & Sprints Logic)
                  () {
                    final pendingHabit = summary.habits.where((h) => !h.isCompleted).firstOrNull;
                    final targetTask = pendingHabit?.title ??
                        (summary.upcomingTaskTitle.isNotEmpty
                            ? summary.upcomingTaskTitle
                            : 'Software Engineering Sprint');
                    final sprintTitle = summary.heroSprintTitle.isNotEmpty
                        ? summary.heroSprintTitle
                        : 'Deep Work Sprint';

                    return HeroSprintCard(
                      title: sprintTitle,
                      subtitle: 'Active Target: $targetTask (25 min block)',
                      isDark: isDark,
                      onStartSprint: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => FocusTimerScreen(
                              habitTitle: targetTask,
                              initialMinutes: 25,
                            ),
                          ),
                        );
                      },
                    );
                  }()
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 100.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 16),

                  // 4. Daily Goal & 7-Day Capsule Strip Widget (Tap to view streak radar)
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const StreakCalendarScreen(),
                        ),
                      );
                    },
                    child: DailyGoalCard.fromSummary(
                      summary: summary,
                      isDark: isDark,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 150.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 16),

                  // 5. Interactive Bar Graph (Weekly Study & Focus Hours)
                  WeeklyStudyBarChartCard(
                    isDark: isDark,
                    dailyHours: summary.dailyStudyHours,
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 200.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 16),

                  // 6. Interactive Pie Chart (Subject / Coursework Distribution)
                  SubjectDistributionPieChartCard(
                    isDark: isDark,
                    habits: summary.habits,
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 250.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 16),

                  // 7. Quick Study Tools Squircle Row
                  QuickToolsRow(
                    isDark: isDark,
                    onToolTap: (toolId) {
                      if (toolId == 'Focus Timer') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const FocusTimerScreen(),
                          ),
                        );
                      } else if (toolId == 'Doc Vault' || toolId == 'Ask via Link') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DocsToTodoScreen(),
                          ),
                        );
                      } else if (toolId == 'AI Summary') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ScheduleParserScreen(),
                          ),
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const FocusTimerScreen(),
                          ),
                        );
                      }
                    },
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 300.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 20),

                  // 8. 2x2 Bento Academic Command Grid
                  BentoAcademicGrid(
                    modules: summary.academicModules,
                    isDark: isDark,
                    onModuleTap: (module) {
                      if (module.id == 'm_01') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const HabitsScreen(),
                          ),
                        );
                      } else if (module.id == 'm_02') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ScheduleParserScreen(),
                          ),
                        );
                      } else if (module.id == 'm_03') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const StreakCalendarScreen(),
                          ),
                        );
                      } else if (module.id == 'm_04') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SquadsScreen(),
                          ),
                        );
                      }
                    },
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 350.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 20),

                  // 9. Interactive Habit & Focus Sprints Card (Full Action CRUD)
                  HabitListCard(
                    habits: summary.habits,
                    onToggle: (habitId) {
                      ref
                          .read(homeControllerProvider.notifier)
                          .toggleHabit(habitId);
                    },
                    onAddNew: () {
                      QuickActionModal.show(
                        context,
                        onAddHabit: (title, category, duration) {
                          ref
                              .read(homeControllerProvider.notifier)
                              .addHabit(title, category, duration);
                        },
                      );
                    },
                    onDelete: (habit) {
                      ref.read(homeControllerProvider.notifier).deleteHabit(habit.id);
                      ref.read(habitsControllerProvider.notifier).deleteHabit(habit.id);

                      ScaffoldMessenger.of(context).clearSnackBars();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          duration: const Duration(seconds: 3),
                          content: Text(
                            'Habit "${habit.title}" deleted',
                            style: GoogleFonts.lexend(fontSize: 13),
                          ),
                          action: SnackBarAction(
                            label: 'Undo',
                            textColor: isDark ? MatchaColors.darkMatchaAccent : MatchaColors.matchaPrimary,
                            onPressed: () {
                              ref.read(homeControllerProvider.notifier).restoreHabit(habit);
                              ref.read(habitsControllerProvider.notifier).restoreHabit(habit);
                            },
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    onEdit: (habit) {
                      HabitFormSheet.show(
                        context,
                        initialHabit: habit,
                        onSave: ({required title, required category, required durationMinutes}) {
                          ref.read(homeControllerProvider.notifier).updateHabit(habit.id, title, category, durationMinutes);
                          final updated = habit.copyWith(title: title, category: category, targetDurationMinutes: durationMinutes);
                          ref.read(habitsControllerProvider.notifier).updateHabit(updated);
                        },
                        onDelete: () {
                          ref.read(homeControllerProvider.notifier).deleteHabit(habit.id);
                          ref.read(habitsControllerProvider.notifier).deleteHabit(habit.id);
                        },
                      );
                    },
                    onTap: (habit) {
                      HabitFormSheet.show(
                        context,
                        initialHabit: habit,
                        onSave: ({required title, required category, required durationMinutes}) {
                          ref.read(homeControllerProvider.notifier).updateHabit(habit.id, title, category, durationMinutes);
                          final updated = habit.copyWith(title: title, category: category, targetDurationMinutes: durationMinutes);
                          ref.read(habitsControllerProvider.notifier).updateHabit(updated);
                        },
                        onDelete: () {
                          ref.read(homeControllerProvider.notifier).deleteHabit(habit.id);
                          ref.read(habitsControllerProvider.notifier).deleteHabit(habit.id);
                        },
                      );
                    },
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 400.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),

                  // Bottom padding for floating dock
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const SyncraHomeSkeleton();
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: isDark ? MatchaColors.darkTextMuted : MatchaColors.lightTextMuted,
            ),
            const SizedBox(height: 16),
            Text(
              'Offline Academic Mode Active',
              style: AppTypography.bubbleHeading(
                fontSize: 18,
                color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Local habit logs and timetable schedules are safely cached on your device.',
              textAlign: TextAlign.center,
              style: GoogleFonts.lexend(
                fontSize: 13,
                color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Retry Synchronization'),
            ),
          ],
        ),
      ),
    );
  }
}
