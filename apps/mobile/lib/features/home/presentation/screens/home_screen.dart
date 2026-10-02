import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/syncra_top_bar.dart';
import '../../../habits/presentation/screens/focus_timer_screen.dart';
import '../../../habits/presentation/screens/streak_calendar_screen.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                  // 1. Unified Global Top Bar
                  const SyncraTopBar()
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 16),

                  // 2. Hero Sprint & Focus Bento Card
                  HeroSprintCard.fromSummary(
                    summary: summary,
                    isDark: isDark,
                    onStartSprint: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FocusTimerScreen(
                            habitTitle: summary.upcomingTaskTitle,
                          ),
                        ),
                      );
                    },
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 50.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 16),

                  // 3. Daily Goal & 7-Day Capsule Strip Widget (Tap to view streak radar)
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
                      .fadeIn(duration: 450.ms, delay: 100.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 16),

                  // 4. Interactive Bar Graph (Weekly Study & Focus Hours)
                  WeeklyStudyBarChartCard(isDark: isDark)
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 150.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 16),

                  // 5. Interactive Pie Chart (Subject / Coursework Distribution)
                  SubjectDistributionPieChartCard(isDark: isDark)
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 200.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 16),

                  // 6. Quick Study Tools Squircle Row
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
                      .fadeIn(duration: 450.ms, delay: 250.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 20),

                  // 7. 2x2 Bento Academic Command Grid
                  BentoAcademicGrid(
                    modules: summary.academicModules,
                    isDark: isDark,
                    onModuleTap: (module) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Accessing ${module.title} module',
                            style: GoogleFonts.lexend(),
                          ),
                          backgroundColor: MatchaColors.pillDark,
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 300.ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                  const SizedBox(height: 20),

                  // 8. Interactive Habit & Focus Sprints Card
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
                  )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 350.ms)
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              isDark
                  ? MatchaColors.darkMatchaPrimary
                  : MatchaColors.matchaPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Syncing your academic workspace...',
            style: GoogleFonts.lexend(
              fontSize: 14,
              color: isDark
                  ? MatchaColors.darkTextSecondary
                  : MatchaColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: isDark
                  ? MatchaColors.darkTextMuted
                  : MatchaColors.lightTextMuted,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load workspace',
              style: GoogleFonts.lexend(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? MatchaColors.darkTextPrimary
                    : MatchaColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.lexend(
                fontSize: 13,
                color: isDark
                    ? MatchaColors.darkTextSecondary
                    : MatchaColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
