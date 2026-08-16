import 'package:nursery_shared/nursery_shared.dart';

import '../models/schedule_item.dart';
import 'schedule_repository.dart';

class ApiScheduleRepository implements ScheduleRepository {
  ApiScheduleRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<ScheduleItem>> fetchSchedule() async {
    // Deliberately not paginated — a daily routine is a short list, so there is
    // no envelope here, just `items`.
    final response = await _client.get<Map<String, dynamic>>('/schedule');
    final items = (response.data?['items'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    final schedule = items.map(ScheduleItem.fromJson).toList();
    // The contract says the server sorts, but the timeline is meaningless in
    // any other order and re-sorting a handful of rows costs nothing.
    schedule.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return schedule;
  }
}
