import '../models/attendance_summary.dart';

/// A kid's monthly attendance (contract "GET /kids/{id}/attendance?month=").
///
/// The same endpoint backs the admin app's attendance calendar — one place
/// decides what counts as overtime, so the two apps cannot disagree.
abstract class AttendanceRepository {
  /// [month] is `YYYY-MM`.
  Future<AttendanceSummary> fetchAttendance(String kidId, String month);
}
