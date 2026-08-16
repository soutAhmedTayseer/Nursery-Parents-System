import '../../../../core/testing/fake_failure_switch.dart';
import '../models/attendance_summary.dart';
import 'attendance_repository.dart';

class FakeAttendanceRepository implements AttendanceRepository {
  FakeAttendanceRepository({
    required this.failureSwitch,
    this.latency = const Duration(milliseconds: 300),
  });

  final FakeFailureSwitch failureSwitch;
  final Duration latency;

  @override
  Future<AttendanceSummary> fetchAttendance(String kidId, String month) async {
    await Future<void>.delayed(latency);
    failureSwitch.maybeThrow();
    final year = int.parse(month.split('-')[0]);
    final monthNum = int.parse(month.split('-')[1]);
    return AttendanceSummary(
      month: month,
      daysAttended: 14,
      totalHours: 42,
      overtimeHours: 3.5,
      days: [
        AttendanceDay(
          date: DateTime(year, monthNum, 3),
          checkedInAt: '07:32',
          checkedOutAt: '13:10',
          hours: 5.6,
          overtimeHours: 0,
        ),
        AttendanceDay(
          date: DateTime(year, monthNum, 4),
          checkedInAt: '07:40',
          checkedOutAt: '14:20',
          hours: 6.7,
          overtimeHours: 1.7,
        ),
      ],
    );
  }
}
