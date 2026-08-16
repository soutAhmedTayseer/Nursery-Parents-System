import 'package:nursery_shared/nursery_shared.dart';

import '../../../../core/testing/fake_failure_switch.dart';
import '../models/kid_home_info.dart';
import 'kids_repository.dart';

/// Two children, so the selector has something to switch between — one child
/// would hide every bug in the switching path. Leo is checked in and on a
/// plan; Mia is neither, so both branches of the home card render offline too.
class FakeKidsRepository implements KidsRepository {
  FakeKidsRepository({
    required this.failureSwitch,
    this.latency = const Duration(milliseconds: 300),
  });

  final FakeFailureSwitch failureSwitch;
  final Duration latency;

  @override
  Future<List<KidHomeInfo>> fetchMyKids() async {
    await Future<void>.delayed(latency);
    failureSwitch.maybeThrow();
    return [
      KidHomeInfo(
        kid: _kid('kid_01', 'Leo Alexander', KidStatus.active),
        activeSession: ActiveSessionInfo(
          id: 'ses_fake_01',
          checkedInAt: DateTime.now().subtract(const Duration(minutes: 47)),
        ),
        subscription: const SubscriptionSummary(
          planName: '3 hours / 5 Days',
          hoursRemaining: 42.5,
          expiresAt: null,
        ),
      ),
      KidHomeInfo(
        kid: _kid('kid_02', 'Mia Woods', KidStatus.active),
        activeSession: null,
        subscription: null,
      ),
    ];
  }

  @override
  Future<Kid> createKid({
    required String fullName,
    required DateTime dateOfBirth,
    String? allergies,
    String? nationality,
    String? religion,
    String? homeAddress,
    required String emergencyContactName,
    required String emergencyContactPhone,
  }) async {
    await Future<void>.delayed(latency);
    failureSwitch.maybeThrow();
    return Kid(
      id: 'kid_fake_${DateTime.now().microsecondsSinceEpoch}',
      fullName: fullName,
      dateOfBirth: dateOfBirth,
      photoUrl: '',
      qrPayload: 'fake.new-kid',
      status: KidStatus.pendingApproval,
      allergies: allergies,
      medicalNotes: null,
      emergencyContactName: emergencyContactName,
      emergencyContactPhone: emergencyContactPhone,
      createdBy: 'guardian',
      createdAt: DateTime.now(),
      approvedAt: null,
      approvedBy: null,
      nationality: nationality,
      religion: religion,
      homeAddress: homeAddress,
    );
  }

  static Kid _kid(String id, String fullName, KidStatus status) => Kid(
        id: id,
        fullName: fullName,
        dateOfBirth: DateTime(2022, 4, 18),
        // Empty, not null: that is how the shared model spells "no photo".
        photoUrl: '',
        qrPayload: '$id.fake',
        status: status,
        allergies: null,
        medicalNotes: null,
        emergencyContactName: 'Elena Rodriguez',
        emergencyContactPhone: '+971 50 000 0000',
        createdBy: 'guardian',
        createdAt: DateTime(2026, 2, 1),
        approvedAt: DateTime(2026, 2, 1),
        approvedBy: 'adm_01',
      );
}
