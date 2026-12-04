import 'dart:io' show InternetAddress;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/app.dart';
import 'package:lumemor/core/session.dart';
import 'package:lumemor/core/session_controller.dart';
import 'package:lumemor/core/session_store.dart';
import 'package:lumemor/core/trust.dart';
import 'package:lumemor/pairing/discovery.dart';
import 'package:lumemor/pairing/pairing_models.dart';
import 'package:lumemor/pairing/pairing_page.dart';
import 'package:lumemor/pairing/pairing_repository.dart';
import 'package:lumemor/pairing/qr_scanner_view.dart';
import 'package:lumemor/repository/transport.dart';
import 'package:lumemor/shell/app_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nsd/nsd.dart' as nsd;

import 'support/fake_discovery.dart';
import 'support/fake_pairing_repository.dart';
import 'support/harness.dart';

/// A camera that reports [payload] when the fake button is tapped.
QrScannerViewBuilder _scriptedScanner(String payload) =>
    (
      BuildContext context, {
      required QrCodeCallback onCode,
      required Widget unavailable,
    }) => Center(
      child: TextButton(
        key: const ValueKey('fake-scan'),
        onPressed: () => onCode(payload),
        child: const Text('scan'),
      ),
    );

Future<void> _openManualSheet(WidgetTester tester) async {
  await tester.tap(find.text('Enter the address manually'));
  await tester.pumpAndSettle();
}

