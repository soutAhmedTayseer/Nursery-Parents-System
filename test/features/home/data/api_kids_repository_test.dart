import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursery_parents_system/features/home/data/repositories/api_kids_repository.dart';
import 'package:nursery_shared/nursery_shared.dart';

class _NoTokens implements TokenStorage {
  @override
  Future<String?> readAccessToken() async => null;
  @override
  Future<String?> readRefreshToken() async => null;
  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}
  @override
  Future<void> clear() async {}
}

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;
  RequestOptions? lastRequest;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromBytes(utf8.encode(jsonEncode(body)), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }
}

Map<String, dynamic> _kidJson(
  String id,
  String name, {
  String? photoUrl,
  String status = 'active',
  Map<String, dynamic>? activeSession,
  Map<String, dynamic>? subscription,
}) =>
    {
      'id': id,
      'full_name': name,
      'date_of_birth': '2022-04-18',
      'photo_url': photoUrl,
      'qr_payload': '$id.9f2a',
      'status': status,
      'allergies': null,
      'medical_notes': null,
      'emergency_contact_name': 'Layla Hassan',
      'emergency_contact_phone': '+971500000001',
      'created_by': 'guardian',
      'created_at': '2026-02-01T09:00:00Z',
      'approved_at': null,
      'approved_by': null,
      'active_session': activeSession,
      'subscription': subscription,
    };

void main() {
  ({ApiKidsRepository repository, _StubAdapter adapter}) subject(
    int status,
    Map<String, dynamic> body,
  ) {
    final adapter = _StubAdapter(status, body);
    final client = ApiClient(baseUrl: 'https://api.test', tokenStorage: _NoTokens())
      ..dio.httpClientAdapter = adapter;
    return (repository: ApiKidsRepository(client), adapter: adapter);
  }

  test('reads GET /kids and unwraps the paginated envelope', () async {
    final s = subject(200, {
      'items': [_kidJson('kid_01', 'Leo Alexander'), _kidJson('kid_02', 'Mia Woods')],
      'total': 2,
      'page': 1,
      'page_size': 50,
    });

    final kids = await s.repository.fetchMyKids();

    expect(s.adapter.lastRequest?.path, '/kids');
    expect(kids.map((info) => info.kid.fullName), ['Leo Alexander', 'Mia Woods']);
  });

  test('sends no status filter, so a pending child still appears', () async {
    final s = subject(200, {
      'items': [_kidJson('kid_03', 'Youssef Adel', status: 'pending_approval')],
      'total': 1,
      'page': 1,
      'page_size': 50,
    });

    final kids = await s.repository.fetchMyKids();

    // A just-enrolled child must not look like it vanished.
    expect(s.adapter.lastRequest?.queryParameters.containsKey('status'), isFalse);
    expect(kids.single.kid.status, KidStatus.pendingApproval);
  });

  test('a null photo_url decodes as no photo rather than throwing', () async {
    final s = subject(200, {
      'items': [_kidJson('kid_01', 'Leo Alexander')],
      'total': 1,
      'page': 1,
      'page_size': 50,
    });

    final kids = await s.repository.fetchMyKids();

    expect(kids.single.kid.photoUrl, '');
  });

  test('decodes active_session and subscription when present', () async {
    final s = subject(200, {
      'items': [
        _kidJson(
          'kid_01',
          'Leo Alexander',
          activeSession: {'id': 'ses_02', 'checked_in_at': '2026-08-16T07:32:00Z'},
          subscription: {'plan_name': '3 hours / 5 Days', 'hours_remaining': 42.5, 'expires_at': null},
        ),
      ],
      'total': 1,
      'page': 1,
      'page_size': 50,
    });

    final info = (await s.repository.fetchMyKids()).single;

    expect(info.isCheckedIn, isTrue);
    expect(info.activeSession?.id, 'ses_02');
    expect(info.subscription?.hoursRemaining, 42.5);
  });

  test('both fields are null for a kid with neither', () async {
    final s = subject(200, {
      'items': [_kidJson('kid_02', 'Mia Woods')],
      'total': 1,
      'page': 1,
      'page_size': 50,
    });

    final info = (await s.repository.fetchMyKids()).single;

    expect(info.isCheckedIn, isFalse);
    expect(info.subscription, isNull);
  });

  test('surfaces a backend error as an ApiException with its code', () async {
    final s = subject(401, {
      'error': {'code': 'UNAUTHORIZED', 'message': 'no token'},
    });

    await expectLater(
      s.repository.fetchMyKids,
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'UNAUTHORIZED')),
    );
  });

  group('createKid', () {
    test('POSTs the five fields the contract stores', () async {
      final s = subject(201, _kidJson('kid_new', 'Test Child', status: 'pending_approval'));

      final kid = await s.repository.createKid(
        fullName: 'Test Child',
        dateOfBirth: DateTime(2023, 5, 20),
        allergies: 'Peanuts',
        nationality: 'Emirati',
        religion: null,
        homeAddress: '12 Corniche St',
        emergencyContactName: 'Elena Rodriguez',
        emergencyContactPhone: '+971500000000',
      );

      expect(s.adapter.lastRequest?.method, 'POST');
      expect(s.adapter.lastRequest?.path, '/kids');
      expect(s.adapter.lastRequest?.data, {
        'full_name': 'Test Child',
        'date_of_birth': '2023-05-20',
        'allergies': 'Peanuts',
        'nationality': 'Emirati',
        'religion': null,
        'home_address': '12 Corniche St',
        'emergency_contact_name': 'Elena Rodriguez',
        'emergency_contact_phone': '+971500000000',
      });
      expect(kid.status, KidStatus.pendingApproval);
    });

    test('a rejected creation surfaces its code', () async {
      final s = subject(400, {
        'error': {'code': 'VALIDATION_ERROR', 'message': 'bad payload'},
      });

      await expectLater(
        () => s.repository.createKid(
          fullName: 'Test Child',
          dateOfBirth: DateTime(2023, 5, 20),
          emergencyContactName: 'Elena',
          emergencyContactPhone: '+9715',
        ),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'VALIDATION_ERROR')),
      );
    });
  });
}
