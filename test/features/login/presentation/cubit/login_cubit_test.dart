import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nursery_parents_system/features/auth/data/repositories/auth_repository.dart';
import 'package:nursery_parents_system/features/login/presentation/cubit/login_cubit.dart';
import 'package:nursery_parents_system/features/login/presentation/cubit/login_state.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

const _invalidCredentials = ApiException(
  code: 'INVALID_CREDENTIALS',
  message: 'Wrong email or password',
  statusCode: 401,
);

void main() {
  late _MockAuthRepository repository;

  setUp(() => repository = _MockAuthRepository());

  test('starts at LoginInitial with the password hidden', () {
    final cubit = LoginCubit(repository);
    expect(cubit.state, isA<LoginInitial>());
    expect(cubit.isPasswordObscure, isTrue);
  });

  blocTest<LoginCubit, LoginState>(
    'togglePasswordVisibility flips the flag and reports it',
    build: () => LoginCubit(repository),
    act: (cubit) => cubit.togglePasswordVisibility(),
    expect: () => [
      isA<LoginPasswordVisibilityChanged>()
          .having((state) => state.isObscure, 'isObscure', isFalse),
    ],
    verify: (cubit) => expect(cubit.isPasswordObscure, isFalse),
  );

  blocTest<LoginCubit, LoginState>(
    'emits Loading then Success on a good login',
    build: () {
      when(() => repository.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async {});
      return LoginCubit(repository);
    },
    act: (cubit) => cubit.login('layla@example.com', 'pw'),
    expect: () => [isA<LoginLoading>(), isA<LoginSuccess>()],
  );

  blocTest<LoginCubit, LoginState>(
    'trims the email before sending it',
    build: () {
      when(() => repository.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async {});
      return LoginCubit(repository);
    },
    act: (cubit) => cubit.login('  layla@example.com  ', 'pw'),
    verify: (_) => verify(
      () => repository.login(email: 'layla@example.com', password: 'pw'),
    ).called(1),
  );

  blocTest<LoginCubit, LoginState>(
    'emits Loading then Error carrying the backend code',
    build: () {
      when(() => repository.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenThrow(_invalidCredentials);
      return LoginCubit(repository);
    },
    act: (cubit) => cubit.login('layla@example.com', 'wrong'),
    expect: () => [
      isA<LoginLoading>(),
      isA<LoginError>().having(
        (state) => state.exception.code,
        'code',
        'INVALID_CREDENTIALS',
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'an admin account surfaces as FORBIDDEN rather than signing in',
    build: () {
      when(() => repository.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenThrow(const ApiException(
        code: 'FORBIDDEN',
        message: 'This account is not a guardian',
        statusCode: 403,
      ));
      return LoginCubit(repository);
    },
    act: (cubit) => cubit.login('nadia@nursery.example', 'pw'),
    expect: () => [
      isA<LoginLoading>(),
      isA<LoginError>()
          .having((state) => state.exception.code, 'code', 'FORBIDDEN'),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'a non-ApiException still ends in Error, never a stuck spinner',
    build: () {
      when(() => repository.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenThrow(TypeError());
      return LoginCubit(repository);
    },
    act: (cubit) => cubit.login('layla@example.com', 'pw'),
    expect: () => [isA<LoginLoading>(), isA<LoginError>()],
  );
}
