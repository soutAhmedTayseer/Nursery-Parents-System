import 'package:nursery_shared/nursery_shared.dart';

/// A kid's open session, trimmed to what the live timer needs.
class ActiveSessionInfo {
  const ActiveSessionInfo({required this.id, required this.checkedInAt});

  final String id;
  final DateTime checkedInAt;

  factory ActiveSessionInfo.fromJson(Map<String, dynamic> json) =>
      ActiveSessionInfo(
        id: json['id'] as String,
        checkedInAt: DateTime.parse(json['checked_in_at'] as String),
      );
}

/// A kid's current subscription, trimmed to what the home card needs.
class SubscriptionSummary {
  const SubscriptionSummary({
    required this.planName,
    required this.hoursRemaining,
    required this.expiresAt,
  });

  final String planName;
  final double hoursRemaining;
  final DateTime? expiresAt;

  factory SubscriptionSummary.fromJson(Map<String, dynamic> json) =>
      SubscriptionSummary(
        planName: json['plan_name'] as String,
        hoursRemaining: (json['hours_remaining'] as num).toDouble(),
        expiresAt: json['expires_at'] == null
            ? null
            : DateTime.parse(json['expires_at'] as String),
      );
}

/// One kid plus the two fields the guardian-scoped `GET /kids` adds
/// (contract "GET /kids — guardian scope carries live status"): whether
/// they're on site right now, and their current plan.
///
/// A plain `Kid` from `nursery_shared` cannot carry these — they exist only
/// for a guardian caller, so they live in a wrapper local to this app rather
/// than on the shared model an admin caller also uses.
class KidHomeInfo {
  const KidHomeInfo({
    required this.kid,
    required this.activeSession,
    required this.subscription,
  });

  final Kid kid;
  final ActiveSessionInfo? activeSession;
  final SubscriptionSummary? subscription;

  bool get isCheckedIn => activeSession != null;

  factory KidHomeInfo.fromJson(Map<String, dynamic> json) {
    final session = json['active_session'] as Map<String, dynamic>?;
    final subscription = json['subscription'] as Map<String, dynamic>?;
    return KidHomeInfo(
      kid: Kid.fromJson(json),
      activeSession: session == null ? null : ActiveSessionInfo.fromJson(session),
      subscription:
          subscription == null ? null : SubscriptionSummary.fromJson(subscription),
    );
  }
}
