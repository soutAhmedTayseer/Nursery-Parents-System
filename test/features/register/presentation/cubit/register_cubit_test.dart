import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nursery_parents_system/features/auth/data/repositories/auth_repository.dart';
import 'package:nursery_parents_system/features/register/presentation/cubit/register_cubit.dart';
import 'package:nursery_parents_system/features/register/presentation/cubit/register_state.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;

  setUp(() => repository = _MockAuthRepository());

  void stubRegister({Object? throws}) {
    final call = when(() => repository.register(
          fullName: any(named: 'fullName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          phone: any(named: 'phone'),
        ));
    if (throws == null) {
      call.thenAnswer((_) async {});
    } else {
      call.thenThrow(throws);
    }
  }

  test('starts at RegisterInitial with both passwords hidden', () {
    final cubit = RegisterCubit(repository);
    expect(cubit.state, isA<RegisterInitial>());
    expect(cubit.isPasswordObscure, isTrue);
    expect(cubit.isConfirmPasswordObscure, isTrue);
  });

  blocTest<RegisterCubit, RegisterState>(
    'each visibility toggle is independent',
    build: () => RegisterCubit(repository),
    act: (cubit) => cubit.togglePasswordVisibility(),
    verify: (cubit) {
      expect(cubit.isPasswordObscure, isFalse);
      expect(cubit.isConfirmPasswordObscure, isTrue);
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits Loading then Success on a good registration',
    build: () {
      stubRegister();
      return RegisterCubit(repository);
    },
    act: (cubit) => cubit.register(
      fullName: 'Layla Hassan',
      email: 'layla@example.com',
      password: 'pw',
      confirmPassword: 'pw',
    ),
    expect: () => [isA<RegisterLoading>(), isA<RegisterSuccess>()],
  );

  blocTest<RegisterCubit, RegisterState>(
    'mismatched passwords fail locally without calling the repository',
    build: () {
      stubRegister();
      return RegisterCubit(repository);
    },
    act: (cubit) => cubit.register(
      fullName: 'Layla Hassan',
      email: 'layla@example.com',
      password: 'pw',
      confirmPassword: 'different',
    ),
    expect: () => [
      isA<RegisterError>()
          .having((state) => state.exception.code, 'code', 'PASSWORD_MISMATCH'),
    ],
    verify: (_) => verifyNever(() => repository.register(
          fullName: any(named: 'fullName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          phone: any(named: 'phone'),
        )),
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits Loading then Error carrying the backend code',
    build: () {
      stubRegister(
        throws: const ApiException(
          code: 'EMAIL_ALREADY_EXISTS',
          message: 'Email taken',
          statusCode: 409,
        ),
      );
      return RegisterCubit(repository);
    },
    act: (cubit) => cubit.register(
      fullName: 'Layla Hassan',
      email: 'layla@example.com',
      password: 'pw',
      confirmPassword: 'pw',
    ),
    expect: () => [
      isA<RegisterLoading>(),
      isA<RegisterError>().having(
        (state) => state.exception.code,
        'code',
        'EMAIL_ALREADY_EXISTS',
      ),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'a non-ApiException still ends in Error, never a stuck spinner',
    build: () {
      stubRegister(throws: TypeError());
      return RegisterCubit(repository);
    },
    act: (cubit) => cubit.register(
      fullName: 'Layla Hassan',
      email: 'layla@example.com',
      password: 'pw',
      confirmPassword: 'pw',
    ),
    expect: () => [isA<RegisterLoading>(), isA<RegisterError>()],
  );
}
