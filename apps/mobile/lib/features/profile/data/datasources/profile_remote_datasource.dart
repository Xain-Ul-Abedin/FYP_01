import 'package:dio/dio.dart';
import '../models/student_profile_model.dart';

class ProfileRemoteDataSource {
  final Dio _dio;

  ProfileRemoteDataSource({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'http://localhost:3000/api',
                connectTimeout: const Duration(seconds: 4),
                receiveTimeout: const Duration(seconds: 4),
              ),
            );

  Future<StudentProfileModel> fetchProfile() async {
    final response = await _dio.get('/profile');
    if (response.statusCode == 200 && response.data != null) {
      return StudentProfileModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Failed to fetch profile from server');
  }

  Future<StudentProfileModel> updateProfile(StudentProfileModel model) async {
    final response = await _dio.put('/profile', data: model.toJson());
    if (response.statusCode == 200 && response.data != null) {
      return StudentProfileModel.fromJson(response.data as Map<String, dynamic>);
    }
    return model;
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _dio.post('/profile/change-password', data: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
    return response.statusCode == 200;
  }

  Future<bool> deleteAccount({required String confirmationCode}) async {
    final response = await _dio.post('/profile/delete-account', data: {
      'confirmationCode': confirmationCode,
    });
    return response.statusCode == 200;
  }
}
