/// Login, registration, logout and session-presence for the parent app.
///
/// Implementations throw `ApiException` (nursery_shared) on failure — nothing
/// else. `FakeAuthRepository` runs the UI offline; `ApiAuthRepository` talks to
/// `/auth/*`. Which one is live is decided in `core/di/injection.dart`.
abstract class AuthRepository {
  /// Signs a guardian in. Throws `FORBIDDEN` for an admin account — see
  /// `ApiAuthRepository.login` for why the check lives here.
  Future<void> login({required String email, required String password});

  /// Creates a guardian account and signs them straight in, which is what
  /// `POST /auth/register` returns tokens for.
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  });

  Future<void> logout();

  /// True when a token is already on disk — used by splash to skip login.
  Future<bool> hasSession();
}
