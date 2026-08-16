import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nursery_parents_system/features/history/data/models/attendance_summary.dart';
import 'package:nursery_parents_system/features/history/data/repositories/attendance_repository.dart';
import 'package:nursery_parents_system/features/history/presentation/cubit/history_cubit.dart';
import 'package:nursery_parents_system/features/history/presentation/cubit/history_state.dart';
import 'package:nursery_parents_system/features/home/data/models/kid_home_info.dart';
import 'package:nursery_parents_system/features/home/data/repositories/kids_repository.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _MockKidsRepository extends Mock implements KidsRepository {}

class _MockAttendanceRepository extends Mock implements AttendanceRepository {}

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

final _leo = KidHomeInfo(kid: _kid('kid_01', 'Leo Alexander'), activeSession: null, subscription: null);
final _mia = KidHomeInfo(kid: _kid('kid_02', 'Mia Woods'), activeSession: null, subscription: null);

const _summary = AttendanceSummary(
  month: '2026-08',
  daysAttended: 14,
  totalHours: 42,
  overtimeHours: 3.5,
  days: [],
);

void main() {
  late _MockKidsRepository kids;
  late _MockAttendanceRepository attendance;

  setUp(() {
    kids = _MockKidsRepository();
    attendance = _MockAttendanceRepository();
  });

  HistoryCubit build() => HistoryCubit(kids, attendance);

  test('starts at HistoryInitial with the current month selected', () {
    final cubit = build();
    expect(cubit.state, isA<HistoryInitial>());
    // Format only: YYYY-MM, four digits then a dash then two digits.
    expect(RegExp(r'^\d{4}-\d{2}$').hasMatch(cubit.selectedMonth), isTrue);
  });

  test('availableMonths lists the last 12 months, newest first', () {
    final cubit = build();
    final months = cubit.availableMonths;
    expect(months.length, 12);
    expect(months.first, cubit.selectedMonth);
    // Strictly descending — no duplicate or out-of-order month.
    expect(months, List<String>.from(months)..sort((a, b) => b.compareTo(a)));
  });

  blocTest<HistoryCubit, HistoryState>(
    'load selects the first kid and loads their attendance',
    build: () {
      when(kids.fetchMyKids).thenAnswer((_) async => [_leo, _mia]);
      when(() => attendance.fetchAttendance('kid_01', any()))
          .thenAnswer((_) async => _summary);
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<HistoryLoading>(),
      isA<HistoryLoaded>()
          .having((s) => s.selectedKid.kid.id, 'selectedKid', 'kid_01')
          .having((s) => s.summary?.daysAttended, 'daysAttended', 14),
    ],
  );

  blocTest<HistoryCubit, HistoryState>(
    'a guardian with no children emits HistoryNoKids',
    build: () {
      when(kids.fetchMyKids).thenAnswer((_) async => <KidHomeInfo>[]);
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<HistoryLoading>(), isA<HistoryNoKids>()],
  );

  blocTest<HistoryCubit, HistoryState>(
    'load emits HistoryError on failure',
    build: () {
      when(kids.fetchMyKids).thenThrow(const ApiException(
        code: 'NETWORK_ERROR',
        message: 'unreachable',
        statusCode: null,
      ));
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<HistoryLoading>(),
      isA<HistoryError>().having((s) => s.exception.code, 'code', 'NETWORK_ERROR'),
    ],
  );

  blocTest<HistoryCubit, HistoryState>(
    'changeChild switches kid and reloads attendance for the same month',
    build: () {
      when(kids.fetchMyKids).thenAnswer((_) async => [_leo, _mia]);
      when(() => attendance.fetchAttendance('kid_01', any()))
          .thenAnswer((_) async => _summary);
      when(() => attendance.fetchAttendance('kid_02', any()))
          .thenAnswer((_) async => const AttendanceSummary(
                month: '2026-08', daysAttended: 0, totalHours: 0, overtimeHours: 0, days: [],
              ));
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.changeChild('kid_02');
    },
    skip: 2,
    expect: () => [
      isA<HistoryLoading>(),
      isA<HistoryLoaded>()
          .having((s) => s.selectedKid.kid.id, 'selectedKid', 'kid_02')
          .having((s) => s.summary?.daysAttended, 'daysAttended', 0),
    ],
  );

  blocTest<HistoryCubit, HistoryState>(
    'changeMonth reloads for the newly selected month',
    build: () {
      when(kids.fetchMyKids).thenAnswer((_) async => [_leo]);
      when(() => attendance.fetchAttendance('kid_01', any()))
          .thenAnswer((_) async => _summary);
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.changeMonth('2026-07');
    },
    skip: 2,
    verify: (_) => verify(() => attendance.fetchAttendance('kid_01', '2026-07')).called(1),
  );

  blocTest<HistoryCubit, HistoryState>(
    'reselecting the same month does nothing',
    build: () {
      when(kids.fetchMyKids).thenAnswer((_) async => [_leo]);
      when(() => attendance.fetchAttendance('kid_01', any()))
          .thenAnswer((_) async => _summary);
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.changeMonth(cubit.selectedMonth);
    },
    skip: 2, // load() itself emits Loading, Loaded
    expect: () => <HistoryState>[],
  );
}
