import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../../../core/widgets/syncra_top_bar.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../providers/habits_provider.dart';
import '../providers/habits_state.dart';
import '../widgets/delete_confirmation_modal.dart';
import '../widgets/focus_timer_sheet.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/habit_velocity_spline_card.dart';
import '../widgets/habits_empty_state.dart';
import '../widgets/habits_pagination_bar.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final List<String> _filters = [
    'All',
    'Study',
    'Coding',
    'Assignment',
    'Revision',
    'Wellness',
    'Research',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openCreateHabitSheet(BuildContext context, String defaultCategory) {
    HabitFormSheet.show(
      context,
      initialHabit: null,
      onSave: ({
        required String title,
        required String category,
        required int durationMinutes,
      }) async {
        final success = await ref
            .read(habitsControllerProvider.notifier)
            .createHabit(
              title: title,
              category: category,
              durationMinutes: durationMinutes,
            );
        if (success && context.mounted) {
          // Also sync home controller summary
          ref.read(homeControllerProvider.notifier).refresh();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Habit sprint "$title" created',
                style: GoogleFonts.lexend(),
              ),
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? MatchaColors.darkMatchaPrimary
                  : MatchaColors.matchaDeep,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final habitsState = ref.watch(habitsControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    return Scaffold(
      backgroundColor: isDark ? MatchaColors.obsidian : MatchaColors.lightBg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(habitsControllerProvider.notifier).loadHabits();
            await ref.read(homeControllerProvider.notifier).refresh();
          },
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
                // 0. Unified Global Top Bar
                const SyncraTopBar(
                  customTitle: 'Habits',
                  customSubtitle: 'Daily Momentum',
                ),
                const SizedBox(height: 16),

                // 1. Header with Focus Timer & Add Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Habit & Focus Sprints',
                            style: AppTypography.bubbleHeading(
                              fontSize: 21,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Build consistent daily momentum',
                            style: AppTypography.lexendText(
                              fontSize: 12.5,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const InfoTooltipButton(
                          title: 'Habit & Focus Sprint System',
                          description:
                              'Syncra combines daily micro-habits with timed Pomodoro focus intervals to maintain academic velocity.',
                          bulletPoints: [
                            'Completed habits contribute to daily goal progress and +15 Sparks',
                            'Swipe left on any habit sprint to remove with confirmation',
                            'Tap any habit card to edit or customize durations',
                          ],
                          size: 19,
                        ),
                        const SizedBox(width: 6),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              FocusTimerSheet.show(
                                context,
                                onSessionCompleted: (duration, mode) {
                                  ref
                                      .read(homeControllerProvider.notifier)
                                      .logFocusSession(duration, mode);
                                },
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? MatchaColors.cardSurface
                                    : const Color(0xFFEFF5EA),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark
                                      ? MatchaColors.darkBorder
                                      : MatchaColors.lightBorder,
                                ),
                              ),
                              child: Icon(
                                Icons.timer_outlined,
                                color: isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaDeep,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              final currentCat = habitsState is HabitsLoaded
                                  ? habitsState.filter.category
                                  : 'Study';
                              _openCreateHabitSheet(
                                context,
                                currentCat == 'All' ? 'Study' : currentCat,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaPrimary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: (isDark
                                            ? MatchaColors.darkMatchaPrimary
                                            : MatchaColors.matchaPrimary)
                                        .withAlpha(80),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 2. Velocity Spline & Metric Capsules Card (Image 1 Inspired)
                if (habitsState is HabitsLoaded) ...[
                  HabitVelocitySplineCard(
                    totalHabits: habitsState.totalDaily,
                    completedHabits: habitsState.completedToday,
                    velocityPercentage: habitsState.velocityPercentage,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 16),
                ],

                // 3. Search & Filter Bar
                Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? MatchaColors.surfaceCharcoal
                        : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark
                          ? MatchaColors.darkBorder
                          : MatchaColors.lightBorder,
                    ),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (val) {
                      ref
                          .read(habitsControllerProvider.notifier)
                          .setSearchQuery(val);
                    },
                    style: GoogleFonts.lexend(
                      fontSize: 13.5,
                      color: textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search sprints by title or category...',
                      hintStyle: GoogleFonts.lexend(
                        fontSize: 13,
                        color: isDark
                            ? MatchaColors.darkTextMuted
                            : MatchaColors.lightTextMuted,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaDeep,
                      ),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                ref
                                    .read(habitsControllerProvider.notifier)
                                    .setSearchQuery('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 4. Horizontal Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((filter) {
                      final isSelected = habitsState is HabitsLoaded &&
                          habitsState.filter.category == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            filter,
                            style: GoogleFonts.lexend(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? (isDark
                                      ? MatchaColors.obsidian
                                      : Colors.white)
                                  : (isDark
                                      ? MatchaColors.darkTextSecondary
                                      : MatchaColors.lightTextSecondary),
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.pillDark,
                          backgroundColor: isDark
                              ? MatchaColors.surfaceCharcoal
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected
                                  ? Colors.transparent
                                  : (isDark
                                      ? MatchaColors.darkBorder
                                      : MatchaColors.lightBorder),
                            ),
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              ref
                                  .read(habitsControllerProvider.notifier)
                                  .setCategoryFilter(filter);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // 5. Habits List / Empty State / Loading State
                habitsState is HabitsLoading
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : habitsState is HabitsError
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                habitsState.message,
                                style: GoogleFonts.lexend(
                                  color: MatchaColors.alertDanger,
                                ),
                              ),
                            ),
                          )
                        : habitsState is HabitsLoaded
                            ? habitsState.pagedHabits.items.isEmpty
                                ? HabitsEmptyState(
                                    category: habitsState.filter.category,
                                    searchQuery:
                                        habitsState.filter.searchQuery,
                                    isDark: isDark,
                                    onAddNew: () => _openCreateHabitSheet(
                                      context,
                                      habitsState.filter.category == 'All'
                                          ? 'Study'
                                          : habitsState.filter.category,
                                    ),
                                    onAddTemplate: (title, category, duration) async {
                                      final success = await ref
                                          .read(habitsControllerProvider.notifier)
                                          .createHabit(
                                            title: title,
                                            category: category,
                                            durationMinutes: duration,
                                          );
                                      if (success && context.mounted) {
                                        ref.read(homeControllerProvider.notifier).refresh();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Habit "$title" created',
                                              style: GoogleFonts.lexend(),
                                            ),
                                            backgroundColor: isDark
                                                ? MatchaColors.darkMatchaPrimary
                                                : MatchaColors.matchaDeep,
                                          ),
                                        );
                                      }
                                    },
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // Swipe Tip Helper Label
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            bottom: 8, left: 4),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.swap_horiz_rounded,
                                              size: 14,
                                              color: isDark
                                                  ? MatchaColors.darkTextMuted
                                                  : MatchaColors.lightTextMuted,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Swipe right to delete • Swipe left to edit • Tap to view',
                                              style: GoogleFonts.lexend(
                                                fontSize: 11,
                                                color: isDark
                                                    ? MatchaColors.darkTextMuted
                                                    : MatchaColors.lightTextMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Habits ListView
                                      ListView.separated(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: habitsState
                                            .pagedHabits.items.length,
                                        separatorBuilder: (context, index) =>
                                            const SizedBox(height: 10),
                                        itemBuilder: (context, index) {
                                          final habit = habitsState
                                              .pagedHabits.items[index];
                                          return HabitCard(
                                            habit: habit,
                                            isDark: isDark,
                                            onToggle: () {
                                              ref
                                                  .read(
                                                      habitsControllerProvider
                                                          .notifier)
                                                  .toggleHabit(habit.id);
                                              ref
                                                  .read(
                                                      homeControllerProvider
                                                          .notifier)
                                                  .refresh();
                                            },
                                            onTap: () {
                                              HabitFormSheet.show(
                                                context,
                                                initialHabit: habit,
                                                onSave: ({
                                                  required category,
                                                  required durationMinutes,
                                                  required title,
                                                }) async {
                                                  final updated = habit.copyWith(
                                                    title: title,
                                                    category: category,
                                                    targetDurationMinutes:
                                                        durationMinutes,
                                                  );
                                                  await ref
                                                      .read(
                                                          habitsControllerProvider
                                                              .notifier)
                                                      .updateHabit(updated);
                                                  ref
                                                      .read(
                                                          homeControllerProvider
                                                              .notifier)
                                                      .refresh();
                                                },
                                                onDelete: () {
                                                  DeleteConfirmationModal.show(
                                                    context,
                                                    habitTitle: habit.title,
                                                    onConfirmDelete: () async {
                                                      await ref
                                                          .read(
                                                              habitsControllerProvider
                                                                  .notifier)
                                                          .deleteHabit(habit.id);
                                                      ref
                                                          .read(
                                                              homeControllerProvider
                                                                  .notifier)
                                                          .refresh();
                                                    },
                                                  );
                                                },
                                              );
                                            },
                                            onEdit: () {
                                              HabitFormSheet.show(
                                                context,
                                                initialHabit: habit,
                                                onSave: ({
                                                  required category,
                                                  required durationMinutes,
                                                  required title,
                                                }) async {
                                                  final updated = habit.copyWith(
                                                    title: title,
                                                    category: category,
                                                    targetDurationMinutes: durationMinutes,
                                                  );
                                                  await ref
                                                      .read(habitsControllerProvider.notifier)
                                                      .updateHabit(updated);
                                                  ref.read(homeControllerProvider.notifier).refresh();
                                                },
                                                onDelete: () {
                                                  DeleteConfirmationModal.show(
                                                    context,
                                                    habitTitle: habit.title,
                                                    onConfirmDelete: () async {
                                                      await ref
                                                          .read(habitsControllerProvider.notifier)
                                                          .deleteHabit(habit.id);
                                                      ref.read(homeControllerProvider.notifier).refresh();
                                                    },
                                                  );
                                                },
                                              );
                                            },
                                            onDelete: () async {
                                              final success = await ref
                                                  .read(
                                                      habitsControllerProvider
                                                          .notifier)
                                                  .deleteHabit(habit.id);
                                              ref
                                                  .read(
                                                      homeControllerProvider
                                                          .notifier)
                                                  .deleteHabit(habit.id);
                                              if (success && context.mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    duration: const Duration(seconds: 3),
                                                    content: Text(
                                                      'Sprint "${habit.title}" removed',
                                                      style: GoogleFonts.lexend(),
                                                    ),
                                                    action: SnackBarAction(
                                                      label: 'UNDO',
                                                      textColor: isDark
                                                          ? MatchaColors.darkMatchaAccent
                                                          : Colors.white,
                                                      onPressed: () async {
                                                        await ref
                                                            .read(habitsControllerProvider.notifier)
                                                            .restoreHabit(habit);
                                                        ref.read(homeControllerProvider.notifier).restoreHabit(habit);
                                                      },
                                                    ),
                                                    backgroundColor: isDark
                                                        ? MatchaColors.surfaceCharcoal
                                                        : MatchaColors.pillDark,
                                                    behavior: SnackBarBehavior.floating,
                                                  ),
                                                );
                                              }
                                              return success;
                                            },
                                          );
                                        },
                                      ),

                                      // 6. Pagination Bar
                                      HabitsPaginationBar(
                                        pagedHabits: habitsState.pagedHabits,
                                        isDark: isDark,
                                        onPageSelected: (targetPage) {
                                          ref
                                              .read(habitsControllerProvider
                                                  .notifier)
                                              .goToPage(targetPage);
                                        },
                                      ),
                                    ],
                                  )
                            : const SizedBox.shrink(),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
