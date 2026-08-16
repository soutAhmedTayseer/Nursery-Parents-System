import 'package:nursery_shared/nursery_shared.dart';

/// The plan catalog a guardian can browse.
///
/// `GET /plans` returns active plans for a guardian and everything for an admin
/// (contract §4, "Plans"), so this is read-only here — creating and editing
/// plans is `/admin/plans`.
///
/// There is no "buy" or "request" method: the contract has no guardian-facing
/// way to act on a plan. See **G6** in
/// `docs/specs/2026-08-16-parent-backend-open-issues.md`.
abstract class PlansRepository {
  Future<List<Plan>> fetchPlans();
}
