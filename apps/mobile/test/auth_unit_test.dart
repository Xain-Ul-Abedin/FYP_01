import 'package:flutter_test/flutter_test.dart';
import 'package:syncra_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:syncra_mobile/features/auth/data/models/student_user_model.dart';
import 'package:syncra_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:syncra_mobile/features/auth/domain/entities/student_user.dart';
import 'package:syncra_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:syncra_mobile/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:syncra_mobile/features/auth/domain/usecases/guest_login_usecase.dart';
import 'package:syncra_mobile/features/auth/domain/usecases/login_usecase.dart';
import 'package:syncra_mobile/features/auth/domain/usecases/logout_usecase.dart';
import 'package:syncra_mobile/features/auth/domain/usecases/register_student_usecase.dart';
import 'package:syncra_mobile/features/auth/domain/usecases/send_otp_usecase.dart';
import 'package:syncra_mobile/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:syncra_mobile/features/auth/domain/validators/auth_validators.dart';

// Mock AuthRepository for BLL Testing
class MockAuthRepository implements AuthRepository {
  AuthSession? mockSession;
  bool otpSent = false;
  bool passwordReset = false;
  bool loggedOut = false;

  @override
  Future<AuthSession> login({required String email, required String password}) async {
    final session = AuthSession(
      accessToken: 'access_mock_123',
      refreshToken: 'refresh_mock_123',
      issuedAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 7)),
      user: StudentUser(
        id: 'u-101',
        name: 'Zain-Ul-Abedin',
        email: email,
        rollNo: '24-ST-038',
        university: 'Punjab Tianjin University of Technology',
        major: 'Software Engineering Technology',
        isVerified: true,
      ),
    );
    mockSession = session;
    return session;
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
    final session = AuthSession(
      accessToken: 'access_pending_123',
      refreshToken: 'refresh_pending_123',
      issuedAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 7)),
      user: StudentUser(
        id: 'u-102',
        name: name,
        email: email,
        rollNo: rollNo,
        university: university,
        major: major,
        isVerified: false,
      ),
    );
    mockSession = session;
    return session;
  }

  @override
  Future<void> sendOtp({required String email}) async {
    otpSent = true;
  }

  @override
  Future<AuthSession> verifyOtp({required String email, required String code}) async {
    final session = AuthSession(
      accessToken: 'access_verified_123',
      refreshToken: 'refresh_verified_123',
      issuedAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 7)),
      user: StudentUser(
        id: 'u-101',
        name: 'Zain-Ul-Abedin',
        email: email,
        rollNo: '24-ST-038',
        university: 'Punjab Tianjin University of Technology',
        major: 'Software Engineering Technology',
        isVerified: true,
      ),
    );
    mockSession = session;
    return session;
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    otpSent = true;
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
    required String resetCode,
  }) async {
    passwordReset = true;
  }

  @override
  Future<AuthSession?> getActiveSession() async {
    return mockSession;
  }

  @override
  Future<AuthSession> refreshSession({required String refreshToken}) async {
    final session = AuthSession(
      accessToken: 'access_refreshed_123',
      refreshToken: refreshToken,
      issuedAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 7)),
      user: const StudentUser(
        id: 'u-101',
        name: 'Zain-Ul-Abedin',
        email: '24-st-038@ptut.edu.pk',
        rollNo: '24-ST-038',
        university: 'Punjab Tianjin University of Technology',
        major: 'Software Engineering Technology',
        isVerified: true,
      ),
    );
    mockSession = session;
    return session;
  }

  @override
  Future<AuthSession> continueAsGuest() async {
    final guest = AuthSession.guest();
    mockSession = guest;
    return guest;
  }

  @override
  Future<void> logout() async {
    mockSession = null;
    loggedOut = true;
  }
}

