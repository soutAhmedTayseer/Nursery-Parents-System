import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nursery_parents_system/features/home/data/models/schedule_item.dart';
import 'package:nursery_parents_system/features/home/data/repositories/schedule_repository.dart';
import 'package:nursery_parents_system/features/home/presentation/cubit/schedule_cubit.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _MockScheduleRepository extends Mock implements ScheduleRepository {}

const _breakfast = ScheduleItem(
  id: '1',
  startMinutes: 9 * 60,
  endMinutes: 10 * 60,
  title: 'Breakfast',
  description: 'Pears and yogurt',
  iconKey: 'breakfast',
);
const _learning = ScheduleItem(
  id: '2',
  startMinutes: 10 * 60,
  endMinutes: 11 * 60,
  title: 'Learning time',
  description: '',
  iconKey: 'learning',
);
const _arts = ScheduleItem(
  id: '3',
  startMinutes: 11 * 60,
  endMinutes: 13 * 60,
  title: 'Arts & Crafts',
  description: '',
  iconKey: 'unknown-to-this-app',
);

void main() {
  late _MockScheduleRepository repository;

  setUp(() => repository = _MockScheduleRepository());

  ScheduleCubit loaded() {
    when(repository.fetchSchedule)
        .thenAnswer((_) async => [_breakfast, _learning, _arts]);
    return ScheduleCubit(repository);
  }

  test('starts at ScheduleInitial with nothing loaded', () {
    expect(ScheduleCubit(repository).state, isA<ScheduleInitial>());
    expect(ScheduleCubit(repository).items, isEmpty);
  });

  blocTest<ScheduleCubit, ScheduleState>(
    'load emits Loading then Loaded',
    build: loaded,
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<ScheduleLoading>(),
      isA<ScheduleLoaded>().having((s) => s.items.length, 'items', 3),
    ],
  );

  blocTest<ScheduleCubit, ScheduleState>(
    'load emits Error carrying the backend code',
    build: () {
      when(repository.fetchSchedule).thenThrow(const ApiException(
        code: 'NETWORK_ERROR',
        message: 'unreachable',
        statusCode: null,
      ));
      return ScheduleCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<ScheduleLoading>(), isA<ScheduleError>()],
  );

  group('time slicing', () {
    test('midway through breakfast, breakfast is current', () async {
      final cubit = loaded();
      await cubit.load();

      const now = 9 * 60 + 30;
      expect(cubit.currentAt(now)?.title, 'Breakfast');
      expect(cubit.completedAt(now), isEmpty);
      expect(cubit.upcomingAt(now).length, 2);
    });

    test('completed items come back most recent first', () async {
      final cubit = loaded();
      await cubit.load();

      const now = 12 * 60; // during Arts
      expect(cubit.currentAt(now)?.title, 'Arts & Crafts');
      // Most recent first, so the row under the current block is the one that
      // just ended.
      expect(cubit.completedAt(now).map((i) => i.title),
          ['Learning time', 'Breakfast']);
    });

    test('before the nursery opens nothing is current but there is a next', () async {
      final cubit = loaded();
      await cubit.load();

      const now = 7 * 60;
      expect(cubit.currentAt(now), isNull);
      expect(cubit.upcomingAt(now).first.title, 'Breakfast');
    });

    test('after the last block nothing is current and all are completed', () async {
      final cubit = loaded();
      await cubit.load();

      const now = 20 * 60;
      expect(cubit.currentAt(now), isNull);
      expect(cubit.upcomingAt(now), isEmpty);
      expect(cubit.completedAt(now).length, 3);
    });
  });

  group('ScheduleItem', () {
    test('decodes the wire shape, treating a null description as empty', () {
      final item = ScheduleItem.fromJson(const {
        'id': 'sch_01',
        'title': 'Morning Circle',
        'description': null,
        'start_minutes': 540,
        'end_minutes': 600,
        'icon_key': 'circle',
      });

      expect(item.title, 'Morning Circle');
      expect(item.description, '');
      expect(item.startMinutes, 540);
    });

    test('formats the start time as a 12-hour label', () {
      expect(_breakfast.startLabel, '9:00 AM');
      expect(_arts.startLabel, '11:00 AM');
      const noon = ScheduleItem(
        id: 'x',
        startMinutes: 12 * 60 + 5,
        endMinutes: 13 * 60,
        title: 'Lunch',
        description: '',
        iconKey: null,
      );
      expect(noon.startLabel, '12:05 PM');
    });

    test('a known icon_key maps, an unknown one falls back', () {
      expect(_breakfast.icon, Icons.free_breakfast_outlined);
      // An admin can pick an icon this app has never seen; it must not throw
      // and must not render blank.
      expect(_arts.icon, Icons.schedule);
      const noKey = ScheduleItem(
        id: 'x',
        startMinutes: 0,
        endMinutes: 1,
        title: 't',
        description: '',
        iconKey: null,
      );
      expect(noKey.icon, Icons.schedule);
    });
  });
}
