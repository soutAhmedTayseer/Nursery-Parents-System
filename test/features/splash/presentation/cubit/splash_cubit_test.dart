import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nursery_parents_system/features/auth/data/repositories/auth_repository.dart';
import 'package:nursery_parents_system/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:nursery_parents_system/features/splash/presentation/cubit/splash_state.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;

  setUp(() => repository = _MockAuthRepository());

  test('starts at SplashInitial', () {
    expect(SplashCubit(repository).state, isA<SplashInitial>());
  });

  blocTest<SplashCubit, SplashState>(
    'routes to home when a token is already on disk',
    build: () {
      when(repository.hasSession).thenAnswer((_) async => true);
      return SplashCubit(repository);
    },
    act: (cubit) => cubit.executeSplashTimer(),
    // The splash deliberately holds for its animation before routing.
    wait: const Duration(seconds: 5),
    expect: () => [isA<SplashNavigateToHome>()],
  );

  blocTest<SplashCubit, SplashState>(
    'routes to login when there is no session',
    build: () {
      when(repository.hasSession).thenAnswer((_) async => false);
      return SplashCubit(repository);
    },
    act: (cubit) => cubit.executeSplashTimer(),
    wait: const Duration(seconds: 5),
    expect: () => [isA<SplashNavigateToLogin>()],
  );

  blocTest<SplashCubit, SplashState>(
    'a failed session read routes to login rather than crashing the splash',
    build: () {
      when(repository.hasSession).thenThrow(const ApiException(
        code: 'NETWORK_ERROR',
        message: 'keychain unavailable',
        statusCode: null,
      ));
      return SplashCubit(repository);
    },
    act: (cubit) => cubit.executeSplashTimer(),
    wait: const Duration(seconds: 5),
    expect: () => [isA<SplashNavigateToLogin>()],
  );
}
