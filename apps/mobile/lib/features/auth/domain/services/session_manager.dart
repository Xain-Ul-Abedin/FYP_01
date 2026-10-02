import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// Domain Service: Manages active auth session lifecycle and auto-refresh rules
class SessionManager {
  final AuthRepository _repository;
  AuthSession? _currentSession;

  SessionManager(this._repository);

  AuthSession? get currentSession => _currentSession;

  bool get isAuthenticated => _currentSession != null && !_currentSession!.isExpired;

  /// Check and restore session from secure storage
  Future<AuthSession?> restoreSession() async {
    final session = await _repository.getActiveSession();
    _currentSession = session;
    return session;
  }

  /// Sets the active session in memory
  void updateSession(AuthSession session) {
    _currentSession = session;
  }

  /// Refreshes token if expired or close to expiry
  Future<AuthSession?> ensureValidSession() async {
    if (_currentSession == null) return null;
    if (_currentSession!.isExpired && _currentSession!.refreshToken.isNotEmpty) {
      try {
        final refreshed = await _repository.refreshSession(
          refreshToken: _currentSession!.refreshToken,
        );
        _currentSession = refreshed;
        return refreshed;
      } catch (_) {
        await _repository.logout();
        _currentSession = null;
        return null;
      }
    }
    return _currentSession;
  }

  /// Clears in-memory session
  Future<void> clearSession() async {
    _currentSession = null;
    await _repository.logout();
  }
}
