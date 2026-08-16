import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nursery_shared/nursery_shared.dart';

import '../../data/models/schedule_item.dart';
import '../../data/repositories/schedule_repository.dart';

abstract class ScheduleState {}

class ScheduleInitial extends ScheduleState {}

class ScheduleLoading extends ScheduleState {}

class ScheduleLoaded extends ScheduleState {
  ScheduleLoaded(this.items);

  final List<ScheduleItem> items;
}

class ScheduleError extends ScheduleState {
  ScheduleError(this.exception);

  final ApiException exception;
}

/// Backs the home screen's "Live Updates" timeline.
///
/// Separate from `HomeCubit` because it is a different endpoint with a
/// different lifecycle: the routine is the same for every child, so it does not
/// reload when the selected kid changes.
class ScheduleCubit extends Cubit<ScheduleState> {
  ScheduleCubit(this._repository) : super(ScheduleInitial());

  final ScheduleRepository _repository;

  List<ScheduleItem> _items = const [];

  List<ScheduleItem> get items => _items;

  Future<void> load() async {
    emit(ScheduleLoading());
    try {
      _items = await _repository.fetchSchedule();
      emit(ScheduleLoaded(_items));
    } on ApiException catch (exception) {
      emit(ScheduleError(exception));
    }
  }

  /// The block happening now, or null outside nursery hours.
  ScheduleItem? currentAt(int nowMinutes) => _items
      .where((item) => item.statusAt(nowMinutes) == ActivityStatus.active)
      .firstOrNull;

  /// What has already finished, most recent first — the greyed rows under the
  /// current activity.
  List<ScheduleItem> completedAt(int nowMinutes) => _items
      .where((item) => item.statusAt(nowMinutes) == ActivityStatus.completed)
      .toList()
      .reversed
      .toList();

  /// What is still to come. Used when nothing is active, so the timeline shows
  /// "next up" rather than an empty card before the nursery opens.
  List<ScheduleItem> upcomingAt(int nowMinutes) => _items
      .where((item) => item.statusAt(nowMinutes) == ActivityStatus.upcoming)
      .toList();
}
