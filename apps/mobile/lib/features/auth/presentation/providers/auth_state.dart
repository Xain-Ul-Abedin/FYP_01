import '../../domain/entities/auth_session.dart';
import '../../domain/entities/student_user.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  final String? message;
  const AuthLoading([this.message]);
}

class Authenticated extends AuthState {
  final AuthSession session;
  const Authenticated(this.session);

  StudentUser get user => session.user;
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthOtpPending extends AuthState {
  final String email;
  final String? name;
  const AuthOtpPending({required this.email, this.name});
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}
