import 'package:nursery_shared/nursery_shared.dart';

import '../../../../core/testing/fake_failure_switch.dart';
import 'plans_repository.dart';

/// One plan in each of the three seeded categories, so all three layouts are
/// exercised offline — a single category would leave two of them unrendered.
class FakePlansRepository implements PlansRepository {
  FakePlansRepository({
    required this.failureSwitch,
    this.latency = const Duration(milliseconds: 300),
  });

  final FakeFailureSwitch failureSwitch;
  final Duration latency;

  @override
  Future<List<Plan>> fetchPlans() async {
    await Future<void>.delayed(latency);
    failureSwitch.maybeThrow();
    return const [
      Plan(
        id: 'pln_01',
        name: '3 hours / 5 Days',
        category: 'Monthly Packages',
        hoursIncluded: 60,
        hoursPerDay: 3,
        daysPerCycle: 5,
        price: 1200,
        currency: 'AED',
        badgeText: 'BEST VALUE',
        isFeatured: true,
        active: true,
      ),
      Plan(
        id: 'pln_02',
        name: 'One hour',
        category: 'Daily Subscription',
        hoursIncluded: 1,
        hoursPerDay: 1,
        daysPerCycle: 1,
        price: 35,
        currency: 'AED',
        badgeText: null,
        isFeatured: false,
        active: true,
      ),
      Plan(
        id: 'pln_03',
        name: 'Weekend Club',
        category: 'Weekly Special Offers',
        hoursIncluded: 8,
        hoursPerDay: null,
        daysPerCycle: 2,
        price: 250,
        currency: 'AED',
        badgeText: 'LIMITED TIME',
        isFeatured: false,
        active: true,
      ),
    ];
  }
}
