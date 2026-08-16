import '../models/schedule_item.dart';

/// The nursery's daily routine, read-only.
///
/// `GET /schedule` is the guardian-scoped copy of `/admin/schedule` — same rows,
/// same shape, different auth (contract §4, "Schedule"). A guardian never edits
/// the routine, so there is no write here.
abstract class ScheduleRepository {
  /// Sorted by `start_minutes`, as the contract guarantees.
  Future<List<ScheduleItem>> fetchSchedule();
}
