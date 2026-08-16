import 'package:nursery_shared/nursery_shared.dart';

/// How a category of plans is drawn.
///
/// The contract stores only a `category` **string** on a plan; how that renders
/// is a client concern. Mapping is by exact name, matching how the admin app
/// groups the same catalog, with [PlanLayout.monthly] as the fallback so a
/// category the nursery invents later still appears instead of vanishing.
enum PlanLayout { monthly, daily, offer }

/// One catalog section: a heading plus the plans under it.
class PlanGroup {
  const PlanGroup({
    required this.category,
    required this.layout,
    required this.plans,
  });

  final String category;
  final PlanLayout layout;
  final List<Plan> plans;

  /// Groups [plans] by their `category` string, preserving first-seen order.
  ///
  /// Order comes from the server rather than being sorted here: the nursery
  /// decides what its catalog leads with, and re-sorting client-side would
  /// silently override that.
  static List<PlanGroup> fromPlans(List<Plan> plans) {
    final byCategory = <String, List<Plan>>{};
    for (final plan in plans) {
      byCategory.putIfAbsent(plan.category, () => []).add(plan);
    }
    return [
      for (final entry in byCategory.entries)
        PlanGroup(
          category: entry.key,
          layout: layoutFor(entry.key),
          plans: entry.value,
        ),
    ];
  }

  /// Exact-match on the category names the admin app seeds
  /// (`kInitialPlanCategories`). Anything unrecognised falls back rather than
  /// throwing — an admin can create a category this app has never seen.
  static PlanLayout layoutFor(String category) => switch (category) {
        'Daily Subscription' => PlanLayout.daily,
        'Weekly Special Offers' => PlanLayout.offer,
        _ => PlanLayout.monthly,
      };
}
