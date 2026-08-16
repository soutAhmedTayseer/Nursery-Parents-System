import 'package:nursery_shared/nursery_shared.dart';

import '../../data/models/plan_group.dart';

abstract class PlansState {}

class PlansInitial extends PlansState {}

class PlansLoading extends PlansState {}

class PlansLoaded extends PlansState {
  PlansLoaded(this.groups);

  final List<PlanGroup> groups;
}

class PlansError extends PlansState {
  PlansError(this.exception);

  final ApiException exception;
}

/// A plan the guardian tapped.
///
/// It still goes nowhere: the contract has no guardian-facing way to buy or
/// request a plan (**G6**), so this records the choice and nothing more. Kept
/// rather than deleted so the intent survives until that is decided.
class PlanSelected extends PlansState {
  PlanSelected(this.planName);

  final String planName;
}
