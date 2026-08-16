import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nursery_parents_system/features/plans/data/models/plan_group.dart';
import 'package:nursery_parents_system/features/plans/data/repositories/plans_repository.dart';
import 'package:nursery_parents_system/features/plans/presentation/cubit/plans_cubit.dart';
import 'package:nursery_parents_system/features/plans/presentation/cubit/plans_state.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _MockPlansRepository extends Mock implements PlansRepository {}

Plan _plan(String id, String name, String category) => Plan(
      id: id,
      name: name,
      category: category,
      hoursIncluded: 60,
      hoursPerDay: 3,
      daysPerCycle: 5,
      price: 1200,
      currency: 'AED',
      badgeText: null,
      isFeatured: false,
      active: true,
    );

void main() {
  late _MockPlansRepository repository;

  setUp(() => repository = _MockPlansRepository());

  test('starts at PlansInitial with no groups', () {
    final cubit = PlansCubit(repository);
    expect(cubit.state, isA<PlansInitial>());
    expect(cubit.groups, isEmpty);
  });

  blocTest<PlansCubit, PlansState>(
    'load emits Loading then Loaded with plans grouped by category',
    build: () {
      when(repository.fetchPlans).thenAnswer((_) async => [
            _plan('pln_01', '3 hours / 5 Days', 'Monthly Packages'),
            _plan('pln_02', '5 hours / 5 Days', 'Monthly Packages'),
            _plan('pln_03', 'One hour', 'Daily Subscription'),
          ]);
      return PlansCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<PlansLoading>(),
      isA<PlansLoaded>()
          .having((s) => s.groups.length, 'groups', 2)
          .having((s) => s.groups.first.plans.length, 'first group size', 2),
    ],
  );

  blocTest<PlansCubit, PlansState>(
    'load emits Error carrying the backend code',
    build: () {
      when(repository.fetchPlans).thenThrow(const ApiException(
        code: 'NETWORK_ERROR',
        message: 'unreachable',
        statusCode: null,
      ));
      return PlansCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<PlansLoading>(),
      isA<PlansError>()
          .having((s) => s.exception.code, 'code', 'NETWORK_ERROR'),
    ],
  );

  blocTest<PlansCubit, PlansState>(
    'an empty catalog loads cleanly rather than erroring',
    build: () {
      when(repository.fetchPlans).thenAnswer((_) async => <Plan>[]);
      return PlansCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<PlansLoading>(),
      isA<PlansLoaded>().having((s) => s.groups, 'groups', isEmpty),
    ],
  );

  blocTest<PlansCubit, PlansState>(
    'selectPlan reports the tap and puts the catalog straight back',
    build: () {
      when(repository.fetchPlans).thenAnswer(
        (_) async => [_plan('pln_01', '3 hours / 5 Days', 'Monthly Packages')],
      );
      return PlansCubit(repository);
    },
    act: (cubit) async {
      await cubit.load();
      cubit.selectPlan('3 hours / 5 Days');
    },
    skip: 2,
    expect: () => [
      isA<PlanSelected>()
          .having((s) => s.planName, 'planName', '3 hours / 5 Days'),
      // Restored, so the list is never replaced by a state it cannot render.
      isA<PlansLoaded>().having((s) => s.groups.length, 'groups', 1),
    ],
  );

  group('PlanGroup', () {
    test('preserves the server\'s category order', () {
      final groups = PlanGroup.fromPlans([
        _plan('a', 'x', 'Daily Subscription'),
        _plan('b', 'y', 'Monthly Packages'),
        _plan('c', 'z', 'Daily Subscription'),
      ]);

      // Server order wins — re-sorting would override what the nursery leads
      // its catalog with.
      expect(groups.map((g) => g.category), ['Daily Subscription', 'Monthly Packages']);
      expect(groups.first.plans.length, 2);
    });

    test('maps the seeded categories to their layouts', () {
      expect(PlanGroup.layoutFor('Monthly Packages'), PlanLayout.monthly);
      expect(PlanGroup.layoutFor('Daily Subscription'), PlanLayout.daily);
      expect(PlanGroup.layoutFor('Weekly Special Offers'), PlanLayout.offer);
    });

    test('an unknown category falls back instead of disappearing', () {
      // An admin can invent a category this app has never seen.
      expect(PlanGroup.layoutFor('Summer Camp 2027'), PlanLayout.monthly);
    });
  });
}
