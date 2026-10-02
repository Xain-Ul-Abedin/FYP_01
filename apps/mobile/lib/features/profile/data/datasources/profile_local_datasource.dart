import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/student_profile.dart';
import '../models/student_profile_model.dart';

class ProfileLocalDataSource {
  static const String _kProfileKey = 'syncra_student_profile_v1';

  Future<StudentProfileModel> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_kProfileKey);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final decoded = json.decode(jsonStr) as Map<String, dynamic>;
        return StudentProfileModel.fromJson(decoded);
      } catch (_) {
        // fallback
      }
    }
    final initial = StudentProfileModel.fromEntity(StudentProfile.initial());
    await saveProfile(initial);
    return initial;
  }

  Future<void> saveProfile(StudentProfileModel profile) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(profile.toJson());
    await prefs.setString(_kProfileKey, encoded);
  }

  Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kProfileKey);
  }
}
