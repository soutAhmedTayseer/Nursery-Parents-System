import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nursery_shared/nursery_shared.dart';

import '../../data/models/plan_group.dart';
import '../../data/repositories/plans_repository.dart';
import 'plans_state.dart';

class PlansCubit extends Cubit<PlansState> {
  PlansCubit(this._repository) : super(PlansInitial());

  final PlansRepository _repository;

  List<PlanGroup> _groups = const [];

  List<PlanGroup> get groups => _groups;

  Future<void> load() async {
    emit(PlansLoading());
    try {
      _groups = PlanGroup.fromPlans(await _repository.fetchPlans());
      emit(PlansLoaded(_groups));
    } on ApiException catch (exception) {
      emit(PlansError(exception));
    }
  }

  /// Records the tap and restores the catalog.
  ///
  /// There is nothing to send: no guardian endpoint accepts a plan choice
  /// (**G6**). Emitting and restoring keeps the list on screen rather than
  /// replacing it with a state the catalog cannot render.
  void selectPlan(String planName) {
    emit(PlanSelected(planName));
    emit(PlansLoaded(_groups));
  }
}
