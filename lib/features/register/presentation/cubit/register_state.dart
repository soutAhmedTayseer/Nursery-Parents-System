import 'package:nursery_shared/nursery_shared.dart';

abstract class RegisterState {}

class RegisterInitial extends RegisterState {}

class RegisterVisibilityChanged extends RegisterState {}

class RegisterLoading extends RegisterState {}

class RegisterSuccess extends RegisterState {}

class RegisterError extends RegisterState {
  RegisterError(this.exception);

  final ApiException exception;
}
