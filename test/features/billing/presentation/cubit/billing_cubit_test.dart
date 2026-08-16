import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nursery_parents_system/features/billing/data/models/kid_balance.dart';
import 'package:nursery_parents_system/features/billing/data/repositories/balance_repository.dart';
import 'package:nursery_parents_system/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:nursery_parents_system/features/billing/presentation/cubit/billing_state.dart';
import 'package:nursery_parents_system/features/home/data/models/kid_home_info.dart';
import 'package:nursery_parents_system/features/home/data/repositories/kids_repository.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _MockKidsRepository extends Mock implements KidsRepository {}

class _MockBalanceRepository extends Mock implements BalanceRepository {}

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

const _balance = KidBalance(
  kidId: 'kid_01',
  planName: '3 hours / 5 Days',
  planRenewsAt: null,
  baseFee: 1200,
  overtimeEntries: [],
  overtimeAmount: 70,
  totalDue: 1270,
  amountPaid: 1200,
  outstanding: 70,
  currency: 'AED',
);

const _noSubscription = ApiException(
  code: 'KID_NOT_FOUND',
  message: 'No active subscription for this kid',
  statusCode: 404,
);

void main() {
  late _MockKidsRepository kids;
  late _MockBalanceRepository balances;

  setUp(() {
    kids = _MockKidsRepository();
    balances = _MockBalanceRepository();
  });

  BillingCubit build() => BillingCubit(kids, balances);

  test('starts at BillingInitial', () {
    expect(build().state, isA<BillingInitial>());
  });

  blocTest<BillingCubit, BillingState>(
    'load selects the first kid and loads their balance',
    build: () {
      when(kids.fetchMyKids).thenAnswer((_) async => [_leo, _mia]);
      when(() => balances.fetchBalance('kid_01')).thenAnswer((_) async => _balance);
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<BillingLoading>(),
      isA<BillingLoaded>()
          .having((s) => s.selectedKid.kid.id, 'selectedKid', 'kid_01')
          .having((s) => s.balance?.outstanding, 'outstanding', 70),
    ],
  );

  blocTest<BillingCubit, BillingState>(
    'a guardian with no children emits BillingNoKids',
    build: () {
      when(kids.fetchMyKids).thenAnswer((_) async => <KidHomeInfo>[]);
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<BillingLoading>(), isA<BillingNoKids>()],
  );

  blocTest<BillingCubit, BillingState>(
    'KID_NOT_FOUND on the balance means "no active plan", not a screen error',
    build: () {
      when(kids.fetchMyKids).thenAnswer((_) async => [_leo]);
      when(() => balances.fetchBalance('kid_01')).thenThrow(_noSubscription);
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<BillingLoading>(),
      isA<BillingLoaded>().having((s) => s.balance, 'balance', isNull),
    ],
  );

  blocTest<BillingCubit, BillingState>(
    'any other balance error still surfaces as BillingError',
    build: () {
      when(kids.fetchMyKids).thenAnswer((_) async => [_leo]);
      when(() => balances.fetchBalance('kid_01')).thenThrow(const ApiException(
        code: 'NETWORK_ERROR',
        message: 'unreachable',
        statusCode: null,
      ));
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<BillingLoading>(),
      isA<BillingError>()
          .having((s) => s.exception.code, 'code', 'NETWORK_ERROR'),
    ],
  );

  blocTest<BillingCubit, BillingState>(
    'a load-time failure to fetch kids surfaces as BillingError',
    build: () {
      when(kids.fetchMyKids).thenThrow(const ApiException(
        code: 'UNAUTHORIZED',
        message: 'no token',
        statusCode: 401,
      ));
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<BillingLoading>(),
      isA<BillingError>().having((s) => s.exception.code, 'code', 'UNAUTHORIZED'),
    ],
  );

  blocTest<BillingCubit, BillingState>(
    'changeChild switches kid and reloads the balance',
    build: () {
      when(kids.fetchMyKids).thenAnswer((_) async => [_leo, _mia]);
      when(() => balances.fetchBalance('kid_01')).thenAnswer((_) async => _balance);
      when(() => balances.fetchBalance('kid_02')).thenThrow(_noSubscription);
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.changeChild('kid_02');
    },
    skip: 2,
    expect: () => [
      isA<BillingLoading>(),
      isA<BillingLoaded>()
          .having((s) => s.selectedKid.kid.id, 'selectedKid', 'kid_02')
          .having((s) => s.balance, 'balance', isNull),
    ],
  );
}
