import '../../domain/entities/student_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/student_user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<StudentUser> login({
    required String email,
    required String password,
  }) async {
    final userModel = await remoteDataSource.login(email: email, password: password);
    await localDataSource.saveUser(userModel);
    return userModel;
  }

  @override
  Future<StudentUser> register({
    required String name,
    required String email,
    required String rollNo,
    required String university,
    required String major,
    required String password,
  }) async {
    final userModel = await remoteDataSource.register(
      name: name,
      email: email,
      rollNo: rollNo,
      university: university,
      major: major,
      password: password,
    );
    await localDataSource.saveUser(userModel);
    return userModel;
  }

  @override
  Future<void> sendOtp({required String email}) async {
    await remoteDataSource.sendOtp(email: email);
  }

  @override
  Future<StudentUser> verifyOtp({
    required String email,
    required String code,
  }) async {
    final userModel = await remoteDataSource.verifyOtp(email: email, code: code);
    await localDataSource.saveUser(userModel);
    return userModel;
  }

  @override
  Future<void> forgotPassword({
    required String email,
    required String newPassword,
    required String resetCode,
  }) async {
    await remoteDataSource.forgotPassword(
      email: email,
      newPassword: newPassword,
      resetCode: resetCode,
    );
  }

  @override
  Future<StudentUser?> getCurrentUser() async {
    return await localDataSource.getUser();
  }

  @override
  Future<StudentUser> continueAsGuest() async {
    final guestUser = StudentUserModel.fromEntity(StudentUser.guest());
    await localDataSource.saveUser(guestUser);
    return guestUser;
  }

  @override
  Future<void> logout() async {
    await localDataSource.clearUser();
  }
}
