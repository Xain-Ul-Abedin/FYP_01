import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../providers/habits_provider.dart';
import '../providers/habits_state.dart';
import '../widgets/delete_confirmation_modal.dart';
import '../widgets/focus_timer_sheet.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_form_sheet.dart';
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
                // 1. Header with Focus Timer & Add Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Habit & Focus Sprints',
                          style: GoogleFonts.lexend(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Build consistent daily momentum',
                          style: GoogleFonts.lexend(
                            fontSize: 13,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Row(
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
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'Launch Focus Timer',
                          icon: Icon(
                            Icons.timer_outlined,
                            color: isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaPrimary,
                            size: 24,
                          ),
                          onPressed: () {
                            FocusTimerSheet.show(
                              context,
                              onSessionCompleted: (duration, mode) {
                                ref
                                    .read(homeControllerProvider.notifier)
                                    .logFocusSession(duration, mode);
                              },
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'Create New Habit Sprint',
                          icon: Icon(
                            Icons.add_circle_rounded,
                            color: isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaPrimary,
                            size: 28,
                          ),
                          onPressed: () {
                            final currentCat = habitsState is HabitsLoaded
                                ? habitsState.filter.category
                                : 'Study';
                            _openCreateHabitSheet(
                              context,
                              currentCat == 'All' ? 'Study' : currentCat,
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 2. Streamlined Daily Velocity & Sparks Momentum Bar (No Bulky Shield Card)
                if (habitsState is HabitsLoaded) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                MatchaColors.surfaceCharcoal,
                                MatchaColors.cardSurface,
                              ]
                            : [
                                MatchaColors.lightCard,
                                MatchaColors.lightCardAccent.withAlpha(100),
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isDark
                            ? MatchaColors.darkBorder
                            : MatchaColors.lightBorder,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          icon: Icons.local_fire_department_rounded,
                          iconColor: const Color(0xFFFF7A00),
                          value: '${habitsState.currentStreak} Days',
                          label: 'Active Streak',
                          isDark: isDark,
                        ),
                        Container(
                          height: 32,
                          width: 1,
                          color: isDark
                              ? MatchaColors.darkBorder
                              : MatchaColors.lightBorder,
                        ),
                        _buildStatItem(
                          icon: Icons.track_changes_rounded,
                          iconColor: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep,
                          value: '${habitsState.velocityPercentage}%',
                          label: 'Daily Velocity',
                          isDark: isDark,
                        ),
                        Container(
                          height: 32,
                          width: 1,
                          color: isDark
                              ? MatchaColors.darkBorder
                              : MatchaColors.lightBorder,
                        ),
                        _buildStatItem(
                          icon: Icons.bolt_rounded,
                          iconColor: const Color(0xFFF59E0B),
                          value: '${habitsState.sparksBalance}',
                          label: 'Sparks',
                          isDark: isDark,
                        ),
                      ],
                    ),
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
                                              Icons.swipe_left_rounded,
                                              size: 14,
                                              color: isDark
                                                  ? MatchaColors.darkTextMuted
                                                  : MatchaColors.lightTextMuted,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Swipe left on any habit to remove',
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
                                                  .refresh();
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

  Widget _buildStatItem({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required bool isDark,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.lexend(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isDark
                ? MatchaColors.darkTextPrimary
                : MatchaColors.lightTextPrimary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.lexend(
            fontSize: 11,
            color: isDark
                ? MatchaColors.darkTextSecondary
                : MatchaColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}
