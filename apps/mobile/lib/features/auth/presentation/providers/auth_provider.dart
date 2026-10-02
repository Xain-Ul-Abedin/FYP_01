import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/auth_local_data_source.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/services/session_manager.dart';
import '../../domain/usecases/check_session_usecase.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/guest_login_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/refresh_session_usecase.dart';
import '../../domain/usecases/register_student_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import 'auth_state.dart';

// 1. Dependency Injection - Infrastructure & Data
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main()');
});

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
});

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSourceImpl(
    secureStorage: ref.watch(secureStorageProvider),
    sharedPreferences: ref.watch(sharedPreferencesProvider),
  );
});

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(dio: ref.watch(dioProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
  );
});

// 2. Dependency Injection - Business Logic Layer (BLL Use Cases)
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

final registerStudentUseCaseProvider = Provider<RegisterStudentUseCase>((ref) {
  return RegisterStudentUseCase(ref.watch(authRepositoryProvider));
});

final sendOtpUseCaseProvider = Provider<SendOtpUseCase>((ref) {
  return SendOtpUseCase(ref.watch(authRepositoryProvider));
});

final verifyOtpUseCaseProvider = Provider<VerifyOtpUseCase>((ref) {
  return VerifyOtpUseCase(ref.watch(authRepositoryProvider));
});

final forgotPasswordUseCaseProvider = Provider<ForgotPasswordUseCase>((ref) {
  return ForgotPasswordUseCase(ref.watch(authRepositoryProvider));
});

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>((ref) {
  return ResetPasswordUseCase(ref.watch(authRepositoryProvider));
});

final checkSessionUseCaseProvider = Provider<CheckSessionUseCase>((ref) {
  return CheckSessionUseCase(ref.watch(authRepositoryProvider));
});

final refreshSessionUseCaseProvider = Provider<RefreshSessionUseCase>((ref) {
  return RefreshSessionUseCase(ref.watch(authRepositoryProvider));
});

