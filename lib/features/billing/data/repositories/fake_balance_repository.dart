import 'package:nursery_shared/nursery_shared.dart';

import '../../../../core/testing/fake_failure_switch.dart';
import '../models/kid_balance.dart';
import 'balance_repository.dart';

/// One kid has a balance, the other has none — so the "no active plan" branch
/// is exercised offline too, not just the happy path.
class FakeBalanceRepository implements BalanceRepository {
  FakeBalanceRepository({
    required this.failureSwitch,
    this.latency = const Duration(milliseconds: 300),
  });

  final FakeFailureSwitch failureSwitch;
  final Duration latency;

  @override
  Future<KidBalance> fetchBalance(String kidId) async {
    await Future<void>.delayed(latency);
    failureSwitch.maybeThrow();
    if (kidId != 'kid_01') {
      throw const ApiException(
        code: 'KID_NOT_FOUND',
        message: 'No active subscription for this kid',
        statusCode: 404,
      );
    }
    return KidBalance(
      kidId: kidId,
      planName: '3 hours / 5 Days',
      planRenewsAt: DateTime.now().add(const Duration(days: 12)),
      baseFee: 1200,
      overtimeEntries: [
        OvertimeEntry(
          date: DateTime.now().subtract(const Duration(days: 4)),
          hours: 2,
          rate: 35,
          amount: 70,
          isPaid: false,
        ),
      ],
      overtimeAmount: 70,
      totalDue: 1270,
      amountPaid: 1200,
      outstanding: 70,
      currency: 'AED',
    );
  }
}
