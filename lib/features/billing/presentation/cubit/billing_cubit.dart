import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nursery_shared/nursery_shared.dart';

import '../../../home/data/models/kid_home_info.dart';
import '../../../home/data/repositories/kids_repository.dart';
import '../../data/repositories/balance_repository.dart';
import 'billing_state.dart';

class BillingCubit extends Cubit<BillingState> {
  BillingCubit(this._kidsRepository, this._balanceRepository)
      : super(BillingInitial());

  final KidsRepository _kidsRepository;
  final BalanceRepository _balanceRepository;

  List<KidHomeInfo> _kids = const [];
  KidHomeInfo? _selected;

  Future<void> load() async {
    emit(BillingLoading());
    try {
      _kids = await _kidsRepository.fetchMyKids();
      final kid = _kids.firstOrNull;
      if (kid == null) {
        emit(BillingNoKids());
        return;
      }
      _selected = kid;
      // Not `_loadBalanceFor()`: that emits its own Loading, which here would
      // be a second, redundant one right after the line above.
      await _emitBalanceFor(kid);
    } on ApiException catch (exception) {
      emit(BillingError(exception));
    }
  }

  Future<void> changeChild(String kidId) async {
    final kid = _kids.where((info) => info.kid.id == kidId).firstOrNull;
    if (kid == null || kid.kid.id == _selected?.kid.id) return;
    _selected = kid;
    await _loadBalanceFor(kid);
  }

  Future<void> _loadBalanceFor(KidHomeInfo kid) async {
    emit(BillingLoading());
    await _emitBalanceFor(kid);
  }

  /// A missing balance (`KID_NOT_FOUND` — no active subscription) is not a
  /// screen-level failure: the kid list stays on screen and the card renders
  /// "no active plan". Any other error still goes to [BillingError].
  Future<void> _emitBalanceFor(KidHomeInfo kid) async {
    try {
      final balance = await _balanceRepository.fetchBalance(kid.kid.id);
      emit(BillingLoaded(kids: _kids, selectedKid: kid, balance: balance));
    } on ApiException catch (exception) {
      if (exception.code == 'KID_NOT_FOUND') {
        emit(BillingLoaded(kids: _kids, selectedKid: kid, balance: null));
        return;
      }
      emit(BillingError(exception));
    }
  }
}
