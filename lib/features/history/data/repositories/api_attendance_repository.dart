import 'package:nursery_shared/nursery_shared.dart';

import '../models/attendance_summary.dart';
import 'attendance_repository.dart';

class ApiAttendanceRepository implements AttendanceRepository {
  ApiAttendanceRepository(this._client);

  final ApiClient _client;

  @override
  Future<AttendanceSummary> fetchAttendance(String kidId, String month) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/kids/$kidId/attendance',
      queryParameters: {'month': month},
    );
    return AttendanceSummary.fromJson(response.data!);
  }
}
