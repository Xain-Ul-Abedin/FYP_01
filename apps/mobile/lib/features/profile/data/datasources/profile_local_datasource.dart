import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/student_profile.dart';
import '../models/student_profile_model.dart';

class ProfileLocalDataSource {
  static const String _kProfileKey = 'syncra_student_profile_v1';

  String _getUserKey(String? userId) {
    if (userId == null || userId.isEmpty) return _kProfileKey;
    return 'syncra_user_${userId}_profile';
  }

  Future<StudentProfileModel> getProfile({String? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getUserKey(userId);
    final jsonStr = prefs.getString(key);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final decoded = json.decode(jsonStr) as Map<String, dynamic>;
        return StudentProfileModel.fromJson(decoded);
      } catch (_) {}
    }

    // Default based on identity
    StudentProfileModel fallback;
    if (userId == 'usr_ptut_042' || userId == 'demo') {
      fallback = StudentProfileModel.fromEntity(StudentProfile.demo());
    } else if (userId == 'guest_ephemeral_user' || userId == 'guest') {
      fallback = StudentProfileModel.fromEntity(StudentProfile.guest());
    } else {
      fallback = StudentProfileModel.fromEntity(StudentProfile.guest());
    }

    await saveProfile(fallback, userId: userId);
    return fallback;
  }

  Future<void> saveProfile(StudentProfileModel profile, {String? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getUserKey(userId ?? profile.id);
    final encoded = json.encode(profile.toJson());
    await prefs.setString(key, encoded);
    // Also update global fallback for fast lookups
    await prefs.setString(_kProfileKey, encoded);
  }

  Future<void> clearProfile({String? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getUserKey(userId);
    await prefs.remove(key);
    if (userId == null) {
      await prefs.remove(_kProfileKey);
    }
  }
}
