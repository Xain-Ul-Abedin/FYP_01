import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../home/data/models/habit_item_model.dart';
import '../../../home/domain/entities/habit_item.dart';
import '../../domain/entities/habit_filter.dart';
import '../../domain/entities/paged_habits.dart';

class HabitsLocalDataSource {
  static const String _kHabitsKey = 'syncra_habits_catalog_v2';

  Future<List<HabitItemModel>> _getStoredHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_kHabitsKey);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final list = json.decode(jsonStr) as List<dynamic>;
        return list
            .map((item) =>
                HabitItemModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    // Initial: clean empty list for fresh user/guest
    return <HabitItemModel>[];
  }

  Future<void> _saveHabits(List<HabitItemModel> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(habits.map((h) => h.toJson()).toList());
    await prefs.setString(_kHabitsKey, encoded);
  }

  Future<PagedHabits> getPagedHabits(HabitFilter filter) async {
    final allHabits = await _getStoredHabits();

    // 1. Filter by category
    var filtered = allHabits.where((h) {
      if (filter.category == 'All' || filter.category.isEmpty) {
        return true;
      }
      return h.category.toLowerCase() == filter.category.toLowerCase();
    }).toList();

    // 2. Filter by search query
    if (filter.searchQuery.trim().isNotEmpty) {
      final query = filter.searchQuery.trim().toLowerCase();
      filtered = filtered.where((h) {
        return h.title.toLowerCase().contains(query) ||
            h.category.toLowerCase().contains(query);
      }).toList();
    }

    final totalCount = filtered.length;
    final totalPages = (totalCount / filter.pageSize).ceil().clamp(1, 999);
    final currentPage = filter.page.clamp(1, totalPages);

    final startIndex = (currentPage - 1) * filter.pageSize;
    final endIndex = (startIndex + filter.pageSize).clamp(0, totalCount);

    final pagedItems = (startIndex < totalCount)
        ? filtered.sublist(startIndex, endIndex)
        : <HabitItemModel>[];

    return PagedHabits(
      items: pagedItems,
      currentPage: currentPage,
      totalPages: totalPages,
      totalCount: totalCount,
      hasNextPage: currentPage < totalPages,
      hasPrevPage: currentPage > 1,
    );
  }

  Future<List<HabitItem>> getAllHabits() async {
    return await _getStoredHabits();
  }

  Future<HabitItemModel> createHabit({
    required String title,
    required String category,
    required int durationMinutes,
  }) async {
    final allHabits = await _getStoredHabits();
    final newId = 'habit_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(999999)}';
    final newHabit = HabitItemModel(
      id: newId,
      title: title.trim(),
      category: category.trim(),
      isDone: false,
      streakDays: 0,
      targetDurationMinutes: durationMinutes,
      iconName: 'check',
    );

    allHabits.insert(0, newHabit);
    await _saveHabits(allHabits);
    return newHabit;
  }

  Future<HabitItemModel> updateHabit(HabitItem habit) async {
    final allHabits = await _getStoredHabits();
    final index = allHabits.indexWhere((h) => h.id == habit.id);
    final model = HabitItemModel.fromEntity(habit);

    if (index != -1) {
      allHabits[index] = model;
    } else {
      allHabits.insert(0, model);
    }

    await _saveHabits(allHabits);
    return model;
  }

  Future<bool> deleteHabit(String id) async {
    final allHabits = await _getStoredHabits();
    final initialLength = allHabits.length;
    allHabits.removeWhere((h) => h.id == id);
    if (allHabits.length != initialLength) {
      await _saveHabits(allHabits);
      return true;
    }
    return false;
  }

  Future<HabitItemModel> toggleHabit(String id) async {
    final allHabits = await _getStoredHabits();
    final index = allHabits.indexWhere((h) => h.id == id);
    if (index != -1) {
      final current = allHabits[index];
      final isNowDone = !current.isDone;
      final toggled = current.copyWith(
        isDone: isNowDone,
        streakDays: isNowDone ? current.streakDays + 1 : current.streakDays,
      );
      allHabits[index] = HabitItemModel.fromEntity(toggled);
      await _saveHabits(allHabits);
      return allHabits[index];
    }
    throw Exception('Habit with id $id not found');
  }
}
