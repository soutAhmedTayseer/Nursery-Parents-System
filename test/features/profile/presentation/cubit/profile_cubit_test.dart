import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nursery_parents_system/features/auth/data/repositories/auth_repository.dart';
import 'package:nursery_parents_system/features/profile/data/repositories/guardian_repository.dart';
import 'package:nursery_parents_system/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:nursery_parents_system/features/profile/presentation/cubit/profile_state.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockGuardianRepository extends Mock implements GuardianRepository {}

final _guardian = Guardian(
  id: 'gdn_01',
  fullName: 'Layla Hassan',
  email: 'layla@example.com',
  phone: '+971500000001',
  authProvider: 'email',
  createdAt: DateTime(2026, 1, 12, 8, 30),
);

final _saved = Guardian(
  id: 'gdn_01',
  fullName: 'Layla H. Hassan',
  email: 'layla@example.com',
  phone: '+971500000009',
  authProvider: 'email',
  createdAt: DateTime(2026, 1, 12, 8, 30),
);

const _networkError = ApiException(
  code: 'NETWORK_ERROR',
  message: 'unreachable',
  statusCode: null,
);

void main() {
  late _MockAuthRepository auth;
  late _MockGuardianRepository guardians;

  setUp(() {
    auth = _MockAuthRepository();
    guardians = _MockGuardianRepository();
  });

  ProfileCubit build() => ProfileCubit(auth, guardians);

  test('starts at ProfileInitial with no guardian', () {
    final cubit = build();
    expect(cubit.state, isA<ProfileInitial>());
    expect(cubit.guardian, isNull);
  });

  group('load', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits Loading then Loaded and keeps the guardian on the cubit',
      build: () {
        when(guardians.fetchProfile).thenAnswer((_) async => _guardian);
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<ProfileLoading>(),
        isA<ProfileLoaded>()
            .having((state) => state.guardian.fullName, 'fullName', 'Layla Hassan'),
      ],
      verify: (cubit) => expect(cubit.guardian, _guardian),
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits Loading then Error, leaving no stale guardian behind',
      build: () {
        when(guardians.fetchProfile).thenThrow(_networkError);
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<ProfileLoading>(),
        isA<ProfileError>()
            .having((state) => state.exception.code, 'code', 'NETWORK_ERROR'),
      ],
      verify: (cubit) => expect(cubit.guardian, isNull),
    );
  });

  group('updateProfile', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits EditLoading, EditSuccess, then Loaded with what the server stored',
      build: () {
        when(() => guardians.updateProfile(
              fullName: any(named: 'fullName'),
              email: any(named: 'email'),
              phone: any(named: 'phone'),
            )).thenAnswer((_) async => _saved);
        return build();
      },
      act: (cubit) => cubit.updateProfile(
        name: 'Layla H. Hassan',
        email: 'layla@example.com',
        phone: '+971500000009',
      ),
      expect: () => [
        isA<ProfileEditLoading>(),
        isA<ProfileEditSuccess>(),
        // The card underneath the dialog repaints from the server's copy, not
        // from what was typed.
        isA<ProfileLoaded>().having(
          (state) => state.guardian.fullName,
          'fullName',
          'Layla H. Hassan',
        ),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'trims every field before sending it',
      build: () {
        when(() => guardians.updateProfile(
              fullName: any(named: 'fullName'),
              email: any(named: 'email'),
              phone: any(named: 'phone'),
            )).thenAnswer((_) async => _saved);
        return build();
      },
      act: (cubit) => cubit.updateProfile(
        name: '  Layla H. Hassan  ',
        email: ' layla@example.com ',
        phone: ' +971500000009 ',
      ),
      verify: (_) => verify(() => guardians.updateProfile(
            fullName: 'Layla H. Hassan',
            email: 'layla@example.com',
            phone: '+971500000009',
          )).called(1),
    );

    blocTest<ProfileCubit, ProfileState>(
      'a failed save surfaces the code and does not emit Loaded',
      build: () {
        when(() => guardians.updateProfile(
              fullName: any(named: 'fullName'),
              email: any(named: 'email'),
              phone: any(named: 'phone'),
            )).thenThrow(const ApiException(
          code: 'VALIDATION_ERROR',
          message: 'bad email',
          statusCode: 400,
        ));
        return build();
      },
      act: (cubit) => cubit.updateProfile(
        name: 'Layla',
        email: 'not-an-email',
        phone: '+971500000009',
      ),
      expect: () => [
        isA<ProfileEditLoading>(),
        isA<ProfileEditError>()
            .having((state) => state.exception.code, 'code', 'VALIDATION_ERROR'),
      ],
    );
  });

  group('logout', () {
    blocTest<ProfileCubit, ProfileState>(
      'calls the repository, drops the guardian, then reports success',
      build: () {
        when(guardians.fetchProfile).thenAnswer((_) async => _guardian);
        when(auth.logout).thenAnswer((_) async {});
        return build();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.logout();
      },
      skip: 2, // the load's Loading/Loaded, covered above
      expect: () => [isA<ProfileLogoutLoading>(), isA<ProfileLogoutSuccess>()],
      verify: (cubit) {
        verify(auth.logout).called(1);
        // Nothing of the signed-out guardian is left for the next screen.
        expect(cubit.guardian, isNull);
      },
    );
  });
}