final guestLoginUseCaseProvider = Provider<GuestLoginUseCase>((ref) {
  return GuestLoginUseCase(ref.watch(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
});

final sessionManagerProvider = Provider<SessionManager>((ref) {
  return SessionManager(ref.watch(authRepositoryProvider));
});

// 3. Auth Controller (Presentation State Notifier)
class AuthController extends StateNotifier<AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterStudentUseCase _registerUseCase;
  final SendOtpUseCase _sendOtpUseCase;
  final VerifyOtpUseCase _verifyOtpUseCase;
  final ForgotPasswordUseCase _forgotPasswordUseCase;
  final ResetPasswordUseCase _resetPasswordUseCase;
  final CheckSessionUseCase _checkSessionUseCase;
  final GuestLoginUseCase _guestLoginUseCase;
  final LogoutUseCase _logoutUseCase;
  final SessionManager _sessionManager;

  AuthController({
    required LoginUseCase loginUseCase,
    required RegisterStudentUseCase registerUseCase,
    required SendOtpUseCase sendOtpUseCase,
    required VerifyOtpUseCase verifyOtpUseCase,
    required ForgotPasswordUseCase forgotPasswordUseCase,
    required ResetPasswordUseCase resetPasswordUseCase,
    required CheckSessionUseCase checkSessionUseCase,
    required GuestLoginUseCase guestLoginUseCase,
    required LogoutUseCase logoutUseCase,
    required SessionManager sessionManager,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _sendOtpUseCase = sendOtpUseCase,
        _verifyOtpUseCase = verifyOtpUseCase,
        _forgotPasswordUseCase = forgotPasswordUseCase,
        _resetPasswordUseCase = resetPasswordUseCase,
        _checkSessionUseCase = checkSessionUseCase,
        _guestLoginUseCase = guestLoginUseCase,
        _logoutUseCase = logoutUseCase,
        _sessionManager = sessionManager,
        super(const AuthInitial()) {
    checkActiveSession();
  }

  /// App Launch Session Verification
  Future<void> checkActiveSession() async {
    try {
      final session = await _checkSessionUseCase();
      if (session != null && !session.isExpired) {
        _sessionManager.updateSession(session);
        state = Authenticated(session);
      } else {
        state = const Unauthenticated();
      }
    } catch (_) {
      state = const Unauthenticated();
    }
  }

  /// Student Login
  Future<bool> login(String email, String password) async {
    state = const AuthLoading('Signing in...');
    try {
      final session = await _loginUseCase(email: email, password: password);
      _sessionManager.updateSession(session);
      state = Authenticated(session);
      return true;
    } catch (e) {
      state = AuthError(e.toString());
      return false;
    }
  }

  /// Effortless Student Registration
  Future<bool> register({
    required String name,
    required String email,
    required String rollNo,
    required String university,
    required String major,
    required String password,
  }) async {
    state = const AuthLoading('Creating your student profile...');
    try {
      final session = await _registerUseCase(
        RegisterStudentParams(
          name: name,
          email: email,
          rollNo: rollNo,
          university: university,
          major: major,
          password: password,
        ),
      );
      _sessionManager.updateSession(session);
      state = Authenticated(session);
      return true;
    } catch (e) {
      state = AuthError(e.toString());
      return false;
    }
  }

  /// Dispatch OTP Code
  Future<bool> sendOtp(String email) async {
    state = const AuthLoading('Sending verification code...');
    try {
      await _sendOtpUseCase(email: email);
      state = AuthOtpPending(email: email);
      return true;
    } catch (e) {
      state = AuthError(e.toString());
      return false;
    }
  }

  /// Verify OTP Code
  Future<bool> verifyOtp(String email, String code) async {
    state = const AuthLoading('Verifying code...');
    try {
      final session = await _verifyOtpUseCase(email: email, code: code);
      _sessionManager.updateSession(session);
      state = Authenticated(session);
      return true;
    } catch (e) {
      state = AuthError(e.toString());
      return false;
    }
  }

  /// Forgot Password Request
  Future<bool> forgotPassword(String email) async {
    state = const AuthLoading('Submitting reset request...');
    try {
      await _forgotPasswordUseCase(email: email);
      state = AuthOtpPending(email: email);
      return true;
    } catch (e) {
      state = AuthError(e.toString());
      return false;
    }
  }

  /// Reset Password Confirmation
  Future<bool> resetPassword({
    required String email,
    required String newPassword,
    required String resetCode,
  }) async {
    state = const AuthLoading('Updating password...');
    try {
      await _resetPasswordUseCase(
        email: email,
        newPassword: newPassword,
        resetCode: resetCode,
      );
      state = const Unauthenticated();
      return true;
    } catch (e) {
      state = AuthError(e.toString());
      return false;
    }
  }

  /// Instant Guest Scholar Session
  Future<void> continueAsGuest() async {
    state = const AuthLoading('Initializing guest workspace...');
    try {
      final guestSession = await _guestLoginUseCase();
      _sessionManager.updateSession(guestSession);
      state = Authenticated(guestSession);
    } catch (e) {
      final fallback = AuthSession.guest();
      state = Authenticated(fallback);
    }
  }

  /// Secure Sign Out
  Future<void> logout() async {
    await _logoutUseCase();
    _sessionManager.clearSession();
    state = const Unauthenticated();
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    loginUseCase: ref.watch(loginUseCaseProvider),
    registerUseCase: ref.watch(registerStudentUseCaseProvider),
    sendOtpUseCase: ref.watch(sendOtpUseCaseProvider),
    verifyOtpUseCase: ref.watch(verifyOtpUseCaseProvider),
    forgotPasswordUseCase: ref.watch(forgotPasswordUseCaseProvider),
    resetPasswordUseCase: ref.watch(resetPasswordUseCaseProvider),
    checkSessionUseCase: ref.watch(checkSessionUseCaseProvider),
    guestLoginUseCase: ref.watch(guestLoginUseCaseProvider),
    logoutUseCase: ref.watch(logoutUseCaseProvider),
    sessionManager: ref.watch(sessionManagerProvider),
  );
});
