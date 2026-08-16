/// One overtime charge on the extra-hours log.
class OvertimeEntry {
  const OvertimeEntry({
    required this.date,
    required this.hours,
    required this.rate,
    required this.amount,
    required this.isPaid,
  });

  final DateTime date;
  final double hours;
  final double rate;
  final double amount;
  final bool isPaid;

  factory OvertimeEntry.fromJson(Map<String, dynamic> json) => OvertimeEntry(
        date: DateTime.parse(json['date'] as String),
        hours: (json['hours'] as num).toDouble(),
        rate: (json['rate'] as num).toDouble(),
        amount: (json['amount'] as num).toDouble(),
        isPaid: json['is_paid'] as bool? ?? false,
      );
}

/// One kid's current invoice (contract "GET /kids/{id}/balance").
///
/// Every figure here is server-computed — same rule as the admin app's finance
/// balances (contract §1.6). This app does no money arithmetic; it renders
/// exactly what arrives.
class KidBalance {
  const KidBalance({
    required this.kidId,
    required this.planName,
    required this.planRenewsAt,
    required this.baseFee,
    required this.overtimeEntries,
    required this.overtimeAmount,
    required this.totalDue,
    required this.amountPaid,
    required this.outstanding,
    required this.currency,
  });

  final String kidId;
  final String planName;
  final DateTime? planRenewsAt;
  final double baseFee;
  final List<OvertimeEntry> overtimeEntries;
  final double overtimeAmount;
  final double totalDue;
  final double amountPaid;
  final double outstanding;
  final String currency;

  factory KidBalance.fromJson(Map<String, dynamic> json) => KidBalance(
        kidId: json['kid_id'] as String,
        planName: json['plan_name'] as String,
        planRenewsAt: json['plan_renews_at'] == null
            ? null
            : DateTime.parse(json['plan_renews_at'] as String),
        baseFee: (json['base_fee'] as num).toDouble(),
        overtimeEntries: (json['overtime_entries'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(OvertimeEntry.fromJson)
            .toList(),
        overtimeAmount: (json['overtime_amount'] as num).toDouble(),
        totalDue: (json['total_due'] as num).toDouble(),
        amountPaid: (json['amount_paid'] as num).toDouble(),
        outstanding: (json['outstanding'] as num).toDouble(),
        currency: json['currency'] as String,
      );
}
