import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/repository/timeline_models.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:lumemor/shell/toggle_switch.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_timeline_repository.dart';
import 'support/harness.dart';

Future<void> _openBackup(WidgetTester tester) async {
  // The timeline's top-bar backup entry is the app's other real door.
  await tester.tap(find.byIcon(Icons.cloud_upload_outlined));
  await tester.pumpAndSettle();
}

TimelineData _snapshot(BackupSnapshot backup) => sampleTimeline(backup: backup);

void main() {
  test('the five states drive one bar, not five pictures', () {
    expect(const BackupSnapshot(phase: BackupPhase.done).progress, 1);
    expect(const BackupSnapshot(phase: BackupPhase.paused).progress, 0);
    expect(
      const BackupSnapshot(
        phase: BackupPhase.waitingWifi,
        backedUpCount: 26,
        totalCount: 34,
      ).progress,
      0,
    );
    expect(const BackupSnapshot(phase: BackupPhase.failed).progress, 1);
    expect(
      const BackupSnapshot(
        phase: BackupPhase.running,
        backedUpCount: 12,
        totalCount: 34,
      ).progress,
      closeTo(12 / 34, 1e-9),
    );
  });

  testWidgets('the backup page renders the state hero and the three rows', (
    tester,
  ) async {
    await pumpLumemor(
      tester,
      data: _snapshot(
        BackupSnapshot(
          phase: BackupPhase.done,
          backedUpCount: 1284,
          totalCount: 1284,
          bytes: 13314398618,
          lastBackupAt: DateTime(2026, 12, 1, 8),
          conflictCount: 2,
          conflictTrashDays: 28,
        ),
      ),
    );
    await _openBackup(tester);

    expect(find.text('Backup'), findsOneWidget);
    expect(find.text('1,284 photos'), findsWidgets);
    expect(find.textContaining('12.4 GB'), findsOneWidget);
    expect(find.text('Which albums to back up'), findsOneWidget);
    expect(find.text('Remove already-backed-up photos'), findsOneWidget);
    expect(find.text('2 are in the trash'), findsOneWidget);
    expect(find.text('28 days left'), findsOneWidget);
  });

  testWidgets('the running state shows the batch fraction', (tester) async {
    await pumpLumemor(
      tester,
      data: _snapshot(
        const BackupSnapshot(
          phase: BackupPhase.running,
          backedUpCount: 12,
          totalCount: 34,
        ),
      ),
    );
    await _openBackup(tester);

    expect(find.text('Backing up'), findsWidgets);
    expect(find.text('12 / 34'), findsOneWidget);
  });

  testWidgets('the waiting state names the remaining photos', (tester) async {
    await pumpLumemor(
      tester,
      data: _snapshot(
        const BackupSnapshot(
          phase: BackupPhase.waitingWifi,
          backedUpCount: 26,
          totalCount: 34,
        ),
      ),
    );
    await _openBackup(tester);

    expect(find.text('Waiting for Wi-Fi'), findsWidgets);
    expect(find.text('8 photos'), findsOneWidget);
  });

  testWidgets('the paused state is the off switch, not an error', (
    tester,
  ) async {
    await pumpLumemor(
      tester,
      data: _snapshot(const BackupSnapshot(phase: BackupPhase.paused)),
    );
    await _openBackup(tester);

    expect(find.text('Backup is off'), findsWidgets);
    expect(find.text('Backup'), findsOneWidget);
  });

  testWidgets('the scope row opens its honest later sheet', (tester) async {
    await pumpLumemor(
      tester,
      data: _snapshot(const BackupSnapshot(phase: BackupPhase.paused)),
    );
    await _openBackup(tester);

    await tester.tap(find.text('Which albums to back up'));
    await tester.pumpAndSettle();
    expect(
      find.text('The remaining sections arrive in a later update.'),
      findsOneWidget,
    );
  });

  testWidgets('the four switches carry their reasons and the design defaults', (
    tester,
  ) async {
    await pumpLumemor(
      tester,
      data: _snapshot(const BackupSnapshot(phase: BackupPhase.paused)),
    );
    await _openBackup(tester);

    final switches = tester
        .widgetList<LumemorToggleSwitch>(find.byType(LumemorToggleSwitch))
        .toList();
    expect(switches.map((row) => row.semanticLabel), [
      'Automatic backup',
      'Wi-Fi only',
      'Only while charging',
      'Delete originals after upload',
    ]);
    // Three on, delete-originals off (§7.8's default).
    expect(switches.map((row) => row.value), [true, true, true, false]);

    // The reason line under each label is part of the row, not decoration.
    expect(find.text('Keeps going with the app closed.'), findsOneWidget);
    expect(find.text('Mobile data is expensive.'), findsOneWidget);
    expect(
      find.text('Saves battery; plug in overnight and it uploads.'),
      findsOneWidget,
    );
    expect(
      find.text('Only deleted once the server verifies the checksum.'),
      findsOneWidget,
    );
  });

  testWidgets('a switch flips in local state -- nothing is persisted', (
    tester,
  ) async {
    await pumpLumemor(
      tester,
      data: _snapshot(const BackupSnapshot(phase: BackupPhase.paused)),
    );
    await _openBackup(tester);

    await tester.tap(find.text('Automatic backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete originals after upload'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widgetList<LumemorToggleSwitch>(find.byType(LumemorToggleSwitch))
          .map((row) => row.value),
      [false, true, true, true],
    );
  });

  testWidgets('the background note is the page footer', (tester) async {
    await pumpLumemor(
      tester,
      data: _snapshot(const BackupSnapshot(phase: BackupPhase.paused)),
    );
    await _openBackup(tester);

    final note = find.textContaining('Backup runs in the background');
    await tester.scrollUntilVisible(
      note,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(note, findsOneWidget);
    // It sits below the range/cleanup rows, not above them.
    expect(
      tester.getTopLeft(note).dy,
      greaterThan(tester.getTopLeft(find.text('Which albums to back up')).dy),
    );
  });

  testWidgets('the pushed backup page says "back", not "close"', (
    tester,
  ) async {
    await pumpLumemor(
      tester,
      data: _snapshot(const BackupSnapshot(phase: BackupPhase.paused)),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(LumemorCapsule),
        matching: find.text('Me'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Backup is off'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    expect(find.bySemanticsLabel('Close'), findsNothing);
  });
}
