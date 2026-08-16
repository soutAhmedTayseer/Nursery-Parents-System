import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursery_parents_system/features/profile/data/repositories/api_guardian_repository.dart';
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

const _guardianJson = {
  'id': 'gdn_01',
  'full_name': 'Layla Hassan',
  'email': 'layla@example.com',
  'phone': '+971500000001',
  'auth_provider': 'email',
  'created_at': '2026-01-12T08:30:00Z',
};

void main() {
  ({ApiGuardianRepository repository, _StubAdapter adapter}) subject(
    int status,
    Map<String, dynamic> body,
  ) {
    final adapter = _StubAdapter(status, body);
    final client = ApiClient(baseUrl: 'https://api.test', tokenStorage: _NoTokens())
      ..dio.httpClientAdapter = adapter;
    return (repository: ApiGuardianRepository(client), adapter: adapter);
  }

  test('fetchProfile reads GET /guardians/me', () async {
    final s = subject(200, _guardianJson);

    final guardian = await s.repository.fetchProfile();

    expect(s.adapter.lastRequest?.path, '/guardians/me');
    expect(s.adapter.lastRequest?.method, 'GET');
    expect(guardian.fullName, 'Layla Hassan');
    expect(guardian.phone, '+971500000001');
  });

  test('updateProfile PATCHes only the three editable fields', () async {
    final s = subject(200, {..._guardianJson, 'full_name': 'Layla H. Hassan'});

    final guardian = await s.repository.updateProfile(
      fullName: 'Layla H. Hassan',
      email: 'layla@example.com',
      phone: '+971500000009',
    );

    expect(s.adapter.lastRequest?.method, 'PATCH');
    // id, auth_provider and created_at are server-owned and must not be sent.
    expect(
      s.adapter.lastRequest?.data,
      {
        'full_name': 'Layla H. Hassan',
        'email': 'layla@example.com',
        'phone': '+971500000009',
      },
    );
    // The server's copy wins over what was typed.
    expect(guardian.fullName, 'Layla H. Hassan');
  });

  test('surfaces a backend error as an ApiException with its code', () async {
    final s = subject(400, {
      'error': {'code': 'VALIDATION_ERROR', 'message': 'bad email'},
    });

    await expectLater(
      () => s.repository.updateProfile(
        fullName: 'Layla',
        email: 'not-an-email',
        phone: '+971500000009',
      ),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', 'VALIDATION_ERROR')),
    );
  });
}
