import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../providers/home_provider.dart';
import '../widgets/streak_status_bar.dart';
import '../widgets/hero_sprint_card.dart';
import '../widgets/daily_goal_card.dart';
import '../widgets/quick_tools_row.dart';
import '../widgets/bento_academic_grid.dart';
import '../widgets/habit_list_card.dart';
import '../widgets/quick_action_modal.dart';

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
                  // 1. Streak & Profile Header Bar
                  StreakStatusBar.fromSummary(
                    summary: summary,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 16),

                  // 2. Hero Sprint & Focus Bento Card (Curved Organic Bands)
                  HeroSprintCard.fromSummary(
                    summary: summary,
                    isDark: isDark,
                    onStartSprint: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Focus Sprint started for ${summary.upcomingTaskTitle}!',
                            style: GoogleFonts.lexend(),
                          ),
                          backgroundColor: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // 3. Daily Goal & 7-Day Capsule Strip Widget
                  DailyGoalCard.fromSummary(
                    summary: summary,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 16),

                  // 4. Quick Study Tools Squircle Row
                  QuickToolsRow(
                    isDark: isDark,
                    onToolTap: (toolId) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Opening $toolId...',
                            style: GoogleFonts.lexend(),
                          ),
                          backgroundColor: MatchaColors.pillDark,
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // 5. 2x2 Bento Academic Command Grid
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
                  ),
                  const SizedBox(height: 20),

                  // 6. Interactive Habit & Focus Sprints Card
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
                  ),

                  // Bottom padding so content is not obscured by floating navigation bar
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
