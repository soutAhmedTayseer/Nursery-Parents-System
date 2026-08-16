import 'package:nursery_shared/nursery_shared.dart';

import 'guardian_repository.dart';

/// Talks to `/guardians/me` (contract §4).
class ApiGuardianRepository implements GuardianRepository {
  ApiGuardianRepository(this._client);

  final ApiClient _client;

  @override
  Future<Guardian> fetchProfile() async {
    final response = await _client.get<Map<String, dynamic>>('/guardians/me');
    return Guardian.fromJson(response.data!);
  }

  @override
  Future<Guardian> updateProfile({
    required String fullName,
    required String email,
    required String phone,
  }) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/guardians/me',
      data: {
        'full_name': fullName,
        'email': email,
        'phone': phone,
      },
    );
    // The server echoes the saved record, so the screen renders what was
    // actually stored rather than what was typed — they differ whenever the
    // server normalises a phone number or trims a name.
    return Guardian.fromJson(response.data!);
  }
}
