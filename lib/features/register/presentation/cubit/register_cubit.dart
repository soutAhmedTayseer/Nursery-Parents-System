import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nursery_shared/nursery_shared.dart';

import '../../../auth/data/repositories/auth_repository.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._repository) : super(RegisterInitial());

  final AuthRepository _repository;

  bool isPasswordObscure = true;
  bool isConfirmPasswordObscure = true;

  void togglePasswordVisibility() {
    isPasswordObscure = !isPasswordObscure;
    emit(RegisterVisibilityChanged());
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordObscure = !isConfirmPasswordObscure;
    emit(RegisterVisibilityChanged());
  }

  /// Creates the guardian account and signs them in.
  ///
  /// [phone] is required by `POST /auth/register` (contract §4) but the
  /// registration form has no phone field, so it is passed through empty and
  /// the server decides whether that is acceptable. Logged as an open question
  /// rather than fabricated client-side — see
  /// `docs/specs/2026-08-16-parent-backend-open-issues.md`.
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    String phone = '',
  }) async {
    if (password != confirmPassword) {
      emit(RegisterError(
        const ApiException(
          code: 'PASSWORD_MISMATCH',
          message: 'Passwords do not match',
          statusCode: null,
        ),
      ));
      return;
    }

    emit(RegisterLoading());
    try {
      await _repository.register(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
        phone: phone.trim(),
      );
      emit(RegisterSuccess());
    } on ApiException catch (exception) {
      emit(RegisterError(exception));
    } catch (_) {
      emit(RegisterError(
        const ApiException(code: '', message: 'Unexpected error', statusCode: null),
      ));
    }
  }
}
