import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/core/session_store.dart';
import 'package:lumemor/core/tokens.dart';
import 'package:lumemor/repository/me_models.dart';
import 'package:lumemor/repository/timeline_models.dart';
import 'package:lumemor/shell/app_shell.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_me_repository.dart';
import 'support/fake_pairing_repository.dart';
import 'support/fake_timeline_repository.dart';
import 'support/harness.dart';

Future<void> _openMe(WidgetTester tester) async {
  await tester.tap(
    find.descendant(of: find.byType(LumemorCapsule), matching: find.text('Me')),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the backup card is first and every state names itself', (
    tester,
  ) async {
    const states = {
      BackupPhase.done: 'Backup complete',
      BackupPhase.running: 'Backing up',
      BackupPhase.waitingWifi: 'Waiting for Wi-Fi',
      BackupPhase.paused: 'Backup is off',
    };
    for (final entry in states.entries) {
      await pumpLumemor(
        tester,
        data: sampleTimeline(
          backup: BackupSnapshot(
            phase: entry.key,
            backedUpCount: 12,
            totalCount: 34,
          ),
        ),
      );
      await _openMe(tester);
      expect(find.text(entry.value), findsOneWidget);

      // The backup card is the first card, above the account row.
      expect(
        tester.getTopLeft(find.text(entry.value)).dy,
        lessThan(tester.getTopLeft(find.text('Xiaoyu')).dy),
      );
    }

    await pumpLumemor(
      tester,
      data: sampleTimeline(
        backup: const BackupSnapshot(phase: BackupPhase.failed, failedCount: 3),
      ),
    );
    await _openMe(tester);
    expect(find.text('3 photos didn\'t upload'), findsOneWidget);
  });

  testWidgets('the account sheet shows name and email, never a password', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openMe(tester);
    await tester.tap(find.text('Xiaoyu'));
    await tester.pumpAndSettle();

    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('xiaoyu@example.com'), findsWidgets);
    expect(find.text('Change password'), findsNothing);
    expect(find.text('Password'), findsNothing);
  });

  testWidgets('appearance is the three-way switch on the shared key', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openMe(tester);
    expect(find.text('Light'), findsOneWidget);

    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    expect(find.text('Light'), findsWidgets);
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(LumemorShell));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(find.text('Dark'), findsOneWidget);
  });

  testWidgets('the language row reports the resolved catalog', (tester) async {
    await pumpLumemor(tester);
    await _openMe(tester);
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsWidgets);
  });

  testWidgets('the devices sheet lists sessions and revokes the other one', (
    tester,
  ) async {
    final me = FakeMeRepository();
    await pumpLumemor(tester, me: me);
    await _openMe(tester);
    await tester.tap(find.text('Signed-in devices'));
    await tester.pumpAndSettle();

    expect(find.text('This phone'), findsOneWidget);
    expect(find.text("Dad's phone"), findsOneWidget);
    expect(find.text('Current'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(me.calls, contains('revoke:device-dad'));
    expect(find.text("Dad's phone"), findsNothing);
    expect(find.text('This phone'), findsOneWidget);
  });

  testWidgets('the footer says server management is not in the app', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openMe(tester);
    // The footer sits under the browse, settings and about groups now.
    await tester.scrollUntilVisible(
      find.text('Server management lives in the web app, not here.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Server management lives in the web app, not here.'),
      findsOneWidget,
    );
  });

  testWidgets('an account that answers nothing still renders the page', (
    tester,
  ) async {
    await pumpLumemor(
      tester,
      data: sampleTimeline(
        backup: const BackupSnapshot(phase: BackupPhase.paused),
      ),
      me: FakeMeRepository(
        profileData: const MeProfile(
          id: '',
          name: '',
          email: '',
          isAdmin: false,
        ),
        deviceRows: const [],
        instanceData: const MeInstance(address: ''),
      ),
    );
    await _openMe(tester);
    expect(find.text('Backup is off'), findsOneWidget);
    expect(find.text('Xiaoyu'), findsNothing);
    expect(find.text('Light'), findsOneWidget);
  });

  testWidgets('the three groups are Browse, Settings and About', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openMe(tester);

    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // The browse rows reuse the desktop navigation keys (§7.13), and carry no
    // count: the contract's list responses have no total, so the row exposes
    // the label alone (a counted row would expose "label · count").
    for (final label in ['Places', 'Favorites', 'Archive', 'Trash']) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^$label · ')), findsNothing);
    }

    await _scrollMeToBottom(tester);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Instance'), findsOneWidget);
    expect(find.text('Version'), findsOneWidget);
    expect(find.text('http://192.168.1.20:8244'), findsOneWidget);
    expect(find.text('0.1.0'), findsOneWidget);
  });

  testWidgets('a browse row opens its real wall', (tester) async {
    await pumpLumemor(tester);
    await _openMe(tester);
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(
      find.text('6 photos · the ones you starred, newest first'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('fav-01')), findsOneWidget);
  });

  testWidgets('the pair row opens the code sheet', (tester) async {
    final pairing = FakePairingRepository(inviteToken: 'me-page-token');
    await pumpLumemor(tester, pairing: pairing);
    await _openMe(tester);
    await _scrollMeToBottom(tester);
    await tester.tap(find.text('Pair a new device'));
    await tester.pumpAndSettle();

    // The row no longer says "later": it mints and shows the code (§7.12's
    // 2026-12-03 pin). The sheet's own faces are pinned in pair_invite_test.
    expect(pairing.calls, ['invite:http://192.168.1.20:8244']);
    expect(
      find.bySemanticsLabel('Pairing code for a new device'),
      findsOneWidget,
    );
    expect(
      find.text('The remaining sections arrive in a later update.'),
      findsNothing,
    );
  });

  testWidgets('sign-out asks first, then lands on the login face', (
    tester,
  ) async {
    final store = MemorySessionStore(testSession);
    await pumpLumemor(tester, sessionStore: store);
    await _openMe(tester);
    await _scrollMeToBottom(tester);

    final label = tester.widget<Text>(find.text('Sign out'));
    expect(label.style?.color, LumemorColors.light.dangerText);

    // The sheet asks before anything ends. Cancel keeps the credential.
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(
      find.text('After signing out, you\'ll need to pair this instance again.'),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.session?.token, 'test-token');

    // Confirming drops the token and leaves the shell for the login face,
    // with the remembered instance still filled in.
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();
    expect(store.session?.token, '');
    expect(store.session?.baseUrl, testSession.baseUrl);
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('http://192.168.1.20:8244'), findsOneWidget);
  });
}

/// Scrolls the me list to its end (the admin footer), so the groups below the
/// fold are above the capsule bar and can be tapped.
Future<void> _scrollMeToBottom(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Server management lives in the web app, not here.'),
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}
