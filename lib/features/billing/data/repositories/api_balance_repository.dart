import 'package:nursery_shared/nursery_shared.dart';

import '../models/kid_balance.dart';
import 'balance_repository.dart';

class ApiBalanceRepository implements BalanceRepository {
  ApiBalanceRepository(this._client);

  final ApiClient _client;

  @override
  Future<KidBalance> fetchBalance(String kidId) async {
    final response =
        await _client.get<Map<String, dynamic>>('/kids/$kidId/balance');
    return KidBalance.fromJson(response.data!);
  }
}
