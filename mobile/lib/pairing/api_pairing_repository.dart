import 'package:dio/dio.dart';
import 'package:lumemor_api/lumemor_api.dart' as api;

import '../core/session.dart';
import '../core/trust.dart';
import '../repository/transport.dart';
import 'pairing_models.dart';
import 'pairing_repository.dart';

/// The first-run flow over the contract's generated client.
///
/// ## How a password login becomes a mobile session
///
/// The contract has no mobile password login: `POST /auth/login` creates a
/// WEB session whose credential is the `lumemor_session` cookie, and says in
/// as many words that "mobile devices never log in here -- they pair through
/// `POST /auth/pairing/consume` and hold a bearer token instead". The design
/// pin (`mobile-ia §2`) still routes the first run through "账密" (email and
/// password), so the two have to be reconciled on this side of the wire, with
/// the operations the contract does have:
///
/// 1. `POST /auth/login` with the family account (the plan's "login screen"),
///    which hands back the web session's cookie credential;
/// 2. `POST /auth/pairing/token` under that cookie -- the one-time secret;
/// 3. `POST /auth/pairing/consume` with it, which mints the **mobile** bearer
///    session the app actually holds (permanent until revoked, security §1);
/// 4. `DELETE /auth/sessions/{id}` for the bootstrap web session, so the
///    signed-in-devices list shows one phone and not a phone plus a browser.
///
/// The QR path is steps 3 and 4 only. Nothing here is an invented endpoint;
/// the composition is the price of the contract's split. README's "Known
/// limits" carries the cost (three round trips, the exchange counts against
/// the instance's 10-tokens-a-day pairing budget).
class ApiPairingRepository implements PairingRepository {
  ApiPairingRepository({
    required this.deviceId,
    required this.deviceName,
    this.trust,
    this.bearerToken,
    this.dio,
  });

  /// The stable, client-generated id `POST /auth/pairing/consume` asks for.
  final String deviceId;

  /// The label the session list shows for this phone.
  final String deviceName;

  /// The HTTPS pin table, when the app has one (the first contact pins by
  /// itself, so a null table means "no https support configured").
  final CertificateTrust? trust;

  /// The credential the signed-in phone holds. Only [createInvite] uses it:
  /// the first-run calls run before there is one.
  final String? bearerToken;

  /// The transport seam: production leaves it null and each call builds the
  /// one configured Dio; a test injects its own adapter so the status-code
  /// mappings (`createInvite`'s 429 and its transport failure) are exercised
  /// without a socket.
  final Dio? dio;

  @override
  Future<InstanceInfo> probe(InstanceAddress address) async {
    final client = _client(address);
    try {
      final response = await client.getServerApi().getServerInfo();
      final data = response.data;
      if (data == null) throw const UnexpectedFailure();
      return InstanceInfo(
        version: data.version,
        initialized: data.initialized,
        pairingEnabled: data.features['pairing'] ?? true,
      );
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<Session> signIn({
    required InstanceAddress address,
    required String email,
    required String password,
  }) async {
    final client = _client(address);
    final auth = client.getAuthApi();

    final Response<api.SessionInfo> login;
    try {
      login = await auth.login(
        loginRequest: api.LoginRequest(
          (builder) => builder
            ..email = email
            ..password = password,
        ),
      );
    } on DioException catch (error) {
      throw _failure(error);
    }

    final cookie = _sessionCookie(login.headers);
    final bootstrapId = login.data?.id;
    if (cookie == null || bootstrapId == null) throw const UnexpectedFailure();

    try {
      final minted = await auth.createPairingToken(
        headers: {'Cookie': 'lumemor_session=$cookie'},
      );
      final token = minted.data?.token;
      if (token == null || token.isEmpty) throw const UnexpectedFailure();
      return await _consume(
        client: client,
        address: address,
        token: token,
        revokeSessionId: bootstrapId,
      );
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<Session> redeem({
    required InstanceAddress address,
    required PairingCode code,
  }) async {
    final client = _client(address);
    try {
      return await _consume(
        client: client,
        address: address,
        token: code.token,
      );
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<PairingInvite> createInvite({required InstanceAddress address}) async {
    final client = _client(address);
    if (bearerToken case final token?) {
      client.setBearerAuth('bearerAuth', token);
    }
    try {
      final response = await client.getAuthApi().createPairingToken();
      final data = response.data;
      if (data == null || data.token.isEmpty) throw const UnexpectedFailure();
      return PairingInvite(token: data.token, expiresAt: data.expiresAt);
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  /// `POST /auth/pairing/consume`: burn the one-time token, keep the bearer
  /// credential, and (on the login path) drop the bootstrap web session.
  Future<Session> _consume({
    required api.LumemorApi client,
    required InstanceAddress address,
    required String token,
    String? revokeSessionId,
  }) async {
    final response = await client.getAuthApi().consumePairingToken(
      pairingConsumeRequest: api.PairingConsumeRequest(
        (builder) => builder
          ..token = token
          ..deviceName = deviceName
          ..deviceId = deviceId,
      ),
    );
    final bearer = response.data?.token;
    if (bearer == null || bearer.isEmpty) throw const UnexpectedFailure();

    if (revokeSessionId != null) {
      try {
        await client.getAuthApi().revokeSession(
          id: revokeSessionId,
          headers: {'Authorization': 'Bearer $bearer'},
        );
      } on DioException {
        // The bootstrap web session is ours and harmless; a failed cleanup
        // leaves one extra row in the device list, not a broken sign-in.
      }
    }

    final snapshot = await _probeVersion(address);
    return Session(baseUrl: address.origin, token: bearer, version: snapshot);
  }

  /// The instance's build version, read best-effort: a version the card can
  /// drop is not worth failing a completed pairing over.
  Future<String?> _probeVersion(InstanceAddress address) async {
    try {
      final response = await _client(address).getServerApi().getServerInfo();
      return response.data?.version;
    } on DioException {
      return null;
    }
  }

  api.LumemorApi _client(InstanceAddress address) => api.LumemorApi(
    dio:
        dio ??
        buildLumemorDio(baseUrl: '${address.origin}/api/v1', trust: trust),
  );

  /// The raw session token out of the login response's `Set-Cookie` header.
  static String? _sessionCookie(Headers headers) {
    final raw = headers['set-cookie'];
    if (raw == null) return null;
    for (final line in raw) {
      for (final part in line.split(',')) {
        final candidate = part.trim();
        if (!candidate.startsWith('lumemor_session=')) continue;
        final value = candidate.split(';').first.split('=').skip(1).join('=');
        if (value.isNotEmpty) return value;
      }
    }
    return null;
  }

  /// The screen's vocabulary for a failed call. A 401 on consume is the
  /// pairing token's own error code; a 401 on login is the credentials'.
  PairingFailure _failure(DioException error) {
    if (trust?.lastVerdict == TrustVerdict.changed) {
      return const ChangedCertificate();
    }
    final status = error.response?.statusCode;
    switch (status) {
      case 401:
        final code = _errorCode(error.response?.data);
        if (code == 'PAIRING_TOKEN_INVALID') return const PairingCodeRejected();
        return const InvalidCredentials();
      case 429:
        final seconds =
            int.tryParse(error.response?.headers.value('retry-after') ?? '') ??
            0;
        return RateLimited(Duration(seconds: seconds));
      case null:
        return const UnreachableInstance();
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.badCertificate) {
      return const UnreachableInstance();
    }
    return const UnexpectedFailure();
  }

  static String? _errorCode(Object? body) {
    if (body is Map && body['code'] is String) return body['code'] as String;
    return null;
  }
}
