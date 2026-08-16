import 'package:nursery_shared/nursery_shared.dart';

abstract class LoginState {}

class LoginInitial extends LoginState {}

class LoginPasswordVisibilityChanged extends LoginState {
  final bool isObscure;
  LoginPasswordVisibilityChanged(this.isObscure);
}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {}

class LoginError extends LoginState {
  LoginError(this.exception);

  final ApiException exception;
}
