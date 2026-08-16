import 'package:nursery_shared/nursery_shared.dart';

import '../models/kid_home_info.dart';

/// The signed-in guardian's own children, with live status.
///
/// `GET /kids` is scoped by the token: a guardian sees only their linked kids,
/// an admin sees everyone (contract §4, "Kids"). The parent app therefore never
/// filters by guardian id — doing so client-side would imply the server had
/// handed over other people's children.
///
/// Returns [KidHomeInfo] rather than a bare `Kid`: the guardian-scoped response
/// carries `active_session` and `subscription` per kid (contract "GET /kids —
/// guardian scope carries live status"), which is what the live timer and the
/// subscription card need without a 1 + N + N fan-out.
///
abstract class KidsRepository {
  /// Order is the server's; newest first is not guaranteed.
  Future<List<KidHomeInfo>> fetchMyKids();

  /// Submits the fields of the enrollment form that map onto `Kid`
  /// (contract §2): name, date of birth, allergies, nationality, religion,
  /// home address, and the emergency contact.
  ///
  /// The two parent-info steps (phone, email, occupation, job title, company,
  /// work phone, address — collected **per parent**) send nothing: `Guardian`
  /// has only `full_name`, `email` and `phone`, so there is nowhere for that
  /// data to go without a much larger contract change. See **G12** in
  /// `docs/specs/2026-08-16-parent-backend-open-issues.md`.
  Future<Kid> createKid({
    required String fullName,
    required DateTime dateOfBirth,
    String? allergies,
    String? nationality,
    String? religion,
    String? homeAddress,
    required String emergencyContactName,
    required String emergencyContactPhone,
  });
}
