import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/repository/me_models.dart';
import 'package:lumemor/repository/timeline_models.dart';
import 'package:lumemor/shell/app_shell.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_me_repository.dart';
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
    expect(
      find.text('Server management lives in the web app, not here.'),
      findsOneWidget,
    );
  });

  testWidgets('a session-less device still opens the me page', (tester) async {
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
      ),
    );
    await _openMe(tester);
    expect(find.text('Backup is off'), findsOneWidget);
    expect(find.text('Xiaoyu'), findsNothing);
    expect(find.text('Light'), findsOneWidget);
  });
}
