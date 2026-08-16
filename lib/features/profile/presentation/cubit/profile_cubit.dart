import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nursery_parents_system/features/profile/presentation/cubit/profile_state.dart';
import 'package:nursery_shared/nursery_shared.dart';

import '../../../auth/data/repositories/auth_repository.dart';
import '../../data/repositories/guardian_repository.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._authRepository, this._guardianRepository)
      : super(ProfileInitial());

  final AuthRepository _authRepository;
  final GuardianRepository _guardianRepository;

  /// The last profile successfully read or saved.
  ///
  /// Kept as a field as well as on [ProfileLoaded] so the header card still has
  /// something to render while an edit is in flight — otherwise saving would
  /// blank the name and email for the length of the request.
  Guardian? guardian;

  Future<void> load() async {
    emit(ProfileLoading());
    try {
      guardian = await _guardianRepository.fetchProfile();
      emit(ProfileLoaded(guardian!));
    } on ApiException catch (exception) {
      emit(ProfileError(exception));
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    emit(ProfileEditLoading());
    try {
      guardian = await _guardianRepository.updateProfile(
        fullName: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
      );
      // Success closes the dialog; Loaded then repaints the card underneath it
      // with whatever the server actually stored.
      emit(ProfileEditSuccess());
      emit(ProfileLoaded(guardian!));
    } on ApiException catch (exception) {
      emit(ProfileEditError(exception));
    }
  }

  Future<void> logout() async {
    emit(ProfileLogoutLoading());
    // The repository already swallows a failed server-side revocation and
    // clears the token regardless, so there is no failure path to surface: a
    // logout the user asked for always ends with them logged out.
    await _authRepository.logout();
    guardian = null;
    emit(ProfileLogoutSuccess());
  }
}
