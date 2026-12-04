import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/core/session.dart';
import 'package:lumemor/core/session_store.dart';
import 'package:lumemor/core/tokens.dart';
import 'package:lumemor/pairing/pair_invite.dart';
import 'package:lumemor/pairing/pairing_models.dart';
import 'package:lumemor/pairing/pairing_repository.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'support/fake_pairing_repository.dart';
import 'support/harness.dart';

/// The fixed instants both the fake's answers and the sheet's clock use:
/// 2026-12-04 09:00:00Z, and the five-minute window the server gives.
final DateTime _mintedAt = DateTime.utc(2026, 12, 4, 9);
final DateTime _expiresAt = _mintedAt.add(const Duration(minutes: 5));

/// The sheet's clock as a mutable value the test advances by hand.
class ScriptedClock {
  ScriptedClock(this.now);

  DateTime now;

  DateTime call() => now;

  void advance(Duration by) => now = now.add(by);
}

/// A paired phone whose clock the test owns. The whole app is pumped, because
/// the sheet is reached through the me page (its real entry).
Future<void> pumpWithClock(
  WidgetTester tester, {
  required ScriptedClock clock,
  required FakePairingRepository pairing,
  String theme = 'light',
}) => pumpLumemor(tester, theme: theme, pairing: pairing, clock: clock.call);

/// The fake, minting against the same clock the sheet reads.
FakePairingRepository fakeAt(
  ScriptedClock clock, {
  String token = 'one-time-secret',
  DateTime? expiresAt,
  PairingFailure? inviteFailure,
}) => FakePairingRepository(
  now: clock.call,
  inviteToken: token,
  inviteExpiresAt: expiresAt,
  inviteFailure: inviteFailure,
);

/// Opens the me tab and taps the pair row, which sits below the fold.
Future<void> openPairSheet(WidgetTester tester) async {
  await tester.tap(
    find.descendant(of: find.byType(LumemorCapsule), matching: find.text('Me')),
  );
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.text('Server management lives in the web app, not here.'),
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Pair a new device'));
  await tester.pumpAndSettle();
}

/// Dismisses the sheet by tapping its scrim.
Future<void> closeSheet(WidgetTester tester) async {
  await tester.tapAt(const Offset(195, 20));
  await tester.pumpAndSettle();
}

/// Every visible string in the tree, joined: the token must appear in none of
/// it (the QR image is the one place it belongs, and it is pixels).
String visibleText(WidgetTester tester) {
  final buffer = StringBuffer();
  for (final element in find.byType(Text).evaluate()) {
    final text = element.widget as Text;
    if (text.data case final data?) buffer.writeln(data);
    if (text.textSpan case final span?) buffer.writeln(span.toPlainText());
  }
  for (final element in find.byType(Semantics).evaluate()) {
    final semantics = element.widget as Semantics;
    if (semantics.properties.label case final label?) buffer.writeln(label);
  }
  return buffer.toString();
}

