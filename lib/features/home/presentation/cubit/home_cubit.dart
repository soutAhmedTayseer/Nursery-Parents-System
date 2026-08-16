import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nursery_shared/nursery_shared.dart';

import '../../data/models/kid_home_info.dart';
import '../../data/repositories/kids_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(HomeInitial());

  final KidsRepository _repository;

  List<KidHomeInfo> _kids = const [];
  KidHomeInfo? _selected;

  KidHomeInfo? get selectedKidInfo => _selected;
  List<KidHomeInfo> get kids => _kids;

  Future<void> load() async {
    emit(HomeLoading());
    try {
      _kids = await _repository.fetchMyKids();
      // Keep the current child selected across a refresh where possible —
      // reselecting the first one every time would yank the screen back to a
      // different child whenever anything reloads.
      final previousId = _selected?.kid.id;
      _selected = _kids.where((info) => info.kid.id == previousId).firstOrNull ??
          _kids.firstOrNull;
      emit(HomeLoaded(kids: _kids, selected: _selected));
    } on ApiException catch (exception) {
      emit(HomeError(exception));
    }
  }

  void selectKid(String kidId) {
    final info = _kids.where((info) => info.kid.id == kidId).firstOrNull;
    if (info == null || info.kid.id == _selected?.kid.id) return;
    _selected = info;
    emit(HomeLoaded(kids: _kids, selected: _selected));
  }
}
