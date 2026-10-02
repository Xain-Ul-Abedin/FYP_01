import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student_user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveToken(String token);
  Future<String?> getToken();
  Future<void> deleteToken();

  Future<void> saveUser(StudentUserModel user);
  Future<StudentUserModel?> getUser();
  Future<void> clearUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;
  final SharedPreferences sharedPreferences;

  static const String _keyToken = 'syncra_auth_jwt_token';
  static const String _keyUser = 'syncra_user_profile_cache';

  AuthLocalDataSourceImpl({
    required this.secureStorage,
    required this.sharedPreferences,
  });

  @override
  Future<void> saveToken(String token) async {
    await secureStorage.write(key: _keyToken, value: token);
  }

  @override
  Future<String?> getToken() async {
    return await secureStorage.read(key: _keyToken);
  }

  @override
  Future<void> deleteToken() async {
    await secureStorage.delete(key: _keyToken);
  }

  @override
  Future<void> saveUser(StudentUserModel user) async {
    final userJson = jsonEncode(user.toJson());
    await sharedPreferences.setString(_keyUser, userJson);
    if (user.token.isNotEmpty) {
      await saveToken(user.token);
    }
  }

  @override
  Future<StudentUserModel?> getUser() async {
    final userStr = sharedPreferences.getString(_keyUser);
    if (userStr != null && userStr.isNotEmpty) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(userStr);
        final token = await getToken();
        if (token != null) {
          decoded['token'] = token;
        }
        return StudentUserModel.fromJson(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> clearUser() async {
    await sharedPreferences.remove(_keyUser);
    await deleteToken();
  }
}
