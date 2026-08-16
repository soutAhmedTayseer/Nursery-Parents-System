/// One day's attendance (contract "GET /kids/{id}/attendance?month=").
class AttendanceDay {
  const AttendanceDay({
    required this.date,
    required this.checkedInAt,
    required this.checkedOutAt,
    required this.hours,
    required this.overtimeHours,
  });

  final DateTime date;

  /// `"HH:mm"`, already server-formatted — the contract sends a time, not a
  /// full timestamp, since the date is `date` and the timezone is the
  /// nursery's throughout (contract §1.5).
  final String checkedInAt;
  final String? checkedOutAt;
  final double hours;
  final double overtimeHours;

  factory AttendanceDay.fromJson(Map<String, dynamic> json) => AttendanceDay(
        date: DateTime.parse(json['date'] as String),
        checkedInAt: json['checked_in_at'] as String,
        checkedOutAt: json['checked_out_at'] as String?,
        hours: (json['hours'] as num).toDouble(),
        overtimeHours: (json['overtime_hours'] as num?)?.toDouble() ?? 0,
      );
}

/// A kid's attendance for one calendar month, computed server-side
/// (contract §1.6: hour and overtime rules never live in a client).
class AttendanceSummary {
  const AttendanceSummary({
    required this.month,
    required this.daysAttended,
    required this.totalHours,
    required this.overtimeHours,
    required this.days,
  });

  final String month;
  final int daysAttended;
  final double totalHours;
  final double overtimeHours;

  /// Only dates with a session — the contract omits zero-hour days rather
  /// than padding the month.
  final List<AttendanceDay> days;

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) =>
      AttendanceSummary(
        month: json['month'] as String,
        daysAttended: (json['days_attended'] as num).toInt(),
        totalHours: (json['total_hours'] as num).toDouble(),
        overtimeHours: (json['overtime_hours'] as num).toDouble(),
        days: (json['days'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(AttendanceDay.fromJson)
            .toList(),
      );
}
