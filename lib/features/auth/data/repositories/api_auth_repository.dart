import 'package:nursery_shared/nursery_shared.dart';

import 'auth_repository.dart';

/// Talks to `/auth/*` (contract §4).
///
/// `POST /auth/login` is shared by both apps and resolves the role server-side,
/// so an admin can present valid credentials here. This rejects them before any
/// token reaches disk — the mirror image of what `ApiAuthRepository` in the
/// admin app does to guardians.
///
/// That check is a convenience, not a security boundary: the server rejects
/// cross-role calls (contract §5), which is what actually protects the data.
/// Its purpose is to give the user a clear message instead of an app full of
/// empty screens.
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({required this.client, required this.tokenStorage});

  final ApiClient client;
  final TokenStorage tokenStorage;

  @override
  Future<void> login({required String email, required String password}) async {
    final response = await client.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    await _acceptGuardianSession(response.data ?? const <String, dynamic>{});
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    final response = await client.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'name': fullName,
        'email': email,
        'password': password,
        'phone': phone,
      },
    );
    // Registration can only ever create a guardian (contract §4, "parent app
    // only"), but it returns the same envelope as login, so it goes through the
    // same gate rather than trusting the endpoint to have behaved.
    await _acceptGuardianSession(response.data ?? const <String, dynamic>{});
  }

  @override
  Future<void> logout() async {
    final refreshToken = await tokenStorage.readRefreshToken();

    try {
      if (refreshToken != null) {
        await client.post<dynamic>(
          '/auth/logout',
          data: {'refresh_token': refreshToken},
        );
      }
    } on ApiException {
      // Server-side revocation is best-effort. Leaving a token on disk because
      // the server was unreachable would strand the user in a session they
      // explicitly ended, which is worse than a stale token the server will
      // expire on its own.
    } finally {
      await tokenStorage.clear();
    }
  }

  @override
  Future<bool> hasSession() async =>
      (await tokenStorage.readAccessToken()) != null;

  /// Saves tokens only for a guardian. Saving nothing is the point: an admin
  /// who signs in here must not end up with a usable session in the parent app.
  Future<void> _acceptGuardianSession(Map<String, dynamic> body) async {
    if (body['role'] != 'guardian') {
      throw const ApiException(
        code: 'FORBIDDEN',
        message: 'This account is not a guardian',
        statusCode: 403,
      );
    }

    await tokenStorage.saveTokens(
      accessToken: body['access_token'] as String,
      refreshToken: body['refresh_token'] as String,
    );
  }
}
