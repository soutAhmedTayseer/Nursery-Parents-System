import 'package:nursery_shared/nursery_shared.dart';

/// The signed-in guardian's own profile (contract §4, "Guardians").
///
/// There is no "fetch guardian by id" here on purpose: a guardian can only ever
/// read themselves, and `/admin/guardians` — the directory — belongs to the
/// admin app.
abstract class GuardianRepository {
  Future<Guardian> fetchProfile();

  /// Sends only the fields the edit dialog offers. `id`, `auth_provider` and
  /// `created_at` are server-owned and are never sent.
  Future<Guardian> updateProfile({
    required String fullName,
    required String email,
    required String phone,
  });
}
