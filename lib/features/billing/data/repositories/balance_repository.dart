import '../models/kid_balance.dart';

/// One kid's current invoice, guardian-readable
/// (contract "GET /kids/{id}/balance").
///
/// No write here: paying is an admin action
/// (`POST /admin/kids/{id}/subscriptions`) — a guardian can see the balance,
/// not settle it in-app (no in-app payment gateway in v1, contract
/// "Out of scope").
abstract class BalanceRepository {
  /// Throws `ApiException` with code `KID_NOT_FOUND` when the kid has no
  /// active subscription — the screen renders that as "no active plan", not a
  /// fabricated zero balance.
  Future<KidBalance> fetchBalance(String kidId);
}
