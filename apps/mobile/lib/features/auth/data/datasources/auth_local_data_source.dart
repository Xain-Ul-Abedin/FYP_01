import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_session_model.dart';
import '../models/student_user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveSession(AuthSessionModel session);
  Future<AuthSessionModel?> getSession();
  Future<void> clearSession();

  Future<void> saveTokens({required String accessToken, required String refreshToken});
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> clearTokens();

  Future<void> saveUser(StudentUserModel user);
  Future<StudentUserModel?> getUser();
  Future<void> clearUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;
  final SharedPreferences sharedPreferences;

  static const String _keyAccessToken = 'syncra_auth_access_token';
  static const String _keyRefreshToken = 'syncra_auth_refresh_token';
  static const String _keySession = 'syncra_auth_session_data';
  static const String _keyUser = 'syncra_user_profile_cache';

  AuthLocalDataSourceImpl({
    required this.secureStorage,
    required this.sharedPreferences,
  });

  @override
  Future<void> saveSession(AuthSessionModel session) async {
    // Ephemeral guest sessions are in-memory only and never persisted to storage
    if (session.user.isGuest) {
      return;
    }

    await saveTokens(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );
    final sessionJson = jsonEncode(session.toJson());
    await sharedPreferences.setString(_keySession, sessionJson);
    if (session.user is StudentUserModel) {
      await saveUser(session.user as StudentUserModel);
    } else {
      await saveUser(StudentUserModel.fromEntity(session.user));
    }
  }

  @override
  Future<AuthSessionModel?> getSession() async {
    final sessionStr = sharedPreferences.getString(_keySession);
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();

    if (sessionStr != null && sessionStr.isNotEmpty) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(sessionStr);
        if (accessToken != null && accessToken.isNotEmpty) {
          decoded['accessToken'] = accessToken;
        }
        if (refreshToken != null && refreshToken.isNotEmpty) {
          decoded['refreshToken'] = refreshToken;
        }
        final session = AuthSessionModel.fromJson(decoded);
        if (session.user.isGuest) {
          return null;
        }
        return session;
      } catch (_) {
        return null;
      }
    } else if (accessToken != null && accessToken.isNotEmpty) {
      final user = await getUser();
      if (user != null && !user.isGuest) {
        return AuthSessionModel(
          accessToken: accessToken,
          refreshToken: refreshToken ?? '',
          expiresAt: DateTime.now().add(const Duration(days: 7)),
          issuedAt: DateTime.now(),
          user: user,
        );
      }
    }
    return null;
  }

  @override
  Future<void> clearSession() async {
    await sharedPreferences.remove(_keySession);
    await sharedPreferences.remove(_keyUser);
    await clearTokens();
  }

  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await secureStorage.write(key: _keyAccessToken, value: accessToken);
    await secureStorage.write(key: _keyRefreshToken, value: refreshToken);
  }

  @override
  Future<String?> getAccessToken() async {
    return await secureStorage.read(key: _keyAccessToken);
  }

  @override
  Future<String?> getRefreshToken() async {
    return await secureStorage.read(key: _keyRefreshToken);
  }

  @override
  Future<void> clearTokens() async {
    await secureStorage.delete(key: _keyAccessToken);
    await secureStorage.delete(key: _keyRefreshToken);
  }

  @override
  Future<void> saveUser(StudentUserModel user) async {
    if (user.isGuest) return;
    final userJson = jsonEncode(user.toJson());
    await sharedPreferences.setString(_keyUser, userJson);
  }

  @override
  Future<StudentUserModel?> getUser() async {
    final userStr = sharedPreferences.getString(_keyUser);
    if (userStr != null && userStr.isNotEmpty) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(userStr);
        final user = StudentUserModel.fromJson(decoded);
        if (user.isGuest) return null;
        return user;
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> clearUser() async {
    await sharedPreferences.remove(_keyUser);
  }
}
