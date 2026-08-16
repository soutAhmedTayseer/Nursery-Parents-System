import 'package:nursery_shared/nursery_shared.dart';

import '../../data/models/attendance_summary.dart';
import '../../../home/data/models/kid_home_info.dart';

abstract class HistoryState {}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {
  HistoryLoaded({
    required this.kids,
    required this.selectedKid,
    required this.selectedMonth,
    required this.summary,
  });

  final List<KidHomeInfo> kids;
  final KidHomeInfo selectedKid;

  /// `YYYY-MM`, the wire format — the widgets format it for display.
  final String selectedMonth;

  /// Null when the kid has no sessions in [selectedMonth]. Rendered as an
  /// empty state, not a fabricated all-zero month.
  final AttendanceSummary? summary;
}

class HistoryNoKids extends HistoryState {}

class HistoryError extends HistoryState {
  HistoryError(this.exception);

  final ApiException exception;
}
