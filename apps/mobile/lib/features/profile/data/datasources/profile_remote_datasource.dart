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

  Future<bool> deleteAccount({required String confirmationCode}) async {
    if (SupabaseConfig.client != null) {
      try {
        final user = SupabaseConfig.client!.auth.currentUser;
        if (user != null) {
          await SupabaseConfig.client!.from('profiles').delete().eq('id', user.id);
          await SupabaseConfig.client!.auth.signOut();
        }
        return true;
      } catch (_) {}
    }
    return true;
  }
}
