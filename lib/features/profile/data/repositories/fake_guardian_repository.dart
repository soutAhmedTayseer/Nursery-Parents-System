import 'package:nursery_shared/nursery_shared.dart';

import '../../../../core/testing/fake_failure_switch.dart';
import 'guardian_repository.dart';

/// Holds one guardian in memory so edits survive reopening the dialog, which is
/// the only behaviour the Profile screen can actually show.
class FakeGuardianRepository implements GuardianRepository {
  FakeGuardianRepository({
    required this.failureSwitch,
    this.latency = const Duration(milliseconds: 300),
  });

  final FakeFailureSwitch failureSwitch;
  final Duration latency;

  Guardian _guardian = Guardian(
    id: 'gdn_01',
    fullName: 'Elena Rodriguez',
    email: 'elena.rod@example.com',
    phone: '+971 50 000 0000',
    authProvider: 'email',
    createdAt: DateTime(2026, 1, 12, 8, 30),
  );

  @override
  Future<Guardian> fetchProfile() async {
    await Future<void>.delayed(latency);
    failureSwitch.maybeThrow();
    return _guardian;
  }

  @override
  Future<Guardian> updateProfile({
    required String fullName,
    required String email,
    required String phone,
  }) async {
    await Future<void>.delayed(latency);
    failureSwitch.maybeThrow();
    _guardian = Guardian(
      id: _guardian.id,
      fullName: fullName,
      email: email,
      phone: phone,
      authProvider: _guardian.authProvider,
      createdAt: _guardian.createdAt,
    );
    return _guardian;
  }
}
