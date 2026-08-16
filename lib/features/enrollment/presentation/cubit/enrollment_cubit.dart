import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nursery_shared/nursery_shared.dart';

import '../../../home/data/repositories/kids_repository.dart';
import 'enrollment_state.dart';

class EnrollmentCubit extends Cubit<EnrollmentState> {
  EnrollmentCubit(this._repository) : super(EnrollmentInitial());

  final KidsRepository _repository;

  int currentStep = 0;
  final int totalSteps = 4;

  // Controllers live on the cubit rather than the step widgets: the screen
  // keeps all four steps alive in an `IndexedStack` (so switching steps does
  // not lose what was typed), and the cubit already outlives that stack.
  //
  // Only the two steps that actually submit (Child, Emergency — contract §2)
  // get controllers. The Mother/Father steps stay exactly as they were: pure
  // display widgets whose `EnrollmentTextField`s have no controller, because
  // nothing on the wire can receive what they'd hold (**G12**).
  final fullNameController = TextEditingController();
  final dateOfBirthController = TextEditingController();
  final nationalityController = TextEditingController();
  final allergiesController = TextEditingController();
  final religionController = TextEditingController();
  final homeAddressController = TextEditingController();
  final emergencyNameController = TextEditingController();
  final emergencyPhoneController = TextEditingController();

  void nextStep() {
    if (currentStep < totalSteps - 1) {
      currentStep++;
      emit(EnrollmentStepChanged(currentStep));
    }
  }

  void previousStep() {
    if (currentStep > 0) {
      currentStep--;
      emit(EnrollmentStepChanged(currentStep));
    }
  }

  Future<void> submit() async {
    final fullName = fullNameController.text.trim();
    final dobText = dateOfBirthController.text.trim();
    final emergencyName = emergencyNameController.text.trim();
    final emergencyPhone = emergencyPhoneController.text.trim();

    if (fullName.isEmpty) {
      emit(EnrollmentValidationError('enrollment_error_missing_child_name'));
      return;
    }
    final dateOfBirth = _parseDate(dobText);
    if (dateOfBirth == null) {
      emit(EnrollmentValidationError('enrollment_error_invalid_dob'));
      return;
    }
    if (emergencyName.isEmpty || emergencyPhone.isEmpty) {
      emit(EnrollmentValidationError('enrollment_error_missing_emergency'));
      return;
    }

    emit(EnrollmentSubmitting());
    try {
      await _repository.createKid(
        fullName: fullName,
        dateOfBirth: dateOfBirth,
        allergies: _orNull(allergiesController.text),
        nationality: _orNull(nationalityController.text),
        religion: _orNull(religionController.text),
        homeAddress: _orNull(homeAddressController.text),
        emergencyContactName: emergencyName,
        emergencyContactPhone: emergencyPhone,
      );
      emit(EnrollmentSuccess());
    } on ApiException catch (exception) {
      emit(EnrollmentSubmitError(exception));
    }
  }

  static String? _orNull(String value) =>
      value.trim().isEmpty ? null : value.trim();

  /// Accepts `mm/dd/yyyy`, matching the field's own hint text.
  static DateTime? _parseDate(String text) {
    final parts = text.split('/');
    if (parts.length != 3) return null;
    final month = int.tryParse(parts[0]);
    final day = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (month == null || day == null || year == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final date = DateTime(year, month, day);
    // DateTime rolls an invalid day (e.g. Feb 30) into the next month rather
    // than throwing — checking the round trip is what actually rejects it.
    if (date.month != month || date.day != day) return null;
    return date;
  }

  @override
  Future<void> close() {
    fullNameController.dispose();
    dateOfBirthController.dispose();
    nationalityController.dispose();
    allergiesController.dispose();
    religionController.dispose();
    homeAddressController.dispose();
    emergencyNameController.dispose();
    emergencyPhoneController.dispose();
    return super.close();
  }
}
