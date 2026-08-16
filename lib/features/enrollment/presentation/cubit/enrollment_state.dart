import 'package:nursery_shared/nursery_shared.dart';

abstract class EnrollmentState {}

class EnrollmentInitial extends EnrollmentState {}

class EnrollmentStepChanged extends EnrollmentState {
  final int step;
  EnrollmentStepChanged(this.step);
}

class EnrollmentSubmitting extends EnrollmentState {}

class EnrollmentSuccess extends EnrollmentState {}

/// The required fields on the current step are incomplete — reported inline
/// rather than as a snackbar, since it names which field is missing.
class EnrollmentValidationError extends EnrollmentState {
  EnrollmentValidationError(this.message);

  final String message;
}

class EnrollmentSubmitError extends EnrollmentState {
  EnrollmentSubmitError(this.exception);

  final ApiException exception;
}