void main() {
  group('InstanceAddress', () {
    test('a bare host takes http and the default port', () {
      final address = InstanceAddress.parse('192.168.1.8');
      expect(address, isNotNull);
      expect(address!.origin, 'http://192.168.1.8:8244');
      expect(address.isSecure, isFalse);
    });

    test('a typed port wins over the default', () {
      expect(
        InstanceAddress.parse('192.168.1.8:9000')?.origin,
        'http://192.168.1.8:9000',
      );
    });

    test('https keeps the scheme and drops the default port', () {
      final address = InstanceAddress.parse('https://photos.example.com');
      expect(address?.origin, 'https://photos.example.com');
      expect(address?.isSecure, isTrue);
    });

    test('a path is dropped: the REST root is added back by the session', () {
      expect(
        InstanceAddress.parse('http://host:8244/api/v1')?.origin,
        'http://host:8244',
      );
    });

    test('junk is refused rather than guessed', () {
      expect(InstanceAddress.parse(''), isNull);
      expect(InstanceAddress.parse('   '), isNull);
      expect(InstanceAddress.parse('ftp://host'), isNull);
      expect(InstanceAddress.parse('http://'), isNull);
    });

    test('two spellings of one instance compare equal', () {
      expect(
        InstanceAddress.parse('192.168.1.8') ==
            InstanceAddress.parse('http://192.168.1.8:8244/'),
        isTrue,
      );
    });
  });

  group('PairingCode', () {
    test('reads the address and the one-time token', () {
      final code = PairingCode.parse(
        'lumemor://pair?url=http%3A%2F%2F192.168.1.8%3A8244&token=abc',
      );
      expect(code, isNotNull);
      expect(code!.address.origin, 'http://192.168.1.8:8244');
      expect(code.token, 'abc');
    });

    test('accepts `address` as the parameter alias', () {
      final code = PairingCode.parse(
        'lumemor://pair?address=http%3A%2F%2Fh%3A8244&token=t',
      );
      expect(code?.address.origin, 'http://h:8244');
    });

    test('refuses a foreign code and a code without an address', () {
      expect(PairingCode.parse('https://example.com/x'), isNull);
      expect(PairingCode.parse('lumemor://pair?token=abc'), isNull);
      expect(PairingCode.parse('lumemor://pair?url=http%3A%2F%2Fh&'), isNull);
      expect(PairingCode.parse(''), isNull);
    });
  });

  group('CertificateTrust', () {
    test('the first contact pins, the same certificate matches', () {
      final trust = CertificateTrust();
      expect(
        trust.evaluate(authority: 'h:443', fingerprint: 'aa'),
        TrustVerdict.firstContact,
      );
      expect(trust.pins['h:443'], 'aa');
      expect(
        trust.evaluate(authority: 'h:443', fingerprint: 'aa'),
        TrustVerdict.matches,
      );
    });

    test('a different fingerprint for a pinned authority is a change', () {
      final trust = CertificateTrust(pins: {'h:443': 'aa'});
      expect(
        trust.evaluate(authority: 'h:443', fingerprint: 'bb'),
        TrustVerdict.changed,
      );
      // The pin survives a failed attempt: a refusal does not re-pin.
      expect(trust.pins['h:443'], 'aa');
    });

    test('a first pin reaches the store', () {
      var saved = <String, String>{};
      final trust = CertificateTrust(onChanged: (pins) => saved = {...pins});
      trust.evaluate(authority: 'h:443', fingerprint: 'aa');
      expect(saved, {'h:443': 'aa'});
    });
  });

  group('discovery mapping', () {
    nsd.Service service({
      String? host = '192.168.1.8',
      int? port = 8244,
      Map<String, Uint8List?>? txt,
      String? name = 'living room',
    }) => nsd.Service(
      name: name,
      type: lumemorServiceType,
      host: host,
      port: port,
      txt: txt,
    );

    test('the TXT record wins over the service name', () {
      final instance = discoveredInstance(
        service(
          txt: {
            'name': Uint8List.fromList('The Lin family'.codeUnits),
            'version': Uint8List.fromList('0.1.0'.codeUnits),
          },
        ),
      );
      expect(instance?.address.origin, 'http://192.168.1.8:8244');
      expect(instance?.name, 'The Lin family');
      expect(instance?.version, '0.1.0');
    });

    test('without TXT the service name is the friendly name', () {
      expect(discoveredInstance(service())?.name, 'living room');
    });

    test('a service without a host falls back to its address list', () {
      final instance = discoveredInstance(
        nsd.Service(
          name: 'x',
          type: lumemorServiceType,
          host: null,
          port: 8244,
          addresses: [InternetAddress('10.0.0.4')],
        ),
      );
      expect(instance?.address.origin, 'http://10.0.0.4:8244');
    });

    test('a tls instance opts in through the TXT record', () {
      final instance = discoveredInstance(
        service(
          port: 443,
          txt: {'scheme': Uint8List.fromList('https'.codeUnits)},
        ),
      );
      expect(instance?.address.origin, 'https://192.168.1.8');
    });

    test('a service with no host at all is not a card', () {
      expect(discoveredInstance(service(host: '')), isNull);
    });
  });

  group('Session record', () {
    test('round-trips through the stored JSON', () {
      const session = Session(
        baseUrl: 'http://h:8244',
        token: 't',
        instanceName: 'Home',
        version: '0.1.0',
      );
      expect(Session.fromJson(session.toJson()), session);
    });

    test('a tokenless record still remembers the instance', () {
      const session = Session(baseUrl: 'http://h:8244', token: 't');
      final signedOut = session.signedOut();
      expect(signedOut.isConfigured, isFalse);
      expect(signedOut.hasInstance, isTrue);
      expect(signedOut.apiRoot, 'http://h:8244/api/v1');
      expect(Session.fromJson(signedOut.toJson())?.baseUrl, 'http://h:8244');
    });

    test('a record without an address is no record', () {
      expect(Session.fromJson({'token': 't'}), isNull);
      expect(Session.fromJson('nope'), isNull);
    });

    test(
      'a 401 on an authenticated call hands back to the controller',
      () async {
        var handed = 0;
        final dio = buildLumemorDio(
          baseUrl: 'http://h/api/v1',
          onUnauthorized: () => handed++,
        );
        dio.httpClientAdapter = _StatusAdapter(401);
        await expectLater(
          dio.get<void>(
            '/users/me',
            options: Options(headers: {'Authorization': 'Bearer t'}),
          ),
          throwsA(isA<DioException>()),
        );
        expect(handed, 1);
      },
    );

    test('a 401 without a credential is not an expiry', () async {
      var handed = 0;
      final dio = buildLumemorDio(
        baseUrl: 'http://h/api/v1',
        onUnauthorized: () => handed++,
      );
      dio.httpClientAdapter = _StatusAdapter(401);
      await expectLater(
        dio.post<void>('/auth/login'),
        throwsA(isA<DioException>()),
      );
      expect(handed, 0);
    });
  });

  group('the first-run flow', () {
    testWidgets('starts scanning and says nothing was found after the window', (
      tester,
    ) async {
      await pumpLumemor(tester, session: const Session.none());
      expect(find.text('Looking for your lumemor…'), findsOneWidget);
      expect(
        find.text('Instances on the same Wi-Fi appear within two seconds'),
        findsOneWidget,
      );
      expect(find.text('Scan again'), findsNothing);

      await tester.pump(discoveryWindow);
      await tester.pumpAndSettle();
      expect(find.text('Looking for your lumemor…'), findsNothing);
      expect(
        find.text(
          'No instance found — check that the phone and it are on the same Wi-Fi.',
        ),
        findsOneWidget,
      );
      expect(find.text('Scan again'), findsOneWidget);
      // The two slower paths are always on screen (§7.12).
      expect(find.text('Scan a code from your other device'), findsOneWidget);
      expect(find.text('Enter the address manually'), findsOneWidget);
    });

    testWidgets('a discovered instance cards up, connects and lands on login', (
      tester,
    ) async {
      await pumpLumemor(
        tester,
        session: const Session.none(),
        discovery: FakeDiscovery(found: [sampleInstance()]),
      );
      expect(find.text('Found it'), findsOneWidget);
      expect(find.text('One home, one photo library.'), findsOneWidget);
      expect(find.text('The Lin family'), findsOneWidget);
      expect(find.text('v0.1.0 · http://192.168.1.8:8244'), findsOneWidget);
      // The selected card carries the pin's "found" badge.
      expect(find.text('Found'), findsOneWidget);

      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in'), findsWidgets);
      expect(find.text('http://192.168.1.8:8244'), findsOneWidget);
    });

    testWidgets('rescan starts a second pass', (tester) async {
      final discovery = FakeDiscovery(found: [sampleInstance()]);
      await pumpLumemor(
        tester,
        session: const Session.none(),
        discovery: discovery,
      );
      await tester.tap(find.text('Scan again'));
      await tester.pumpAndSettle();
      expect(discovery.passes, 2);
    });

    testWidgets('the manual sheet probes before it closes', (tester) async {
      final pairing = FakePairingRepository();
      await pumpLumemor(
        tester,
        session: const Session.none(),
        pairing: pairing,
      );
      await _openManualSheet(tester);
      expect(find.text('Enter the address manually'), findsWidgets);

      await tester.enterText(find.byType(TextField), '192.168.1.8');
      await tester.pump();
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();

      expect(pairing.calls, ['probe:http://192.168.1.8:8244']);
      expect(find.text('Sign in'), findsWidgets);
    });

    testWidgets('the manual sheet keeps a refused address open', (
      tester,
    ) async {
      await pumpLumemor(
        tester,
        session: const Session.none(),
        pairing: FakePairingRepository(failure: const UnreachableInstance()),
      );
      await _openManualSheet(tester);
      await tester.enterText(find.byType(TextField), '10.0.0.9');
      await tester.pump();
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      expect(find.byType(LumemorPairingFlow), findsOneWidget);
      expect(find.text('Sign in'), findsNothing);
    });

    testWidgets('the manual sheet carries the one-field hint', (tester) async {
      await pumpLumemor(tester, session: const Session.none());
      await _openManualSheet(tester);
      expect(
        find.text(
          'The address looks like 192.168.1.10:8244 — just the address and port.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a changed certificate lands on the red alert', (tester) async {
      await pumpLumemor(
        tester,
        session: const Session.none(),
        pairing: FakePairingRepository(failure: const ChangedCertificate()),
      );
      await _openManualSheet(tester);
      await tester.enterText(
        find.byType(TextField),
        'https://photos.example.com',
      );
      await tester.pump();
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          "This instance's certificate changed. That is not normal — stop for now.",
        ),
        findsOneWidget,
      );
      // The alert offers only the way back: no override.
      expect(find.text('Back'), findsOneWidget);
      expect(find.text('Connect'), findsNothing);
    });

    testWidgets('the connect button says it is connecting', (tester) async {
      final pairing = FakePairingRepository(
        delay: const Duration(milliseconds: 200),
      );
      await pumpLumemor(
        tester,
        session: const Session.none(),
        pairing: pairing,
      );
      await _openManualSheet(tester);
      await tester.enterText(find.byType(TextField), '192.168.1.8');
      await tester.pump();
      await tester.tap(find.text('Connect'));
      await tester.pump();

      expect(find.text('Connecting…'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(find.text('Sign in'), findsWidgets);
    });

    testWidgets('a camera that cannot start says so', (tester) async {
      await pumpLumemor(
        tester,
        session: const Session.none(),
        qrScanner: (
          BuildContext context, {
          required QrCodeCallback onCode,
          required Widget unavailable,
        }) => unavailable,
      );
      await tester.tap(find.text('Scan a code from your other device'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          "The camera isn't available — use the manual address or a code below.",
        ),
        findsOneWidget,
      );
    });

    testWidgets('a scanned code pairs without a password', (tester) async {
      final pairing = FakePairingRepository();
      await pumpLumemor(
        tester,
        session: const Session.none(),
        pairing: pairing,
      );
      await tester.tap(find.text('Scan a code from your other device'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('fake-scan')));
      await tester.pumpAndSettle();

      expect(pairing.calls, ['redeem:http://192.168.1.8:8244:one-time']);
      expect(find.byType(LumemorShell), findsOneWidget);
    });

    testWidgets('a refused code fails on the pairing screen', (tester) async {
      await pumpLumemor(
        tester,
        session: const Session.none(),
        pairing: FakePairingRepository(failure: const PairingCodeRejected()),
      );
      await tester.tap(find.text('Scan a code from your other device'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('fake-scan')));
      await tester.pumpAndSettle();

      expect(
        find.text('This pairing code is invalid or has expired.'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('a code that is not ours keeps the camera up', (tester) async {
      await pumpLumemor(
        tester,
        session: const Session.none(),
        qrScanner: _scriptedScanner('https://example.com/not-a-code'),
      );
      await tester.tap(find.text('Scan a code from your other device'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('fake-scan')));
      await tester.pumpAndSettle();
      expect(
        find.text('This pairing code is invalid or has expired.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('fake-scan')), findsOneWidget);
    });
  });

  group('the login face', () {
    testWidgets('a remembered instance opens the login directly', (
      tester,
    ) async {
      await pumpLumemor(
        tester,
        session: const Session(baseUrl: 'http://192.168.1.8:8244', token: ''),
      );
      expect(find.text('Sign in'), findsWidgets);
      expect(find.text('http://192.168.1.8:8244'), findsOneWidget);
      // No scanning behind it: the address is already known.
      expect(find.text('Looking for your lumemor…'), findsNothing);
    });

    testWidgets('the HTTP notice is shown once per instance', (tester) async {
      final store = MemorySessionStore();
      const session = Session(baseUrl: 'http://192.168.1.8:8244', token: '');
      const notice =
          'The first connection uses HTTP, visible on the same network; '
          'switching to HTTPS afterwards is recommended.';

      await pumpLumemor(tester, session: session, sessionStore: store);
      expect(find.text(notice), findsOneWidget);
      expect(await store.hasSeenHttpNotice(session.baseUrl), isTrue);

      // A second launch on the same instance remembers the warning. Unmount
      // first so the new pump really builds a fresh login face.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await pumpLumemor(tester, session: session, sessionStore: store);
      expect(find.text(notice), findsNothing);
    });

    testWidgets('an HTTPS instance gets no HTTP notice', (tester) async {
      await pumpLumemor(
        tester,
        session: const Session(
          baseUrl: 'https://photos.example.com',
          token: '',
        ),
      );
      expect(find.textContaining('first connection uses HTTP'), findsNothing);
    });

    testWidgets('a newer instance asks for an app update, never refuses', (
      tester,
    ) async {
      await pumpLumemor(
        tester,
        session: const Session(
          baseUrl: 'http://192.168.1.8:8244',
          token: '',
          version: '1.0.0',
        ),
      );
      expect(
        find.text('The instance is newer than this app. Update the app.'),
        findsOneWidget,
      );
      // The hint does not block the sign-in form.
      expect(find.text('Sign in'), findsWidgets);
    });

    testWidgets('credential failure is the catalog sentence, inline', (
      tester,
    ) async {
      await pumpLumemor(
        tester,
        session: const Session(baseUrl: 'http://192.168.1.8:8244', token: ''),
        pairing: FakePairingRepository(failure: const InvalidCredentials()),
      );
      await tester.enterText(
        find.byType(TextField).first,
        'xiaoyu@example.com',
      );
      await tester.enterText(find.byType(TextField).last, 'hunter22');
      await tester.pump();
      await tester.tap(find.text('Sign in').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Incorrect email or password. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('a lockout says how long', (tester) async {
      await pumpLumemor(
        tester,
        session: const Session(baseUrl: 'http://192.168.1.8:8244', token: ''),
        pairing: FakePairingRepository(
          failure: const RateLimited(Duration(seconds: 900)),
        ),
      );
      await tester.enterText(
        find.byType(TextField).first,
        'xiaoyu@example.com',
      );
      await tester.enterText(find.byType(TextField).last, 'hunter22');
      await tester.pump();
      await tester.tap(find.text('Sign in').last);
      await tester.pumpAndSettle();
      expect(find.text('You can try again in 900 seconds.'), findsOneWidget);
    });

    testWidgets('a successful sign-in lands on the shell and pins the token', (
      tester,
    ) async {
      final store = MemorySessionStore();
      final pairing = FakePairingRepository(
        session: const Session(
          baseUrl: 'http://192.168.1.8:8244',
          token: 'fresh-token',
        ),
      );
      await pumpLumemor(
        tester,
        session: const Session(baseUrl: 'http://192.168.1.8:8244', token: ''),
        pairing: pairing,
        sessionStore: store,
      );
      await tester.enterText(
        find.byType(TextField).first,
        'xiaoyu@example.com',
      );
      await tester.enterText(find.byType(TextField).last, 'hunter22');
      await tester.pump();
      await tester.tap(find.text('Sign in').last);
      await tester.pumpAndSettle();

      expect(pairing.calls, [
        'signIn:http://192.168.1.8:8244:xiaoyu@example.com',
      ]);
      expect(find.byType(LumemorShell), findsOneWidget);
      expect(store.session?.token, 'fresh-token');
    });

    testWidgets('an expired credential lands here with the notice', (
      tester,
    ) async {
      await pumpLumemor(tester);
      expect(find.byType(LumemorShell), findsOneWidget);

      final context = tester.element(find.byType(LumemorApp));
      final container = ProviderScope.containerOf(context);
      await container.read(sessionControllerProvider.notifier).expire();
      await tester.pumpAndSettle();

      expect(find.byType(LumemorShell), findsNothing);
      expect(
        find.text('Your session has expired. Please sign in again.'),
        findsOneWidget,
      );
      expect(find.text('Sign in'), findsWidgets);
    });

    testWidgets('backing out of a remembered login forgets the address', (
      tester,
    ) async {
      final store = MemorySessionStore(
        const Session(baseUrl: 'http://192.168.1.8:8244', token: ''),
      );
      await pumpLumemor(
        tester,
        session: const Session(baseUrl: 'http://192.168.1.8:8244', token: ''),
        sessionStore: store,
      );
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Looking for your lumemor…'), findsOneWidget);
      expect(store.session, isNull);
    });
  });
}

/// A Dio adapter that answers one status without a socket.
class _StatusAdapter implements HttpClientAdapter {
  _StatusAdapter(this.status);

  final int status;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      '{"code":"AUTH_INVALID_CREDENTIALS","message":"x"}',
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
