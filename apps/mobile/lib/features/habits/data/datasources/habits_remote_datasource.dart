import 'package:dio/dio.dart';
import '../../../home/data/models/habit_item_model.dart';
import '../../domain/entities/habit_filter.dart';
import '../../domain/entities/paged_habits.dart';

class HabitsRemoteDataSource {
  final Dio _dio;

  HabitsRemoteDataSource({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'http://localhost:3000/api',
                connectTimeout: const Duration(seconds: 4),
                receiveTimeout: const Duration(seconds: 4),
              ),
            );

  Future<PagedHabits> getPagedHabits(HabitFilter filter) async {
    final response = await _dio.get('/habits', queryParameters: {
      'page': filter.page,
      'limit': filter.pageSize,
      'category': filter.category,
      'search': filter.searchQuery,
      'sort': filter.sortBy,
    });

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final list = (data['items'] as List<dynamic>?) ?? [];
      final items = list
          .map((item) =>
              HabitItemModel.fromJson(item as Map<String, dynamic>))
          .toList();

      return PagedHabits(
        items: items,
        currentPage: data['currentPage'] as int? ?? filter.page,
        totalPages: data['totalPages'] as int? ?? 1,
        totalCount: data['totalCount'] as int? ?? items.length,
        hasNextPage: data['hasNextPage'] as bool? ?? false,
        hasPrevPage: data['hasPrevPage'] as bool? ?? false,
      );
    }
    throw Exception('Failed to load paged habits from remote server');
  }

  Future<HabitItemModel> createHabit({
    required String title,
    required String category,
    required int durationMinutes,
  }) async {
    final response = await _dio.post('/habits', data: {
      'title': title,
      'category': category,
      'durationMinutes': durationMinutes,
    });
    if (response.statusCode == 200 || response.statusCode == 201) {
      return HabitItemModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create habit remotely');
  }

  Future<HabitItemModel> updateHabit(HabitItemModel habit) async {
    final response = await _dio.put('/habits/${habit.id}', data: habit.toJson());
    if (response.statusCode == 200 && response.data != null) {
      return HabitItemModel.fromJson(response.data as Map<String, dynamic>);
    }
    return habit;
  }

  Future<bool> deleteHabit(String id) async {
    final response = await _dio.delete('/habits/$id');
    return response.statusCode == 200;
  }

  Future<HabitItemModel> toggleHabit(String id) async {
    final response = await _dio.post('/student/habits/toggle', data: {
      'habitId': id,
    });
    if (response.statusCode == 200 && response.data != null) {
      return HabitItemModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Failed to toggle habit remotely');
  }
}
