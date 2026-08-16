import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nursery_shared/nursery_shared.dart';

import '../../../auth/data/repositories/auth_repository.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repository) : super(LoginInitial());

  final AuthRepository _repository;

  bool isPasswordObscure = true;

  void togglePasswordVisibility() {
    isPasswordObscure = !isPasswordObscure;
    emit(LoginPasswordVisibilityChanged(isPasswordObscure));
  }

  Future<void> login(String email, String password) async {
    emit(LoginLoading());
    try {
      await _repository.login(email: email.trim(), password: password);
      emit(LoginSuccess());
    } on ApiException catch (exception) {
      emit(LoginError(exception));
    } catch (_) {
      // The repository contract is ApiException-only, but a decode failure on
      // an unexpected response body would escape as something else and leave
      // the button spinning forever.
      emit(LoginError(
        const ApiException(code: '', message: 'Unexpected error', statusCode: null),
      ));
    }
  }
}
