import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/data/repositories/auth_repository.dart';
import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit(this._repository) : super(SplashInitial());

  final AuthRepository _repository;

  /// Holds the splash for its animation, then routes on whether a session
  /// already exists.
  ///
  /// The session read runs alongside the delay rather than after it, so a slow
  /// keychain does not add to the four seconds the animation already costs.
  Future<void> executeSplashTimer() async {
    final results = await Future.wait<Object?>([
      Future<void>.delayed(const Duration(seconds: 4)),
      _hasSession(),
    ]);

    emit(results[1] == true ? SplashNavigateToHome() : SplashNavigateToLogin());
  }

  /// A failed read means no usable session — sending the guardian to login is
  /// recoverable, whereas letting them into an app with no token is not.
  Future<bool> _hasSession() async {
    try {
      return await _repository.hasSession();
    } catch (_) {
      return false;
    }
  }
}
