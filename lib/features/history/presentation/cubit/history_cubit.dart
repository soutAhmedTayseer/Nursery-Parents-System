import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nursery_shared/nursery_shared.dart';

import '../../../home/data/models/kid_home_info.dart';
import '../../../home/data/repositories/kids_repository.dart';
import '../../data/repositories/attendance_repository.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._kidsRepository, this._attendanceRepository)
      : super(HistoryInitial());

  final KidsRepository _kidsRepository;
  final AttendanceRepository _attendanceRepository;

  List<KidHomeInfo> _kids = const [];
  KidHomeInfo? _selectedKid;
  String _selectedMonth = _currentMonth();

  /// The last 12 months in `YYYY-MM`, newest first — the month picker's list.
  /// Not from the server: which months are pickable is a UI concern, and the
  /// contract has no "list of months with attendance" endpoint to ask for one.
  List<String> get availableMonths {
    final now = DateTime.now();
    return [
      for (var i = 0; i < 12; i++)
        _monthKey(DateTime(now.year, now.month - i)),
    ];
  }

  String get selectedMonth => _selectedMonth;

  Future<void> load() async {
    emit(HistoryLoading());
    try {
      _kids = await _kidsRepository.fetchMyKids();
      final kid = _kids.firstOrNull;
      if (kid == null) {
        emit(HistoryNoKids());
        return;
      }
      _selectedKid = kid;
      // Not `_loadSummary()`: that emits its own Loading, which here would be
      // a second, redundant one right after the line above.
      final summary =
          await _attendanceRepository.fetchAttendance(kid.kid.id, _selectedMonth);
      emit(HistoryLoaded(
        kids: _kids,
        selectedKid: kid,
        selectedMonth: _selectedMonth,
        summary: summary,
      ));
    } on ApiException catch (exception) {
      emit(HistoryError(exception));
    }
  }

  Future<void> changeChild(String kidId) async {
    final kid = _kids.where((info) => info.kid.id == kidId).firstOrNull;
    if (kid == null || kid.kid.id == _selectedKid?.kid.id) return;
    _selectedKid = kid;
    await _loadSummary();
  }

  Future<void> changeMonth(String month) async {
    if (month == _selectedMonth) return;
    _selectedMonth = month;
    await _loadSummary();
  }

  Future<void> _loadSummary() async {
    final kid = _selectedKid;
    if (kid == null) return;
    emit(HistoryLoading());
    try {
      final summary =
          await _attendanceRepository.fetchAttendance(kid.kid.id, _selectedMonth);
      emit(HistoryLoaded(
        kids: _kids,
        selectedKid: kid,
        selectedMonth: _selectedMonth,
        summary: summary,
      ));
    } on ApiException catch (exception) {
      emit(HistoryError(exception));
    }
  }

  static String _currentMonth() => _monthKey(DateTime.now());

  static String _monthKey(DateTime date) {
    // DateTime(year, month) normalises month <= 0 by rolling into the
    // previous year, so `now.month - i` from availableMonths is safe input.
    final normalized = DateTime(date.year, date.month);
    return '${normalized.year}-${normalized.month.toString().padLeft(2, '0')}';
  }
}
