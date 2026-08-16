import 'package:nursery_shared/nursery_shared.dart';

import '../../../home/data/models/kid_home_info.dart';
import '../../data/models/kid_balance.dart';

abstract class BillingState {}

class BillingInitial extends BillingState {}

class BillingLoading extends BillingState {}

class BillingLoaded extends BillingState {
  BillingLoaded({
    required this.kids,
    required this.selectedKid,
    required this.balance,
  });

  final List<KidHomeInfo> kids;
  final KidHomeInfo selectedKid;

  /// Null when the selected kid has no active subscription — rendered as "no
  /// active plan", not a fabricated zero balance.
  final KidBalance? balance;
}

/// The guardian has no children at all — nothing to show a bill for.
class BillingNoKids extends BillingState {}

class BillingError extends BillingState {
  BillingError(this.exception);

  final ApiException exception;
}
