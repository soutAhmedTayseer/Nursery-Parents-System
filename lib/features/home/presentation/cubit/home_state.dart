import 'package:nursery_shared/nursery_shared.dart';

import '../../data/models/kid_home_info.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

/// The guardian's children, and which one the screen is showing.
///
/// [selected] is null only when the guardian has no children yet — the
/// "enrol your first child" case, which the selector renders as an empty name
/// next to the add button that is already on screen.
class HomeLoaded extends HomeState {
  HomeLoaded({required this.kids, required this.selected});

  final List<KidHomeInfo> kids;
  final KidHomeInfo? selected;
}

class HomeError extends HomeState {
  HomeError(this.exception);

  final ApiException exception;
}