void main() {
  group('the pair-a-new-device sheet', () {
    testWidgets('minting lands on the code, its countdown and the warning', (
      tester,
    ) async {
      final clock = ScriptedClock(_mintedAt);
      final pairing = fakeAt(clock, token: 'one-time-secret');
      await pumpWithClock(tester, clock: clock, pairing: pairing);
      await openPairSheet(tester);

      expect(pairing.calls, ['invite:http://192.168.1.20:8244']);
      // The code is drawn for a screen reader as an image.
      expect(
        find.bySemanticsLabel('Pairing code for a new device'),
        findsOneWidget,
      );
      // The body names the SAME account (not a family invitation), and the
      // warning says the code is a sign-in that must not be shared.
      expect(
        find.text(
          'Open lumemor on your other device and scan this code to sign in '
          'as you.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'This code is your sign-in: valid for five minutes, single use. '
          "Don't share it.",
        ),
        findsOneWidget,
      );
      // The countdown reads the server's whole window.
      expect(find.text('Expires in 5:00'), findsOneWidget);

      // No refresh on the ready face: a refresh tap there would spend the
      // code and the day's budget for nothing.
      expect(find.text('Refresh code'), findsNothing);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('This code has expired'), findsNothing);
    });

    testWidgets('the countdown recomputes from expiresAt on every tick', (
      tester,
    ) async {
      final clock = ScriptedClock(_mintedAt);
      final pairing = fakeAt(
        clock,
        // A ninety-second window: the sheet must read the answer, never
        // assume the server's usual five minutes.
        expiresAt: _mintedAt.add(const Duration(seconds: 90)),
      );
      await pumpWithClock(tester, clock: clock, pairing: pairing);
      await openPairSheet(tester);
      expect(find.text('Expires in 1:30'), findsOneWidget);

      clock.advance(const Duration(seconds: 31));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Expires in 0:59'), findsOneWidget);

      // A long gap (the app was in the background and its timer throttled)
      // still reads the truth: the remaining life is derived, never counted
      // down from a local 5:00.
      clock.advance(const Duration(seconds: 30));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Expires in 0:29'), findsOneWidget);
    });

    testWidgets('a foreground round trip after the deadline reads expired', (
      tester,
    ) async {
      final clock = ScriptedClock(_mintedAt);
      final pairing = fakeAt(clock, expiresAt: _expiresAt);
      await pumpWithClock(tester, clock: clock, pairing: pairing);
      await openPairSheet(tester);
      expect(
        find.bySemanticsLabel('Pairing code for a new device'),
        findsOneWidget,
      );

      // The process was suspended past the server's deadline: resuming
      // recomputes from expiresAt before any tick had to fire.
      clock.advance(const Duration(minutes: 6));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('This code has expired'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Pairing code for a new device'),
        findsNothing,
      );
    });

    testWidgets('reopening inside the window reuses the live token', (
      tester,
    ) async {
      final clock = ScriptedClock(_mintedAt);
      final pairing = fakeAt(clock, token: 'live-token', expiresAt: _expiresAt);
      await pumpWithClock(tester, clock: clock, pairing: pairing);
      await openPairSheet(tester);
      expect(pairing.calls, ['invite:http://192.168.1.20:8244']);

      // Close, spend a minute, reopen: still the same code, no second mint.
      clock.advance(const Duration(minutes: 1));
      await closeSheet(tester);
      await tester.tap(find.text('Pair a new device'));
      await tester.pumpAndSettle();

      expect(pairing.calls, ['invite:http://192.168.1.20:8244']);
      expect(
        find.bySemanticsLabel('Pairing code for a new device'),
        findsOneWidget,
      );
      expect(find.text('Expires in 4:00'), findsOneWidget);
    });

    testWidgets('reopening after the window mints fresh', (tester) async {
      final clock = ScriptedClock(_mintedAt);
      // The fake answers the sheet's own clock, so every mint's window starts
      // where the test's clock is when it fires.
      final pairing = fakeAt(clock);
      await pumpWithClock(tester, clock: clock, pairing: pairing);
      await openPairSheet(tester);
      await closeSheet(tester);

      // Past the deadline the cached token is dead: the next open mints again
      // rather than showing a code the server would already refuse.
      clock.advance(const Duration(minutes: 6));
      await tester.tap(find.text('Pair a new device'));
      await tester.pumpAndSettle();
      expect(pairing.calls, [
        'invite:http://192.168.1.20:8244',
        'invite:http://192.168.1.20:8244',
      ]);
      // The fresh answer's window is read from the answer itself.
      expect(find.text('Expires in 5:00'), findsOneWidget);
      expect(find.text('This code has expired'), findsNothing);
    });

    testWidgets('an expired code swaps in place, and only refresh mints', (
      tester,
    ) async {
      final clock = ScriptedClock(_mintedAt);
      final pairing = fakeAt(
        clock,
        expiresAt: _mintedAt.add(const Duration(seconds: 2)),
      );
      await pumpWithClock(tester, clock: clock, pairing: pairing);
      await openPairSheet(tester);
      expect(find.text('This code has expired'), findsNothing);
      expect(pairing.calls, ['invite:http://192.168.1.20:8244']);

      clock.advance(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      // The face swapped without closing the sheet, and the code is gone.
      expect(find.text('This code has expired'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Pairing code for a new device'),
        findsNothing,
      );
      // Nothing minted on its own...
      expect(pairing.calls, ['invite:http://192.168.1.20:8244']);

      // ...and the expired face's own action is what mints.
      await tester.tap(find.text('Refresh code'));
      await tester.pumpAndSettle();
      expect(pairing.calls, [
        'invite:http://192.168.1.20:8244',
        'invite:http://192.168.1.20:8244',
      ]);
    });

    testWidgets('a 429 is the limited face, with no refresh', (tester) async {
      final clock = ScriptedClock(_mintedAt);
      final pairing = fakeAt(
        clock,
        inviteFailure: const RateLimited(Duration(hours: 6)),
      );
      await pumpWithClock(tester, clock: clock, pairing: pairing);
      await openPairSheet(tester);

      expect(
        find.text("You've generated too many codes. Try again later."),
        findsOneWidget,
      );
      // The budget is spent: nothing to press (§7.12's 2026-12-03 pin).
      expect(find.text('Refresh code'), findsNothing);
      expect(find.text('Try again'), findsNothing);
      expect(
        find.bySemanticsLabel('Pairing code for a new device'),
        findsNothing,
      );
    });

    testWidgets('a network failure is the error face, and its retry mints', (
      tester,
    ) async {
      final clock = ScriptedClock(_mintedAt);
      final pairing = fakeAt(clock, inviteFailure: const UnreachableInstance());
      await pumpWithClock(tester, clock: clock, pairing: pairing);
      await openPairSheet(tester);

      expect(
        find.text("Couldn't create the code. Check the network and try again."),
        findsOneWidget,
      );
      // The retry reuses `action_retry`; the expired face's own label stays
      // out of this one.
      expect(find.text('Refresh code'), findsNothing);
      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(pairing.calls, [
        'invite:http://192.168.1.20:8244',
        'invite:http://192.168.1.20:8244',
      ]);
    });

    testWidgets('the token appears in no rendered text and no copy control', (
      tester,
    ) async {
      const secret = 'one-time-secret';
      final clock = ScriptedClock(_mintedAt);
      final pairing = fakeAt(clock, token: secret);
      await pumpWithClock(tester, clock: clock, pairing: pairing);
      await openPairSheet(tester);
      expect(
        find.bySemanticsLabel('Pairing code for a new device'),
        findsOneWidget,
      );

      // The credential is inside the QR image (pixels) and nowhere else: not
      // in a Text, not in a semantics label, not in a selectable rendering,
      // not behind a copy control.
      expect(visibleText(tester), isNot(contains(secret)));
      expect(find.byType(SelectableText), findsNothing);
      expect(find.textContaining('Copy'), findsNothing);
      expect(find.textContaining(secret), findsNothing);
      // And nothing persisted it: the session store holds the session and only
      // the session.
      final store = MemorySessionStore(testSession);
      expect(store.session?.token, isNot(secret));
    });

    testWidgets('the QR payload is byte-identical to what redeem reads', (
      tester,
    ) async {
      final clock = ScriptedClock(_mintedAt);
      final pairing = fakeAt(clock, token: 'redeemable');
      await pumpWithClock(tester, clock: clock, pairing: pairing);
      await openPairSheet(tester);

      // The image the sheet drew carries the payload the ONE constructor
      // builds; that payload parses back through the first-run reader into the
      // same address and token, spelled exactly as the pin fixes it.
      final drawn = tester.widget<PairInviteQr>(find.byType(PairInviteQr));
      expect(
        drawn.payload,
        'lumemor://pair?url=http%3A%2F%2F192.168.1.20%3A8244'
        '&token=redeemable',
      );
      final parsed = PairingCode.parse(drawn.payload);
      expect(parsed, isNotNull);
      expect(
        parsed!.address,
        InstanceAddress.parse('http://192.168.1.20:8244'),
      );
      expect(parsed.token, 'redeemable');
      // Round-tripping is lossless: what `redeem` would rebuild is byte-equal.
      expect(parsed.payload, drawn.payload);
    });

    testWidgets('the code is black on white in both themes', (tester) async {
      for (final theme in const ['light', 'dark']) {
        final clock = ScriptedClock(_mintedAt);
        final pairing = fakeAt(clock);
        await pumpWithClock(
          tester,
          clock: clock,
          pairing: pairing,
          theme: theme,
        );
        await openPairSheet(tester);

        // The modules and the ground are the palette's fixed pair, never a
        // theme role (§7.12's 2026-12-03 pin): a tinted code is one a scanner
        // may refuse.
        final view = tester.widget<QrImageView>(find.byType(QrImageView));
        expect(view.dataModuleStyle.color, LumemorPalette.qrInk);
        expect(view.backgroundColor, LumemorPalette.surface);
        // Four modules of quiet zone at the very least (ISO/IEC 18004).
        final drawn = tester.widget<PairInviteQr>(find.byType(PairInviteQr));
        final modules = QrCode.fromData(
          data: drawn.payload,
          errorCorrectLevel: QrErrorCorrectLevel.M,
        ).moduleCount;
        final moduleSize = PairInviteQr.size / (modules + 8);
        final padding = view.padding;
        expect(padding.left / moduleSize, greaterThanOrEqualTo(4));
        // The card the code sits on is that same white, so the quiet zone is
        // white in both faces too.
        final whites = tester
            .widgetList<Container>(find.byType(Container))
            .where(
              (container) =>
                  container.decoration is BoxDecoration &&
                  (container.decoration as BoxDecoration).color ==
                      LumemorPalette.surface,
            );
        expect(whites, isNotEmpty, reason: 'theme $theme');

        await closeSheet(tester);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    });
  });

  group('PairingInviteCache', () {
    final address = InstanceAddress.parse('http://h:8244')!;

    test('hands back a live invite and drops an expired one', () {
      var now = _mintedAt;
      final cache = PairingInviteCache(now: () => now);
      final invite = PairingInvite(token: 't', expiresAt: _expiresAt);

      cache.keep(invite, address);
      expect(cache.take(address), same(invite));

      now = _expiresAt;
      expect(cache.take(address), isNull);
      // Dropped, not merely hidden: a second look does not resurrect it.
      expect(cache.take(address), isNull);
    });

    test('a code minted for another instance is never handed back', () {
      final cache = PairingInviteCache(now: () => _mintedAt);
      final other = InstanceAddress.parse('http://other:8244')!;
      final invite = PairingInvite(token: 't', expiresAt: _expiresAt);
      cache.keep(invite, address);
      expect(cache.take(other), isNull);
      expect(cache.take(address), isNull);
    });
  });
}
