// The album read's status mapping (mobile-ia §7.33): a 404 -- unknown id,
// deleted album, withdrawn share -- becomes AlbumGoneException so the memory
// player can draw its "cannot open" face without naming anything, while every
// other failure stays the generic error. The test drives a real Dio with a
// canned adapter: the mapping lives in the transport boundary, so faking the
// repository above it would prove nothing.
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/core/session.dart';
import 'package:lumemor/repository/api_client.dart';
import 'package:lumemor/repository/albums_models.dart';

/// One canned HTTP answer for every request the client makes.
class _CannedAdapter implements HttpClientAdapter {
  _CannedAdapter(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

LumemorApiClient _client(int statusCode, String body) {
  final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8244/api/v1'))
    ..httpClientAdapter = _CannedAdapter(statusCode, body);
  return LumemorApiClient(
    const Session(baseUrl: 'http://127.0.0.1:8244', token: 'test-token'),
    dio: dio,
  );
}

void main() {
  test(
    'a 404 from the album read is the gone signal, not a generic error',
    () async {
      final client = _client(404, '{"code":"NOT_FOUND","message":"not found"}');

      await expectLater(
        client.fetchAlbum('0192f8c1-0000-7000-8000-000000000001'),
        throwsA(isA<AlbumGoneException>()),
      );
    },
  );

  test('a 500 from the album read stays a transport failure', () async {
    final client = _client(500, '{"code":"INTERNAL","message":"boom"}');

    await expectLater(
      client.fetchAlbum('0192f8c1-0000-7000-8000-000000000001'),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'status',
          500,
        ),
      ),
    );
  });
}
