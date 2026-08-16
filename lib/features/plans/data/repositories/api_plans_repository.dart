import 'package:nursery_shared/nursery_shared.dart';

import 'plans_repository.dart';

class ApiPlansRepository implements PlansRepository {
  ApiPlansRepository(this._client);

  final ApiClient _client;

  /// A catalog, not a feed — one page covers it, and the screen has no paging.
  static const int _pageSize = 100;

  @override
  Future<List<Plan>> fetchPlans() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/plans',
      queryParameters: {'page': 1, 'page_size': _pageSize},
    );
    // The server already hides inactive plans from a guardian, so there is no
    // client-side `active` filter to drift out of step with it.
    return PaginatedResult.fromJson(response.data!, Plan.fromJson).items;
  }
}
