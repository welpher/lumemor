@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/app.dart';
import 'package:lumemor/core/session.dart';
import 'package:lumemor/pairing/pairing_models.dart';
import 'package:lumemor/pairing/pairing_page.dart';
import 'package:lumemor/pairing/pairing_repository.dart';
import 'package:lumemor/pairing/qr_scanner_view.dart';
import 'package:lumemor/places/map_tiles.dart';
import 'package:lumemor/repository/albums_models.dart';
import 'package:lumemor/repository/timeline_models.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_albums_repository.dart';
import 'support/fake_discovery.dart';
import 'support/fake_pairing_repository.dart';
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

Future<void> _openViewer(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('nov-02-b')));
  await tester.pumpAndSettle();
}

Future<void> _openViewerInfo(WidgetTester tester) async {
  await _openViewer(tester);
  await tester.tap(find.byIcon(Icons.info_outline_rounded));
  await tester.pumpAndSettle();
}

Future<void> _openSearchResults(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.search_rounded));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'beach');
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

Future<void> _openPlaces(WidgetTester tester) async {
  await _openTab(tester, 'Me');
  await tester.tap(find.text('Places'));
  await tester.pumpAndSettle();
}

Future<void> _openPlacesList(WidgetTester tester) async {
  await _openPlaces(tester);
  await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
  await tester.pumpAndSettle();
}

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

/// The first-run flow (§7.12): the phone holds no credential.
Future<void> _pumpPairing(
  WidgetTester tester, {
  String theme = 'light',
  List<DiscoveredInstance> found = const [],
  PairingRepository? pairing,
  QrScannerViewBuilder? qrScanner,
}) {
  return pumpLumemor(
    tester,
    session: const Session.none(),
    theme: theme,
    discovery: FakeDiscovery(found: found),
    pairing: pairing,
    qrScanner: qrScanner,
  );
}

/// The found state, with the design's single instance card.
Future<void> _pumpPairingFound(WidgetTester tester, {String theme = 'light'}) =>
    _pumpPairing(tester, theme: theme, found: [sampleInstance()]);

/// The error state: a scanned code the server refused.
Future<void> _pumpPairingError(
  WidgetTester tester, {
  String theme = 'light',
}) async {
  await _pumpPairing(
    tester,
    theme: theme,
    pairing: FakePairingRepository(failure: const PairingCodeRejected()),
  );
  await tester.tap(find.text('Scan a code from your other device'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('fake-scan')));
  await tester.pumpAndSettle();
}

/// The login face of the first run: a remembered instance, no credential.
Future<void> _pumpLogin(WidgetTester tester, {String theme = 'light'}) {
  return pumpLumemor(
    tester,
    theme: theme,
    session: const Session(baseUrl: 'http://192.168.1.8:8244', token: ''),
  );
}

/// The empty state: the two-second window closed with nothing.
Future<void> _pumpPairingEmpty(
  WidgetTester tester, {
  String theme = 'light',
}) async {
  await _pumpPairing(tester, theme: theme);
  await tester.pump(discoveryWindow);
  await tester.pumpAndSettle();
}

/// A camera that cannot start: the QR page's own honest state.
Widget _cameraUnavailable(
  BuildContext context, {
  required QrCodeCallback onCode,
  required Widget unavailable,
}) => unavailable;

Future<void> _pumpPairingCameraUnavailable(
  WidgetTester tester, {
  String theme = 'light',
}) async {
  await _pumpPairing(tester, theme: theme, qrScanner: _cameraUnavailable);
  await tester.tap(find.text('Scan a code from your other device'));
  await tester.pumpAndSettle();
}

