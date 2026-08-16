import 'package:nursery_shared/nursery_shared.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

/// The profile arrived. The guardian also stays on `ProfileCubit.guardian`, so
/// widgets can read it during the edit/logout states without every state having
/// to carry a copy.
class ProfileLoaded extends ProfileState {
  ProfileLoaded(this.guardian);

  final Guardian guardian;
}

class ProfileError extends ProfileState {
  ProfileError(this.exception);

  final ApiException exception;
}

class ProfileLogoutLoading extends ProfileState {}
class ProfileLogoutSuccess extends ProfileState {}
class ProfileEditLoading extends ProfileState {}
class ProfileEditSuccess extends ProfileState {}
class ProfileEditError extends ProfileState {
  ProfileEditError(this.exception);

  final ApiException exception;
}
