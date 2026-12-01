import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/repository/timeline_models.dart';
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
}
