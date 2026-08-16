import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nursery_parents_system/features/enrollment/presentation/cubit/enrollment_cubit.dart';
import 'package:nursery_parents_system/features/enrollment/presentation/cubit/enrollment_state.dart';
import 'package:nursery_parents_system/features/home/data/repositories/kids_repository.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _MockKidsRepository extends Mock implements KidsRepository {}

Kid _createdKid() => Kid(
      id: 'kid_new',
      fullName: 'Test Child',
      dateOfBirth: DateTime(2023, 5, 20),
      photoUrl: '',
      qrPayload: 'kid_new.server-signed',
      status: KidStatus.pendingApproval,
      allergies: null,
      medicalNotes: null,
      emergencyContactName: 'Elena Rodriguez',
      emergencyContactPhone: '+971500000000',
      createdBy: 'guardian',
      createdAt: DateTime(2026, 8, 16),
      approvedAt: null,
      approvedBy: null,
    );

void main() {
  late _MockKidsRepository repository;

  setUp(() => repository = _MockKidsRepository());

  EnrollmentCubit build() => EnrollmentCubit(repository);

  void fillRequiredFields(EnrollmentCubit cubit) {
    cubit.fullNameController.text = 'Test Child';
    cubit.dateOfBirthController.text = '05/20/2023';
    cubit.emergencyNameController.text = 'Elena Rodriguez';
    cubit.emergencyPhoneController.text = '+971500000000';
  }

  test('starts on the first of four steps', () {
    final cubit = build();
    expect(cubit.state, isA<EnrollmentInitial>());
    expect(cubit.currentStep, 0);
    expect(cubit.totalSteps, 4);
  });

  blocTest<EnrollmentCubit, EnrollmentState>(
    'nextStep advances and reports the new index',
    build: build,
    act: (cubit) => cubit.nextStep(),
    expect: () => [
      isA<EnrollmentStepChanged>().having((state) => state.step, 'step', 1),
    ],
  );

  blocTest<EnrollmentCubit, EnrollmentState>(
    'nextStep stops at the last step instead of running off the end',
    build: build,
    act: (cubit) {
      for (var i = 0; i < 10; i++) {
        cubit.nextStep();
      }
    },
    verify: (cubit) => expect(cubit.currentStep, 3),
  );

  blocTest<EnrollmentCubit, EnrollmentState>(
    'previousStep goes back',
    build: build,
    act: (cubit) {
      cubit.nextStep();
      cubit.previousStep();
    },
    verify: (cubit) => expect(cubit.currentStep, 0),
  );

  blocTest<EnrollmentCubit, EnrollmentState>(
    'previousStep on the first step emits nothing, so back closes the screen',
    build: build,
    act: (cubit) => cubit.previousStep(),
    expect: () => <EnrollmentState>[],
  );

  group('submit', () {
    blocTest<EnrollmentCubit, EnrollmentState>(
      'a complete form submits the five fields the contract stores',
      build: () {
        when(() => repository.createKid(
              fullName: any(named: 'fullName'),
              dateOfBirth: any(named: 'dateOfBirth'),
              allergies: any(named: 'allergies'),
              nationality: any(named: 'nationality'),
              religion: any(named: 'religion'),
              homeAddress: any(named: 'homeAddress'),
              emergencyContactName: any(named: 'emergencyContactName'),
              emergencyContactPhone: any(named: 'emergencyContactPhone'),
            )).thenAnswer((_) async => _createdKid());
        return build();
      },
      act: (cubit) {
        fillRequiredFields(cubit);
        return cubit.submit();
      },
      expect: () => [isA<EnrollmentSubmitting>(), isA<EnrollmentSuccess>()],
      verify: (_) => verify(() => repository.createKid(
            fullName: 'Test Child',
            dateOfBirth: DateTime(2023, 5, 20),
            allergies: null,
            nationality: null,
            religion: null,
            homeAddress: null,
            emergencyContactName: 'Elena Rodriguez',
            emergencyContactPhone: '+971500000000',
          )).called(1),
    );

    blocTest<EnrollmentCubit, EnrollmentState>(
      'blank child name fails locally without calling the repository',
      build: build,
      act: (cubit) {
        cubit.dateOfBirthController.text = '05/20/2023';
        cubit.emergencyNameController.text = 'Elena';
        cubit.emergencyPhoneController.text = '+9715';
        return cubit.submit();
      },
      expect: () => [isA<EnrollmentValidationError>()],
      verify: (_) => verifyNever(() => repository.createKid(
            fullName: any(named: 'fullName'),
            dateOfBirth: any(named: 'dateOfBirth'),
            emergencyContactName: any(named: 'emergencyContactName'),
            emergencyContactPhone: any(named: 'emergencyContactPhone'),
          )),
    );

    blocTest<EnrollmentCubit, EnrollmentState>(
      'an unparsable date of birth fails locally',
      build: build,
      act: (cubit) {
        cubit.fullNameController.text = 'Test Child';
        cubit.dateOfBirthController.text = 'not a date';
        cubit.emergencyNameController.text = 'Elena';
        cubit.emergencyPhoneController.text = '+9715';
        return cubit.submit();
      },
      expect: () => [isA<EnrollmentValidationError>()],
    );

    blocTest<EnrollmentCubit, EnrollmentState>(
      'Feb 30 is rejected rather than silently rolling into March',
      build: build,
      act: (cubit) {
        cubit.fullNameController.text = 'Test Child';
        cubit.dateOfBirthController.text = '02/30/2023';
        cubit.emergencyNameController.text = 'Elena';
        cubit.emergencyPhoneController.text = '+9715';
        return cubit.submit();
      },
      expect: () => [isA<EnrollmentValidationError>()],
    );

    blocTest<EnrollmentCubit, EnrollmentState>(
      'a missing emergency contact fails locally',
      build: build,
      act: (cubit) {
        cubit.fullNameController.text = 'Test Child';
        cubit.dateOfBirthController.text = '05/20/2023';
        return cubit.submit();
      },
      expect: () => [isA<EnrollmentValidationError>()],
    );

    blocTest<EnrollmentCubit, EnrollmentState>(
      'a backend rejection surfaces its code',
      build: () {
        when(() => repository.createKid(
              fullName: any(named: 'fullName'),
              dateOfBirth: any(named: 'dateOfBirth'),
              allergies: any(named: 'allergies'),
              nationality: any(named: 'nationality'),
              religion: any(named: 'religion'),
              homeAddress: any(named: 'homeAddress'),
              emergencyContactName: any(named: 'emergencyContactName'),
              emergencyContactPhone: any(named: 'emergencyContactPhone'),
            )).thenThrow(const ApiException(
          code: 'VALIDATION_ERROR',
          message: 'bad payload',
          statusCode: 400,
        ));
        return build();
      },
      act: (cubit) {
        fillRequiredFields(cubit);
        return cubit.submit();
      },
      expect: () => [
        isA<EnrollmentSubmitting>(),
        isA<EnrollmentSubmitError>()
            .having((s) => s.exception.code, 'code', 'VALIDATION_ERROR'),
      ],
    );

    blocTest<EnrollmentCubit, EnrollmentState>(
      'blank optional fields are sent as null, not empty strings',
      build: () {
        when(() => repository.createKid(
              fullName: any(named: 'fullName'),
              dateOfBirth: any(named: 'dateOfBirth'),
              allergies: any(named: 'allergies'),
              nationality: any(named: 'nationality'),
              religion: any(named: 'religion'),
              homeAddress: any(named: 'homeAddress'),
              emergencyContactName: any(named: 'emergencyContactName'),
              emergencyContactPhone: any(named: 'emergencyContactPhone'),
            )).thenAnswer((_) async => _createdKid());
        return build();
      },
      act: (cubit) {
        fillRequiredFields(cubit);
        cubit.allergiesController.text = '   ';
        cubit.nationalityController.text = 'Emirati';
        return cubit.submit();
      },
      verify: (_) => verify(() => repository.createKid(
            fullName: any(named: 'fullName'),
            dateOfBirth: any(named: 'dateOfBirth'),
            allergies: null,
            nationality: 'Emirati',
            religion: null,
            homeAddress: null,
            emergencyContactName: any(named: 'emergencyContactName'),
            emergencyContactPhone: any(named: 'emergencyContactPhone'),
          )).called(1),
    );
  });
}
