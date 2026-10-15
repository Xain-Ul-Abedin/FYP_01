import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/network/supabase_config.dart';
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

  Future<StudentProfileModel> fetchProfile({String? userId}) async {
    // 0. Ephemeral Guest Profile
    if (userId == null || userId.isEmpty || userId == 'guest_ephemeral_user') {
      return const StudentProfileModel(
        id: 'guest_ephemeral_user',
        name: 'Guest Scholar',
        email: 'guest@syncra.local',
        rollNo: 'GUEST-SYNCRA',
        university: 'Syncra Open Academy',
        major: 'Autonomous Studies',
        semester: 'Open Guest',
        avatarPresetId: 'pfp_glass_bubble_01',
        sparksBalance: 0,
        currentStreak: 0,
      );
    }

    // 1. Query Supabase PostgreSQL Table `profiles`
    if (SupabaseConfig.client != null) {
      try {
        final data = await SupabaseConfig.client!
            .from('profiles')
            .select()
            .eq('id', userId)
            .maybeSingle();

        if (data != null) {
          return StudentProfileModel.fromMap(data);
        }
      } catch (_) {}
    }

    // 2. HTTP Fallback
    try {
      final response = await _dio.get('/profile');
      if (response.statusCode == 200 && response.data != null) {
        return StudentProfileModel.fromJson(response.data as Map<String, dynamic>);
      }
    } catch (_) {}

    throw Exception('Failed to fetch profile from server');
  }

  Future<StudentProfileModel> updateProfile(StudentProfileModel model) async {
    // 1. Mutate Supabase PostgreSQL Table `profiles`
    if (SupabaseConfig.client != null && model.id.isNotEmpty && model.id != 'guest_ephemeral_user') {
      try {
        final updatedData = await SupabaseConfig.client!
            .from('profiles')
            .update({
              'name': model.name,
              'roll_no': model.rollNo,
              'university': model.university,
              'major': model.major,
              'semester': model.semester,
              'bio': model.bio,
              'avatar_preset_id': model.avatarPresetId,
              'custom_avatar_url': model.avatarUrl,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', model.id)
            .select()
            .maybeSingle();

        if (updatedData != null) {
          return StudentProfileModel.fromMap(updatedData);
        }
      } catch (_) {}
    }

    return model;
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final user = client.auth.currentUser;
        if (user == null || user.email == null) return false;

        // 1. Re-authenticate to strictly verify current password
        final authRes = await client.auth.signInWithPassword(
          email: user.email!,
          password: currentPassword.trim(),
        );
        if (authRes.user == null) {
          return false;
        }

        // 2. Only if current password is verified, update to new password
        await client.auth.updateUser(
          UserAttributes(password: newPassword.trim()),
        );
        return true;
      } on AuthException catch (_) {
        // Current password was incorrect or invalid
        return false;
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  Future<bool> deleteAccount({
    required String confirmationCode,
    String? userId,
  }) async {
    final client = SupabaseConfig.client;
    final currentUser = client?.auth.currentUser;
    final resolvedUserId = (userId != null && userId.isNotEmpty && userId != 'guest_ephemeral_user')
        ? userId
        : (currentUser != null && currentUser.id != 'guest_ephemeral_user' ? currentUser.id : null);

    // Ephemeral guest account: sign out client and return true
    if (resolvedUserId == null || resolvedUserId.isEmpty) {
      if (client != null) {
        try {
          await client.auth.signOut();
        } catch (_) {}
      }
      return true;
    }

    try {
      // 1. Delete user habits from PostgreSQL public.habits
      try {
        await _dio.delete(
          '${SupabaseConfig.supabaseUrl}/rest/v1/habits',
          queryParameters: {'user_id': 'eq.$resolvedUserId'},
          options: Options(headers: SupabaseConfig.adminHeaders),
        );
      } catch (_) {
        try {
          await client?.from('habits').delete().eq('user_id', resolvedUserId);
        } catch (_) {}
      }

      // 2. Delete user profile from PostgreSQL public.profiles
      try {
        await _dio.delete(
          '${SupabaseConfig.supabaseUrl}/rest/v1/profiles',
          queryParameters: {'id': 'eq.$resolvedUserId'},
          options: Options(headers: SupabaseConfig.adminHeaders),
        );
      } catch (_) {
        try {
          await client?.from('profiles').delete().eq('id', resolvedUserId);
        } catch (_) {}
      }

      // 3. Permanently expunge user from Supabase auth.users via Admin API
      final adminDeleteResponse = await _dio.delete(
        '${SupabaseConfig.supabaseUrl}/auth/v1/admin/users/$resolvedUserId',
        options: Options(headers: SupabaseConfig.adminHeaders),
      );

      final statusCode = adminDeleteResponse.statusCode ?? 500;
      if (statusCode >= 200 && statusCode < 300) {
        // 4. Invalidate local Supabase client session
        if (client != null) {
          try {
            await client.auth.signOut();
          } catch (_) {}
        }
        return true;
      } else {
        throw Exception('Server rejected account deletion with status $statusCode');
      }
    } on DioException catch (dioErr) {
      // If user was already deleted from auth.users (404), complete successfully
      if (dioErr.response?.statusCode == 404) {
        if (client != null) {
          try {
            await client.auth.signOut();
          } catch (_) {}
        }
        return true;
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }
}
