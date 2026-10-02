/// Domain Failures for Authentication Layer
abstract class AuthFailure {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}

class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure([super.message = 'Invalid email or password. Please check and try again.']);
}

class UserNotFoundFailure extends AuthFailure {
  const UserNotFoundFailure([super.message = 'No account found with this email address.']);
}

class EmailAlreadyInUseFailure extends AuthFailure {
  const EmailAlreadyInUseFailure([super.message = 'An account with this email already exists.']);
}

class InvalidOtpFailure extends AuthFailure {
  const InvalidOtpFailure([super.message = 'The verification code entered is invalid or expired.']);
}

class WeakPasswordFailure extends AuthFailure {
  const WeakPasswordFailure([super.message = 'Password must be at least 8 characters and include letters and numbers.']);
}

class NetworkFailure extends AuthFailure {
  const NetworkFailure([super.message = 'Unable to connect to the server. Please check your internet connection.']);
}

class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure([super.message = 'Your session has expired. Please sign in again.']);
}

class UnknownAuthFailure extends AuthFailure {
  const UnknownAuthFailure([super.message = 'An unexpected error occurred. Please try again later.']);
}
