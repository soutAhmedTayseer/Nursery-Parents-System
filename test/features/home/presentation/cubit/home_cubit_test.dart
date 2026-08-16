import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nursery_parents_system/features/home/data/models/kid_home_info.dart';
import 'package:nursery_parents_system/features/home/data/repositories/kids_repository.dart';
import 'package:nursery_parents_system/features/home/presentation/cubit/home_cubit.dart';
import 'package:nursery_parents_system/features/home/presentation/cubit/home_state.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _MockKidsRepository extends Mock implements KidsRepository {}

Kid _kid(String id, String fullName) => Kid(
      id: id,
      fullName: fullName,
      dateOfBirth: DateTime(2022, 4, 18),
      photoUrl: '',
      qrPayload: '$id.demo',
      status: KidStatus.active,
      allergies: null,
      medicalNotes: null,
      emergencyContactName: 'Elena Rodriguez',
      emergencyContactPhone: '+971500000000',
      createdBy: 'guardian',
      createdAt: DateTime(2026, 2, 1),
      approvedAt: DateTime(2026, 2, 1),
      approvedBy: 'adm_01',
    );

KidHomeInfo _info(
  String id,
  String fullName, {
  bool checkedIn = false,
  bool subscribed = false,
}) =>
    KidHomeInfo(
      kid: _kid(id, fullName),
      activeSession: checkedIn
          ? ActiveSessionInfo(id: 'ses_$id', checkedInAt: DateTime(2026, 8, 16, 7))
          : null,
      subscription: subscribed
          ? const SubscriptionSummary(
              planName: '3 hours / 5 Days', hoursRemaining: 42.5, expiresAt: null)
          : null,
    );

final _leo = _info('kid_01', 'Leo Alexander', checkedIn: true, subscribed: true);
final _mia = _info('kid_02', 'Mia Woods');

void main() {
  late _MockKidsRepository repository;

  setUp(() => repository = _MockKidsRepository());

  test('starts at HomeInitial with nothing selected', () {
    final cubit = HomeCubit(repository);
    expect(cubit.state, isA<HomeInitial>());
    expect(cubit.selectedKidInfo, isNull);
    expect(cubit.kids, isEmpty);
  });

  blocTest<HomeCubit, HomeState>(
    'load emits Loading then Loaded, selecting the first kid',
    build: () {
      when(repository.fetchMyKids).thenAnswer((_) async => [_leo, _mia]);
      return HomeCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<HomeLoading>(),
      isA<HomeLoaded>()
          .having((s) => s.kids.length, 'kids', 2)
          .having((s) => s.selected?.kid.id, 'selected', 'kid_01'),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'the checked-in, subscribed kid carries its live status through',
    build: () {
      when(repository.fetchMyKids).thenAnswer((_) async => [_leo, _mia]);
      return HomeCubit(repository);
    },
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.selectedKidInfo?.isCheckedIn, isTrue);
      expect(cubit.selectedKidInfo?.subscription?.hoursRemaining, 42.5);
    },
  );

  blocTest<HomeCubit, HomeState>(
    'a guardian with no children loads cleanly with nothing selected',
    build: () {
      when(repository.fetchMyKids).thenAnswer((_) async => <KidHomeInfo>[]);
      return HomeCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<HomeLoading>(),
      isA<HomeLoaded>().having((s) => s.selected, 'selected', isNull),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'load emits Error and keeps no partial state',
    build: () {
      when(repository.fetchMyKids).thenThrow(const ApiException(
        code: 'NETWORK_ERROR',
        message: 'unreachable',
        statusCode: null,
      ));
      return HomeCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<HomeLoading>(),
      isA<HomeError>()
          .having((state) => state.exception.code, 'code', 'NETWORK_ERROR'),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'selectKid switches the shown child',
    build: () {
      when(repository.fetchMyKids).thenAnswer((_) async => [_leo, _mia]);
      return HomeCubit(repository);
    },
    act: (cubit) async {
      await cubit.load();
      cubit.selectKid('kid_02');
    },
    skip: 2,
    expect: () => [
      isA<HomeLoaded>()
          .having((s) => s.selected?.kid.id, 'selected', 'kid_02'),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'reselecting the same kid emits nothing',
    build: () {
      when(repository.fetchMyKids).thenAnswer((_) async => [_leo, _mia]);
      return HomeCubit(repository);
    },
    act: (cubit) async {
      await cubit.load();
      cubit.selectKid('kid_01');
      cubit.selectKid('kid_99'); // not one of theirs
    },
    skip: 2,
    expect: () => <HomeState>[],
  );

  blocTest<HomeCubit, HomeState>(
    'a refresh keeps the chosen child rather than snapping back to the first',
    build: () {
      when(repository.fetchMyKids).thenAnswer((_) async => [_leo, _mia]);
      return HomeCubit(repository);
    },
    act: (cubit) async {
      await cubit.load();
      cubit.selectKid('kid_02');
      await cubit.load();
    },
    verify: (cubit) => expect(cubit.selectedKidInfo?.kid.id, 'kid_02'),
  );
}
