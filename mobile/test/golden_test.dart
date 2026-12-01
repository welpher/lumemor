@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/app.dart';
import 'package:lumemor/repository/timeline_models.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_timeline_repository.dart';
import 'support/harness.dart';

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(LumemorCapsule),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openPeopleTab(WidgetTester tester) => _openTab(tester, 'People');

Future<void> _openNamingDialog(WidgetTester tester) async {
  await _openPeopleTab(tester);
  await tester.tap(find.text('4 more people to name'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('6 photos'));
  await tester.pumpAndSettle();
}

/// The me/backup goldens' snapshot: a finished backup with the numbers the
/// sample cards show, plus the duplicate-in-trash row.
TimelineData _finishedBackup() => sampleTimeline(
  backup: BackupSnapshot(
    phase: BackupPhase.done,
    backedUpCount: 1284,
    totalCount: 1284,
    bytes: 13314398618,
    lastBackupAt: DateTime(2026, 12, 1, 8),
    conflictCount: 2,
    conflictTrashDays: 28,
  ),
);

void main() {
  testWidgets('timeline, light', (tester) async {
    await pumpLumemor(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/timeline_light.png'),
    );
  });

  testWidgets('timeline, dark', (tester) async {
    await pumpLumemor(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/timeline_dark.png'),
    );
  });

  testWidgets('shell, light', (tester) async {
    await pumpLumemor(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(LumemorCapsule),
        matching: find.text('Albums'),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/shell_light.png'),
    );
  });

  testWidgets('shell, dark', (tester) async {
    await pumpLumemor(tester, theme: 'dark');
    await tester.tap(
      find.descendant(
        of: find.byType(LumemorCapsule),
        matching: find.text('Albums'),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/shell_dark.png'),
    );
  });

  testWidgets('selection, light', (tester) async {
    await pumpLumemor(tester);
    final tile = find.byKey(const ValueKey('nov-02-b'));
    final gesture = await tester.startGesture(tester.getCenter(tile));
    await tester.pump(const Duration(milliseconds: 430));
    await gesture.up();
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/timeline_selection_light.png'),
    );
  });

  testWidgets('people, light', (tester) async {
    await pumpLumemor(tester);
    await _openPeopleTab(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/people_light.png'),
    );
  });

  testWidgets('naming dialog, light', (tester) async {
    await pumpLumemor(tester);
    await _openNamingDialog(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/naming_light.png'),
    );
  });

  testWidgets('naming dialog, dark', (tester) async {
    await pumpLumemor(tester, theme: 'dark');
    await _openNamingDialog(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/naming_dark.png'),
    );
  });

  testWidgets('person detail, light', (tester) async {
    await pumpLumemor(tester);
    await _openPeopleTab(tester);
    await tester.tap(find.text('Ada'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/person_light.png'),
    );
  });

  testWidgets('albums, light', (tester) async {
    await pumpLumemor(tester);
    await _openTab(tester, 'Albums');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/albums_light.png'),
    );
  });

  testWidgets('albums, dark', (tester) async {
    await pumpLumemor(tester, theme: 'dark');
    await _openTab(tester, 'Albums');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/albums_dark.png'),
    );
  });

  testWidgets('album detail, light', (tester) async {
    await pumpLumemor(tester);
    await _openTab(tester, 'Albums');
    await tester.tap(find.text('Spring Festival 2026'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/album_detail_light.png'),
    );
  });

  testWidgets('album detail, dark', (tester) async {
    await pumpLumemor(tester, theme: 'dark');
    await _openTab(tester, 'Albums');
    await tester.tap(find.text('Spring Festival 2026'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/album_detail_dark.png'),
    );
  });

  testWidgets('me, light', (tester) async {
    await pumpLumemor(tester, data: _finishedBackup());
    await _openTab(tester, 'Me');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/me_light.png'),
    );
  });

  testWidgets('me, dark', (tester) async {
    await pumpLumemor(tester, data: _finishedBackup(), theme: 'dark');
    await _openTab(tester, 'Me');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/me_dark.png'),
    );
  });

  testWidgets('backup, light', (tester) async {
    await pumpLumemor(tester, data: _finishedBackup());
    await tester.tap(find.byIcon(Icons.cloud_upload_outlined));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/backup_light.png'),
    );
  });

  testWidgets('backup, dark', (tester) async {
    await pumpLumemor(tester, data: _finishedBackup(), theme: 'dark');
    await tester.tap(find.byIcon(Icons.cloud_upload_outlined));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/backup_dark.png'),
    );
  });
}
