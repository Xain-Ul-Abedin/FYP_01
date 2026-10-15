import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_session_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final sessionModel = await remoteDataSource.login(email: email, password: password);
    await localDataSource.saveSession(sessionModel);
    return sessionModel;
  }

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String rollNo,
    required String university,
    required String major,
    required String password,
    int? semester,
    String? bio,
    String? gender,
    String? dob,
    String? phoneNumber,
  }) async {
    final sessionModel = await remoteDataSource.register(
      name: name,
      email: email,
      rollNo: rollNo,
      university: university,
      major: major,
      password: password,
      semester: semester,
      bio: bio,
      gender: gender,
      dob: dob,
      phoneNumber: phoneNumber,
    );
    await localDataSource.saveSession(sessionModel);
    return sessionModel;
  }

  @override
  Future<void> sendOtp({required String email}) async {
    await remoteDataSource.sendOtp(email: email);
  }

  @override
  Future<AuthSession> verifyOtp({
    required String email,
    required String code,
  }) async {
    final sessionModel = await remoteDataSource.verifyOtp(email: email, code: code);
    await localDataSource.saveSession(sessionModel);
    return sessionModel;
  }

  @override
  Future<void> forgotPassword({
    required String email,
  }) async {
    await remoteDataSource.forgotPassword(email: email);
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
    required String resetCode,
  }) async {
    await remoteDataSource.resetPassword(
      email: email,
      newPassword: newPassword,
      resetCode: resetCode,
    );
  }

  @override
  Future<AuthSession?> getActiveSession() async {
    return await localDataSource.getSession();
  }

  @override
  Future<AuthSession> refreshSession({
    required String refreshToken,
  }) async {
    final refreshedModel = await remoteDataSource.refreshSession(refreshToken: refreshToken);
    await localDataSource.saveSession(refreshedModel);
    return refreshedModel;
  }

  @override
  Future<AuthSession> continueAsGuest() async {
    final guestSession = AuthSessionModel.fromEntity(AuthSession.guest());
    await localDataSource.saveSession(guestSession);
    return guestSession;
  }

  @override
  Future<void> logout() async {
    await localDataSource.clearSession();
  }
}