void main() {
  group('1. Domain Validators Tests', () {
    test('isValidEmail correctly identifies valid academic and general emails', () {
      expect(AuthValidators.isValidEmail('24-st-038@ptut.edu.pk'), isTrue);
      expect(AuthValidators.isValidEmail('zain@syncra.app'), isTrue);
      expect(AuthValidators.isValidEmail('not-an-email'), isFalse);
      expect(AuthValidators.isValidEmail(''), isFalse);
    });

    test('isValidStudentId verifies roll numbers properly', () {
      expect(AuthValidators.isValidStudentId('24-ST-038'), isTrue);
      expect(AuthValidators.isValidStudentId('24-st-038'), isTrue);
      expect(AuthValidators.isValidStudentId('PTUT-101'), isTrue);
      expect(AuthValidators.isValidStudentId(''), isFalse);
    });

    test('evaluatePasswordStrength calculates correct security levels', () {
      expect(AuthValidators.evaluatePasswordStrength(''), equals(PasswordStrengthLevel.none));
      expect(AuthValidators.evaluatePasswordStrength('abc'), equals(PasswordStrengthLevel.none));
      expect(AuthValidators.evaluatePasswordStrength('abcdef'), equals(PasswordStrengthLevel.weak));
      expect(AuthValidators.evaluatePasswordStrength('Abcdef12'), equals(PasswordStrengthLevel.good));
      expect(AuthValidators.evaluatePasswordStrength('Syncra@2024'), equals(PasswordStrengthLevel.strong));
    });

    test('isValidOtp checks for exact 6 digits', () {
      expect(AuthValidators.isValidOtp('123456'), isTrue);
      expect(AuthValidators.isValidOtp('12345'), isFalse);
      expect(AuthValidators.isValidOtp('1234567'), isFalse);
      expect(AuthValidators.isValidOtp('12345a'), isFalse);
    });
  });

  group('2. Domain Entities & Models Tests', () {
    test('StudentUserModel serializes and deserializes correctly', () {
      const model = StudentUserModel(
        id: 'u-101',
        name: 'Zain-Ul-Abedin',
        email: '24-st-038@ptut.edu.pk',
        rollNo: '24-ST-038',
        university: 'Punjab Tianjin University of Technology',
        major: 'Software Engineering Technology',
        batch: '24-SET-Fall',
        role: 'student',
        isVerified: true,
        sparksBalance: 250,
        currentStreak: 14,
        streakShields: 1,
      );

      final json = model.toJson();
      final reconstructed = StudentUserModel.fromJson(json);

      expect(reconstructed.id, equals('u-101'));
      expect(reconstructed.name, equals('Zain-Ul-Abedin'));
      expect(reconstructed.email, equals('24-st-038@ptut.edu.pk'));
      expect(reconstructed.rollNo, equals('24-ST-038'));
      expect(reconstructed.isVerified, isTrue);
    });

    test('AuthSessionModel parses session payload and handles token lifecycle', () {
      final now = DateTime.now();
      final sessionModel = AuthSessionModel(
        accessToken: 'access_123',
        refreshToken: 'refresh_123',
        issuedAt: now,
        expiresAt: now.add(const Duration(days: 7)),
        user: const StudentUser(
          id: 'u-1',
          name: 'Zain',
          email: 'zain@ptut.edu.pk',
          rollNo: '24-ST-038',
          university: 'PTUT',
          major: 'SET',
        ),
      );

      expect(sessionModel.isExpired, isFalse);
      final json = sessionModel.toJson();
      final fromJson = AuthSessionModel.fromJson(json);

      expect(fromJson.accessToken, equals('access_123'));
      expect(fromJson.refreshToken, equals('refresh_123'));
      expect(fromJson.user.name, equals('Zain'));
    });
  });

  group('3. BLL Use Cases Execution Tests', () {
    late MockAuthRepository mockRepo;

    setUp(() {
      mockRepo = MockAuthRepository();
    });

    test('LoginUseCase logs in student and returns valid AuthSession', () async {
      final useCase = LoginUseCase(mockRepo);
      final session = await useCase(
        email: '24-st-038@ptut.edu.pk',
        password: 'password123',
      );

      expect(session.accessToken, equals('access_mock_123'));
      expect(session.user.email, equals('24-st-038@ptut.edu.pk'));
      expect(session.user.isVerified, isTrue);
    });

    test('RegisterStudentUseCase registers student with sanitized profile details', () async {
      final useCase = RegisterStudentUseCase(mockRepo);
      final session = await useCase(
        const RegisterStudentParams(
          name: 'Zain-Ul-Abedin',
          email: '24-st-038@ptut.edu.pk',
          rollNo: '24-st-038',
          university: 'Punjab Tianjin University of Technology',
          major: 'Software Engineering Technology',
          password: 'Password@123',
        ),
      );

      expect(session.user.name, equals('Zain-Ul-Abedin'));
      expect(session.user.rollNo, equals('24-ST-038'));
      expect(session.user.isVerified, isFalse);
    });

    test('SendOtpUseCase and VerifyOtpUseCase complete OTP verification loop', () async {
      final sendOtp = SendOtpUseCase(mockRepo);
      final verifyOtp = VerifyOtpUseCase(mockRepo);

      await sendOtp(email: '24-st-038@ptut.edu.pk');
      expect(mockRepo.otpSent, isTrue);

      final session = await verifyOtp(
        email: '24-st-038@ptut.edu.pk',
        code: '123456',
      );
      expect(session.user.isVerified, isTrue);
      expect(session.accessToken, equals('access_verified_123'));
    });

    test('GuestLoginUseCase and LogoutUseCase manage guest scholar sessions', () async {
      final guestLogin = GuestLoginUseCase(mockRepo);
      final logout = LogoutUseCase(mockRepo);
      final checkSession = CheckSessionUseCase(mockRepo);

      final guestSession = await guestLogin();
      expect(guestSession.user.isGuest, isTrue);

      final active = await checkSession();
      expect(active, isNotNull);

      await logout();
      expect(mockRepo.loggedOut, isTrue);
      final afterLogout = await checkSession();
      expect(afterLogout, isNull);
    });
  });
}
