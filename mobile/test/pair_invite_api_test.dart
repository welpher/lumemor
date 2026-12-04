import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/core/session.dart';
import 'package:lumemor/pairing/api_pairing_repository.dart';
import 'package:lumemor/pairing/pairing_repository.dart';

/// A Dio adapter that answers one status (or one transport failure) with no
/// socket, so the mint's status mapping is exercised directly.
class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter({this.status = 200, this.body, this.failure});

  final int status;
  final String? body;

  /// When set, the request throws this instead of answering: the transport
  /// failures `createInvite` must fold into `UnreachableInstance`.
  final DioExceptionType? failure;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (failure case final failure?) {
      throw DioException(requestOptions: options, type: failure);
    }
    return ResponseBody.fromString(
      body ?? '{}',
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        if (status == 429) 'retry-after': ['21600'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiPairingRepository _repository(_ScriptedAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://192.168.1.8:8244/api/v1'))
    ..httpClientAdapter = adapter;
  return ApiPairingRepository(
    deviceId: 'test-device',
    deviceName: 'test',
    bearerToken: 'the-session',
    dio: dio,
  );
}

final InstanceAddress _address = InstanceAddress.parse(
  'http://192.168.1.8:8244',
)!;

void main() {
  group('createInvite over the contract', () {
    test('a 200 is the token and the server\'s own expiry', () async {
      final repository = _repository(
        _ScriptedAdapter(
          body: '{"token":"minted-secret","expiresAt":"2026-12-04T09:05:00Z"}',
        ),
      );
      final invite = await repository.createInvite(address: _address);
      expect(invite.token, 'minted-secret');
      // `expiresAt` is read, not recomputed: the client must not assume the
      // five-minute window.
      expect(invite.expiresAt, DateTime.utc(2026, 12, 4, 9, 5));
    });

    test('a 429 is the budget failure, carrying Retry-After', () async {
      final repository = _repository(
        _ScriptedAdapter(
          status: 429,
          body: '{"code":"AUTH_RATE_LIMITED","message":"budget"}',
        ),
      );
      await expectLater(
        repository.createInvite(address: _address),
        throwsA(
          isA<RateLimited>().having(
            (failure) => failure.retryAfter,
            'retryAfter',
            const Duration(hours: 6),
          ),
        ),
      );
    });

    test('a transport failure is the unreachable failure', () async {
      final repository = _repository(
        _ScriptedAdapter(failure: DioExceptionType.connectionError),
      );
      await expectLater(
        repository.createInvite(address: _address),
        throwsA(isA<UnreachableInstance>()),
      );
    });

    test('a 5xx is the generic failure', () async {
      final repository = _repository(
        _ScriptedAdapter(status: 500, body: '{"code":"INTERNAL"}'),
      );
      await expectLater(
        repository.createInvite(address: _address),
        throwsA(isA<UnexpectedFailure>()),
      );
    });
  });
}