/// The full-screen red alert: the manual probe found a changed certificate.
Future<void> _pumpPairingTofu(
  WidgetTester tester, {
  String theme = 'light',
}) async {
  await _pumpPairing(
    tester,
    theme: theme,
    pairing: FakePairingRepository(failure: const ChangedCertificate()),
  );
  await tester.tap(find.text('Enter the address manually'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'https://photos.example.com');
  await tester.pump();
  await tester.tap(find.text('Connect'));
  await tester.pumpAndSettle();
}

/// The pair-a-new-device sheet (§7.12's 2026-12-03 pin), reached the way a
/// person reaches it: the me tab, then the row. The clock is scripted so the
/// countdown reads a fixed value in the image.
Future<void> _openPairInvite(
  WidgetTester tester, {
  String theme = 'light',
  Duration left = const Duration(minutes: 5),
  Duration ttl = const Duration(minutes: 5),
}) async {
  final mintedAt = DateTime.utc(2026, 12, 4, 9);
  var now = mintedAt;
  final pairing = FakePairingRepository(
    now: () => now,
    inviteExpiresAt: mintedAt.add(ttl),
  );
  await pumpLumemor(
    tester,
    theme: theme,
    data: _finishedBackup(),
    pairing: pairing,
    clock: () => now,
  );
  await openTab(tester, 'Me');
  await tester.scrollUntilVisible(
    find.text('Server management lives in the web app, not here.'),
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Pair a new device'));
  await tester.pumpAndSettle();
  // The mint's answer and the first frame read the same instant; move the
  // clock forward by however much of the window the golden should show already
  // spent, so the countdown in the image is a fixed value.
  now = mintedAt.add(ttl - left);
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

/// The expired face: the same sheet once the server's window closed. The
/// advance happens before the last pump, and the ticker turns it over.
Future<void> _openPairInviteExpired(
  WidgetTester tester, {
  String theme = 'light',
}) => _openPairInvite(
  tester,
  theme: theme,
  left: Duration.zero,
  ttl: const Duration(minutes: 5),
);

/// The me page's sign-out confirmation sheet.
Future<void> _openSignOutSheet(WidgetTester tester) async {
  await _openTab(tester, 'Me');
  // Scroll past the sign-out row to the footer, so the row clears the capsule
  // bar and the tap lands on it.
  await tester.scrollUntilVisible(
    find.text('Server management lives in the web app, not here.'),
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sign out'));
  await tester.pumpAndSettle();
}

/// The memory player's four faces (§7.16). The reel is a running clock, so
/// the pumps are explicit and the playing frame is anchored: step to the
/// second photo, start the reel, let exactly one second of four elapse.
Future<void> _openMemory(
  WidgetTester tester, {
  String theme = 'light',
  FakeAlbumsRepository? albums,
}) async {
  await pumpLumemor(tester, theme: theme, albums: albums);
  await tester.tap(find.text('2023 · Qingdao'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump();
}

Future<void> _openMemoryPlaying(
  WidgetTester tester, {
  String theme = 'light',
}) async {
  await _openMemory(tester, theme: theme);
  await tester.tap(find.byKey(const ValueKey('memory-next')));
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('memory-toggle')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _openMemoryGrid(
  WidgetTester tester, {
  String theme = 'light',
}) async {
  await _openMemory(tester, theme: theme);
  await tester.tap(find.byKey(const ValueKey('memory-grid')));
  await tester.pump();
}

Future<void> _pumpMemoryEmpty(
  WidgetTester tester, {
  String theme = 'light',
}) async {
  await _openMemory(
    tester,
    theme: theme,
    albums: FakeAlbumsRepository(
      details: {
        'memory-qingdao': const AlbumDetailData(
          id: 'memory-qingdao',
          itemCount: 0,
          photoCount: 0,
          items: [],
        ),
      },
    ),
  );
}

Future<void> _pumpMemoryGone(
  WidgetTester tester, {
  String theme = 'light',
}) async {
  await _openMemory(
    tester,
    theme: theme,
    albums: FakeAlbumsRepository(gone: {'memory-qingdao'}),
  );
}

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

  testWidgets('viewer, light', (tester) async {
    await pumpLumemor(tester);
    await _openViewer(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/viewer_light.png'),
    );
  });

  testWidgets('viewer, dark', (tester) async {
    await pumpLumemor(tester, theme: 'dark');
    await _openViewer(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/viewer_dark.png'),
    );
  });

  testWidgets('viewer info sheet, light', (tester) async {
    await pumpLumemor(tester);
    await _openViewerInfo(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/viewer_info_light.png'),
    );
  });

  testWidgets('viewer info sheet, dark', (tester) async {
    await pumpLumemor(tester, theme: 'dark');
    await _openViewerInfo(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/viewer_info_dark.png'),
    );
  });

  testWidgets('search with results, light', (tester) async {
    await pumpLumemor(tester);
    await _openSearchResults(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/search_light.png'),
    );
  });

  testWidgets('search with results, dark', (tester) async {
    await pumpLumemor(tester, theme: 'dark');
    await _openSearchResults(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/search_dark.png'),
    );
  });

  testWidgets('search, empty query, light', (tester) async {
    await pumpLumemor(tester, recents: const ['beach', 'Ada', 'Qingdao']);
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/search_empty_light.png'),
    );
  });

  testWidgets('search, empty query, dark', (tester) async {
    await pumpLumemor(
      tester,
      theme: 'dark',
      recents: const ['beach', 'Ada', 'Qingdao'],
    );
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/search_empty_dark.png'),
    );
  });

  testWidgets('places with the heat map, light', (tester) async {
    await pumpLumemor(tester, mapTiles: MapTilesState.unavailable);
    await _openPlaces(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/places_light.png'),
    );
  });

  testWidgets('places with the heat map, dark', (tester) async {
    await pumpLumemor(
      tester,
      theme: 'dark',
      mapTiles: MapTilesState.unavailable,
    );
    await _openPlaces(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/places_dark.png'),
    );
  });

  testWidgets('places as a list, light', (tester) async {
    await pumpLumemor(tester);
    await _openPlacesList(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/places_list_light.png'),
    );
  });

  testWidgets('places as a list, dark', (tester) async {
    await pumpLumemor(tester, theme: 'dark');
    await _openPlacesList(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/places_list_dark.png'),
    );
  });

  // The first-run flow (§7.12): scanning, found, the manual sheet, the
  // refused-code error, and the login face -- light and dark.
  testWidgets('pairing, scanning, light', (tester) async {
    await _pumpPairing(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_scanning_light.png'),
    );
  });

  testWidgets('pairing, scanning, dark', (tester) async {
    await _pumpPairing(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_scanning_dark.png'),
    );
  });

  testWidgets('pairing, found, light', (tester) async {
    await _pumpPairingFound(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_found_light.png'),
    );
  });

  testWidgets('pairing, found, dark', (tester) async {
    await _pumpPairingFound(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_found_dark.png'),
    );
  });

  testWidgets('pairing, manual sheet, light', (tester) async {
    await _pumpPairing(tester);
    await tester.tap(find.text('Enter the address manually'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_manual_light.png'),
    );
  });

  testWidgets('pairing, manual sheet, dark', (tester) async {
    await _pumpPairing(tester, theme: 'dark');
    await tester.tap(find.text('Enter the address manually'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_manual_dark.png'),
    );
  });

  testWidgets('pairing, refused code, light', (tester) async {
    await _pumpPairingError(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_error_light.png'),
    );
  });

  testWidgets('pairing, refused code, dark', (tester) async {
    await _pumpPairingError(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_error_dark.png'),
    );
  });

  testWidgets('login, light', (tester) async {
    await _pumpLogin(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/login_light.png'),
    );
  });

  testWidgets('login, dark', (tester) async {
    await _pumpLogin(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/login_dark.png'),
    );
  });

  testWidgets('pairing, empty, light', (tester) async {
    await _pumpPairingEmpty(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_empty_light.png'),
    );
  });

  testWidgets('pairing, empty, dark', (tester) async {
    await _pumpPairingEmpty(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_empty_dark.png'),
    );
  });

  testWidgets('pairing, camera unavailable, light', (tester) async {
    await _pumpPairingCameraUnavailable(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_camera_light.png'),
    );
  });

  testWidgets('pairing, camera unavailable, dark', (tester) async {
    await _pumpPairingCameraUnavailable(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_camera_dark.png'),
    );
  });

  testWidgets('pairing, changed certificate, light', (tester) async {
    await _pumpPairingTofu(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_tofu_light.png'),
    );
  });

  testWidgets('pairing, changed certificate, dark', (tester) async {
    await _pumpPairingTofu(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pairing_tofu_dark.png'),
    );
  });

  testWidgets('sign-out sheet, light', (tester) async {
    await pumpLumemor(tester, data: _finishedBackup());
    await _openSignOutSheet(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/sign_out_light.png'),
    );
  });

  testWidgets('sign-out sheet, dark', (tester) async {
    await pumpLumemor(tester, data: _finishedBackup(), theme: 'dark');
    await _openSignOutSheet(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/sign_out_dark.png'),
    );
  });

  // The pair-a-new-device sheet (§7.12's 2026-12-03 pin): the code, its
  // countdown and the warning -- light and dark -- plus the expired face. The
  // code is black on white in BOTH themes by design; the dark pair differing
  // only in the sheet's chrome is the point.
  testWidgets('pair invite sheet, light', (tester) async {
    await _openPairInvite(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pair_invite_light.png'),
    );
  });

  testWidgets('pair invite sheet, dark', (tester) async {
    await _openPairInvite(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pair_invite_dark.png'),
    );
  });

  testWidgets('pair invite sheet, expired', (tester) async {
    await _openPairInviteExpired(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/pair_invite_expired.png'),
    );
  });

  // The player and the grid sit on the viewer's media chrome (the palette's
  // night ground with media ink), which is theme-INDEPENDENT by design: the
  // dark pair is byte-identical to the light one on purpose. Do not "fix" the
  // duplication -- a themed media chrome would be a design change, not a bug.
  testWidgets('memory player, light', (tester) async {
    await _openMemoryPlaying(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/memory_player_light.png'),
    );
  });

  testWidgets('memory player, dark', (tester) async {
    await _openMemoryPlaying(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/memory_player_dark.png'),
    );
  });

  testWidgets('memory all-photos grid, light', (tester) async {
    await _openMemoryGrid(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/memory_grid_light.png'),
    );
  });

  testWidgets('memory all-photos grid, dark', (tester) async {
    await _openMemoryGrid(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/memory_grid_dark.png'),
    );
  });

  testWidgets('memory empty, light', (tester) async {
    await _pumpMemoryEmpty(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/memory_empty_light.png'),
    );
  });

  testWidgets('memory empty, dark', (tester) async {
    await _pumpMemoryEmpty(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/memory_empty_dark.png'),
    );
  });

  testWidgets('memory cannot open, light', (tester) async {
    await _pumpMemoryGone(tester);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/memory_gone_light.png'),
    );
  });

  testWidgets('memory cannot open, dark', (tester) async {
    await _pumpMemoryGone(tester, theme: 'dark');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/memory_gone_dark.png'),
    );
  });

  // ---------------------------------------------------------------------------
  // The browse walls (§7.20): favorites, the archive and the trash, reached
  // from the me tab's Browse group. Three phone faces and one 834 frame -- the
  // wide one proves the wall's columns come from the constraint, not from a
  // phone constant.
  // ---------------------------------------------------------------------------

  Future<void> openBrowseWall(
    WidgetTester tester,
    String label, {
    Size size = referenceSize,
  }) async {
    await pumpLumemor(tester, size: size);
    await openTab(tester, 'Me');
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('favorites wall, light', (tester) async {
    await openBrowseWall(tester, 'Favorites');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/browse_favorites_light.png'),
    );
  });

  testWidgets('archive wall, light', (tester) async {
    await openBrowseWall(tester, 'Archive');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/browse_archived_light.png'),
    );
  });

  testWidgets('trash wall, light', (tester) async {
    await openBrowseWall(tester, 'Trash');
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/browse_trash_light.png'),
    );
  });

  testWidgets('trash wall, 834, light', (tester) async {
    await openBrowseWall(tester, 'Trash', size: compactTabletSize);
    await expectLater(
      find.byType(LumemorApp),
      matchesGoldenFile('goldens/browse_trash_834_light.png'),
    );
  });

  // ---------------------------------------------------------------------------
  // The tablet set (§7.17). Five representative faces at the sample's two
  // frames -- 834×1194 portrait and 1194×834 landscape -- light and dark. They
  // are chosen to cover the container facts the pin changes, not to double
  // every phone face:
  //
  //   timeline  the top strip, the 5 -> 7 columns, the memories strip;
  //   albums    the cover wall at 834 and the two-pane at 1194 (same path);
  //   people    the named list at 834 and the two-pane at 1194;
  //   me        the reading surface, which must not stretch;
  //   viewer    the media alone at 834 and the 360 rail at 1194.
  //
  // The phone's 390 goldens above are untouched: same files, same pixels.
  // ---------------------------------------------------------------------------

  /// The two tablet frames, by the width class they land in.
  const compact = compactTabletSize;
  const wide = wideTabletSize;

  Future<void> pumpTablet(
    WidgetTester tester,
    Size size, {
    String theme = 'light',
  }) => pumpLumemor(tester, size: size, theme: theme, data: _finishedBackup());

  /// Albums: the wall below 1024, the two-pane above it. The tap is the same
  /// row either way -- the path does not fork, only the container does.
  Future<void> openTabletAlbums(WidgetTester tester, Size size) async {
    await openTab(tester, 'Albums');
    if (size.width >= 1024) {
      await tester.tap(find.text('Spring Festival 2026'));
      await tester.pumpAndSettle();
    }
  }

  Future<void> openTabletPeople(WidgetTester tester, Size size) async {
    await openTab(tester, 'People');
    if (size.width >= 1024) {
      await tester.tap(find.text('Ada'));
      await tester.pumpAndSettle();
    }
  }

  for (final frame in const [
    (name: '834', size: compact),
    (name: '1194', size: wide),
  ]) {
    for (final theme in const ['light', 'dark']) {
      testWidgets('tablet timeline, ${frame.name}, $theme', (tester) async {
        await pumpTablet(tester, frame.size, theme: theme);
        await expectLater(
          find.byType(LumemorApp),
          matchesGoldenFile('goldens/tablet_timeline_${frame.name}_$theme.png'),
        );
      });

      testWidgets('tablet albums, ${frame.name}, $theme', (tester) async {
        await pumpTablet(tester, frame.size, theme: theme);
        await openTabletAlbums(tester, frame.size);
        await expectLater(
          find.byType(LumemorApp),
          matchesGoldenFile('goldens/tablet_albums_${frame.name}_$theme.png'),
        );
      });

      testWidgets('tablet people, ${frame.name}, $theme', (tester) async {
        await pumpTablet(tester, frame.size, theme: theme);
        await openTabletPeople(tester, frame.size);
        await expectLater(
          find.byType(LumemorApp),
          matchesGoldenFile('goldens/tablet_people_${frame.name}_$theme.png'),
        );
      });

      testWidgets('tablet me, ${frame.name}, $theme', (tester) async {
        await pumpTablet(tester, frame.size, theme: theme);
        await openTab(tester, 'Me');
        await expectLater(
          find.byType(LumemorApp),
          matchesGoldenFile('goldens/tablet_me_${frame.name}_$theme.png'),
        );
      });

      testWidgets('tablet viewer, ${frame.name}, $theme', (tester) async {
        await pumpTablet(tester, frame.size, theme: theme);
        await tester.tap(find.byKey(const ValueKey('nov-02-b')));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(LumemorApp),
          matchesGoldenFile('goldens/tablet_viewer_${frame.name}_$theme.png'),
        );
      });
    }
  }
}
