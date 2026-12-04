import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumemor/app.dart';
import 'package:lumemor/core/i18n.dart';
import 'package:lumemor/core/session.dart';
import 'package:lumemor/core/session_controller.dart';
import 'package:lumemor/core/theme.dart';
import 'package:lumemor/core/tokens.dart';
import 'package:lumemor/launch/launch_overlay.dart';
import 'package:lumemor/launch/wordmark.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

/// The launch state's contract (brand §5.1, mobile IA §7.21): the block's
/// timeline, the composition's geometry, the asset colours, the two worlds
/// it covers, and the three ways it must never replay.
void main() {
  group('the block timeline', () {
    test('the develop is 520ms over 0/80/160/280ms, the gold tile 600ms', () {
      expect(LumemorLaunch.tileDevelop, const Duration(milliseconds: 520));
      expect(LumemorLaunch.goldDevelop, const Duration(milliseconds: 600));
      expect(LumemorLaunch.staggers, const [
        Duration.zero,
        Duration(milliseconds: 80),
        Duration(milliseconds: 160),
        Duration(milliseconds: 280),
      ]);
      // The gold tile is the third slot and takes the last stagger, so the
      // develop ends at 280 + 600 = 880ms -- inside the 900ms beat.
      expect(LumemorLaunch.goldTile, 2 + 1);
      expect(
        LumemorLaunch.staggers.last + LumemorLaunch.goldDevelop,
        const Duration(milliseconds: 880),
      );
    });

    test('the wordmark rises 280ms after a 620ms hold, ending at the beat', () {
      expect(LumemorLaunch.wordRise, const Duration(milliseconds: 280));
      expect(LumemorLaunch.wordDelay, const Duration(milliseconds: 620));
      expect(
        LumemorLaunch.wordDelay + LumemorLaunch.wordRise,
        const Duration(milliseconds: 900),
      );
    });

    test(
      'the shortest beat, the fade and the waiting line are the pinned values',
      () {
        // 900ms is the one exception to "fade as soon as ready": early data
        // does not skip it, late data waits on the settled mark.
        expect(LumemorLaunch.shortestBeat, const Duration(milliseconds: 900));
        expect(LumemorLaunch.fadeOut, const Duration(milliseconds: 250));
        expect(LumemorLaunch.waitingLine, const Duration(milliseconds: 2500));
      },
    );
  });

  group('the composition', () {
    test('is the launch lockup: 128 icon, 148 wordmark, 18 between', () {
      expect(LumemorLaunch.iconSize, 128);
      expect(LumemorLaunch.wordmarkWidth, 148);
      expect(LumemorLaunch.gap, 18);
      // 0.14 x the icon height, as brand §5.1 states the gap.
      expect(LumemorLaunch.gap, closeTo(LumemorLaunch.iconSize * 0.14, 0.1));
    });

    test('the four tile boxes are the specimen percentages of the icon', () {
      // (left, top, width, height) in the specimen's slot order, read off
      // products/lumemor/ui/splash.html.
      expect(LumemorLaunch.tiles, [
        (0.109375, 0.109375, 0.40565, 0.33052),
        (0.57512, 0.109375, 0.3155, 0.33052),
        (0.57512, 0.5, 0.3155, 0.40565),
        (0.109375, 0.5, 0.40565, 0.40565),
      ]);
      // Two wide tiles on top, the bottom-left one square and the largest:
      // the gold tile is the subject.
      for (final (left, top, width, height) in LumemorLaunch.tiles) {
        for (final value in [left, top, width, height]) {
          expect(value, inInclusiveRange(0, 1));
        }
      }
    });

    test(
      'the four ink fills are the identity assets, never a control token',
      () {
        // The web reads these from mark-on-light.svg / mark-on-dark.svg; the
        // app must carry the same bytes because it cannot read the SVGs.
        expect(LumemorMarkTiles.light, const [
          Color(0xFF3F2B75),
          Color(0xFF5B3FA0),
          Color(0xFFF5C518),
          Color(0xFF7E63C4),
        ]);
        expect(LumemorMarkTiles.dark, const [
          Color(0xFFF5EFE2),
          Color(0xFFF7E7C8),
          Color(0xFFF5C518),
          Color(0xFFF5EFE2),
        ]);
        // The gold tile is identical in both faces.
        expect(LumemorMarkTiles.light[2], LumemorMarkTiles.dark[2]);
        // The light set is not the UI's accent roles: the mark's violet-700
        // is the accent, but the fourth cell and the gold must not collide
        // with any control token.
        expect(LumemorMarkTiles.light[3], isNot(LumemorColors.light.accent));
        expect(LumemorMarkTiles.light[2], isNot(LumemorPalette.gold600));
      },
    );

    test('the identity asset file carries the same four fills (drift pin)', () {
      // The agent cannot import the SVG, so the colours are pinned against
      // the file itself: a re-inked mark fails here before it can ship a
      // second palette in the launch state.
      final svg = File('../web/static/brand/mark-on-light.svg')
          .readAsStringSync();
      final fills = RegExp(r'fill="(#[0-9A-Fa-f]{6})"')
          .allMatches(svg)
          .map((match) {
            return match.group(1)!.toUpperCase().replaceFirst('#', '0xFF');
          })
          .toList();
      expect(fills, hasLength(4));
      expect(fills, [
        _hex(LumemorMarkTiles.light[0]),
        _hex(LumemorMarkTiles.light[1]),
        _hex(LumemorMarkTiles.light[2]),
        _hex(LumemorMarkTiles.light[3]),
      ]);

      final darkSvg = File('../web/static/brand/mark-on-dark.svg')
          .readAsStringSync();
      final darkFills = RegExp(r'fill="(#[0-9A-Fa-f]{6})"')
          .allMatches(darkSvg)
          .map((match) {
            return match.group(1)!.toUpperCase().replaceFirst('#', '0xFF');
          })
          .toList();
      expect(darkFills, [
        _hex(LumemorMarkTiles.dark[0]),
        _hex(LumemorMarkTiles.dark[1]),
        _hex(LumemorMarkTiles.dark[2]),
        _hex(LumemorMarkTiles.dark[3]),
      ]);
    });

    test('the wordmark is the same vector as the web shell (drift pin)', () {
      final svg = File('../web/static/brand/wordmark.svg').readAsStringSync();
      final data = RegExp(r'd="([^"]+)"').firstMatch(svg)!.group(1)!;
      // Whitespace is not part of the geometry: the Dart literal is the
      // same path split across source lines.
      String normalize(String value) => value.replaceAll(RegExp(r'\s+'), '');
      expect(normalize(LumemorWordmark.path), normalize(data));
      expect(LumemorWordmark.viewBox, const Rect.fromLTWH(25, -753, 4086, 803));
      // The source's command set is what the parser handles.
      expect(
        RegExp(r'[A-Za-z]').allMatches(data).map((m) => m.group(0)).toSet(),
        {'M', 'Q', 'L', 'H', 'V', 'Z'},
      );
    });
  });

  group('the mount', () {
    testWidgets('a cold start paints it, holds the beat, then hands over', (
      tester,
    ) async {
      await pumpLumemor(tester, skipLaunch: false);
      // The first frame after the pump is the launch state.
      expect(find.byType(LumemorLaunch), findsOneWidget);
      // The develop has not finished yet.
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(LumemorLaunch), findsOneWidget);
      // Still holding at the beat's edge: the content is ready long before,
      // but early data does not skip the shortest beat.
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(LumemorLaunch), findsOneWidget);
      // Past 900ms the fade runs (250ms), then the overlay is gone.
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.byType(LumemorLaunch), findsNothing);
      // And the app underneath is the shell, not a blank frame.
      expect(find.text('Timeline'), findsWidgets);
    });

    testWidgets(
      'the waiting line appears at 2500ms, in the reader\'s own language',
      (tester) async {
        // The overlay on its own, with a readiness that never arrives: this is
        // the "data is late" case, where the mark settles and holds.
        final ready = ValueNotifier<bool>(false);
        addTearDown(ready.dispose);
        await tester.pumpWidget(
          LumemorI18nScope(
            i18n: LumemorI18n('zh-Hans'),
            child: MaterialApp(
              theme: LumemorTheme.light(),
              home: LumemorLaunch(ready: ready),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 2400));
        expect(find.text('正在载入…'), findsOneWidget);
        // Invisible until then: the widget is there from the first frame but
        // fully transparent, so the settled mark never shifts under it.
        final opacity = tester.widget<Opacity>(
          find
              .ancestor(of: find.text('正在载入…'), matching: find.byType(Opacity))
              .first,
        );
        expect(opacity.opacity, 0);
        await tester.pump(const Duration(milliseconds: 200));
        final visible = tester.widget<Opacity>(
          find
              .ancestor(of: find.text('正在载入…'), matching: find.byType(Opacity))
              .first,
        );
        expect(visible.opacity, 1);
      },
    );

    testWidgets('reduced motion skips the launch state outright', (
      tester,
    ) async {
      // The platform's switch is on: straight to content, never a shortened
      // dance. The mount reads the dispatcher directly (no MediaQuery yet).
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await pumpLumemor(tester, skipLaunch: false);
      expect(find.byType(LumemorLaunch), findsNothing);
      expect(find.text('Timeline'), findsWidgets);
    });
  });

  group('the no-replay rules', () {
    testWidgets('a resume from the background never replays it', (
      tester,
    ) async {
      await pumpLumemor(tester, skipLaunch: false);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(find.byType(LumemorLaunch), findsNothing);

      // Background, then resume: the lifecycle transition is the one a
      // mounted overlay could be tempted to restart on. Nothing listens to
      // it, so the render tree is untouched.
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.byType(LumemorLaunch), findsNothing);
    });

    testWidgets('navigation inside the app never replays it', (tester) async {
      await pumpLumemor(tester, skipLaunch: false);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(find.byType(LumemorLaunch), findsNothing);

      await openTab(tester, 'Albums');
      expect(find.byType(LumemorLaunch), findsNothing);
      await openTab(tester, 'People');
      expect(find.byType(LumemorLaunch), findsNothing);
    });

    testWidgets('a sign-out to the pairing world does not replay it either', (
      tester,
    ) async {
      // The overlay is the root's, above both worlds: the boundary moving
      // from the shell to the first-run flow is not a cold start.
      await pumpLumemor(tester, skipLaunch: false);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(find.byType(LumemorLaunch), findsNothing);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(LumemorApp)),
      );
      await container.read(sessionControllerProvider.notifier).signOut();
      await tester.pumpAndSettle();
      // The sign-in face replaces the shell (the address is remembered, the
      // credential is not), and the launch state did not come back with it.
      expect(find.byType(LumemorLaunch), findsNothing);
      expect(find.text('Sign in'), findsWidgets);
      expect(find.text('Timeline'), findsNothing);
    });
  });

  _nativeAssets();

  group('the hand-over is not a remount', () {
    testWidgets('the content keeps its state across the overlay leaving', (
      tester,
    ) async {
      // The shape of the root's Stack is constant: only the overlay goes.
      // Swapping the tree shape at handover would rebuild every page and
      // drop an in-progress form (the login face's notice, the email
      // field) -- the reason this test exists.
      await pumpLumemor(
        tester,
        skipLaunch: false,
        session: const Session(baseUrl: 'http://192.168.1.8:8244', token: ''),
      );
      // Type into the login form while the launch state still covers it.
      await tester.enterText(
        find.byType(EditableText).first,
        'someone@example.com',
      );
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(find.byType(LumemorLaunch), findsNothing);
      // The typed value survived the handover: the content was never
      // rebuilt.
      final field = tester.widget<EditableText>(
        find.byType(EditableText).first,
      );
      expect(field.controller.text, 'someone@example.com');
    });
  });
}

/// A token's colour as the identity file spells it (`0xFFRRGGBB`).
String _hex(Color color) {
  final argb = color.toARGB32();
  return '0x${argb.toRadixString(16).toUpperCase().padLeft(8, '0')}';
}

/// The native launch screens' parity pins (mobile IA §7.21's explicit
/// warning): the system splash and the Flutter first frame must agree on the
/// ground, the position and the size, or the hand-over flashes.
///
/// The assets cannot import a Dart constant, so this reads them as files and
/// pins them to the same numbers the widget uses.
void _nativeAssets() {
  group('the native launch screens match the Flutter first frame', () {
    test('the iOS mark is the whole lockup box, at the fixed size', () {
      // The storyboard centres this image; the Flutter frame centres a box
      // of exactly this size, so the paper tiles land in the same place.
      final storyboard = File('ios/Runner/Base.lproj/LaunchScreen.storyboard')
          .readAsStringSync();
      expect(
        storyboard,
        contains('<image name="LaunchImage" width="128" height="175"/>'),
      );

      for (final (file, scale) in [
        ('LaunchImage.png', 1),
        ('LaunchImage@2x.png', 2),
        ('LaunchImage@3x.png', 3),
      ]) {
        final bytes = File(
          'ios/Runner/Assets.xcassets/LaunchImage.imageset/$file',
        ).readAsBytesSync();
        // The PNG IHDR carries the pixel size at bytes 16..24.
        final width =
            bytes[16] << 24 | bytes[17] << 16 | bytes[18] << 8 | bytes[19];
        final height =
            bytes[20] << 24 | bytes[21] << 16 | bytes[22] << 8 | bytes[23];
        expect(width, (LumemorLaunch.iconSize * scale).round(), reason: file);
        expect(
          height,
          closeTo(LumemorLaunch.lockupHeight * scale, scale + 0.5),
          reason: file,
        );
      }
    });

    test('the iOS mark is blank paper, never the developed ink', () async {
      // A coloured native mark is the flash this block exists to remove: the
      // first Flutter frame falls back to blank paper, so the hand-over
      // would take the colour away. Decode the asset the platform will
      // actually show and read its pixels.
      final lightBytes = File(
        'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png',
      ).readAsBytesSync();
      final light = await _decode(lightBytes);
      final blank = lumemorMix(
        LumemorColors.light.text,
        LumemorColors.light.page,
        0.08,
      );
      expect(light.inkCount, greaterThan(0), reason: 'the asset has tiles');
      expect(light.distinctColours, {_rgb(blank)});

      final darkBytes = File(
        'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage-dark@3x.png',
      ).readAsBytesSync();
      final dark = await _decode(darkBytes);
      final darkBlank = lumemorMix(
        LumemorColors.dark.text,
        LumemorColors.dark.page,
        0.08,
      );
      expect(dark.distinctColours, {_rgb(darkBlank)});
    });

    test('the Android mark is the same blank composition, in both faces', () {
      final light = File('android/app/src/main/res/drawable/launch_mark.xml')
          .readAsStringSync();
      final dark = File(
        'android/app/src/main/res/drawable-night/launch_mark.xml',
      ).readAsStringSync();

      // The box is the whole lockup, so `gravity="center"` lands where the
      // Flutter frame's own centred box lands.
      for (final asset in [light, dark]) {
        expect(asset, contains('android:viewportWidth="128"'));
        expect(
          asset,
          contains(
            'android:viewportHeight="${LumemorLaunch.lockupHeight.toStringAsFixed(3)}"',
          ),
        );
        // Four tiles, all one fill.
        expect('#'.allMatches(asset).length, greaterThanOrEqualTo(4));
      }

      // The blank paper the widget paints, per face: the same two literals
      // the Flutter mix resolves to (see tokens.dart's _mix).
      final lightFill = lumemorMix(
        LumemorColors.light.text,
        LumemorColors.light.page,
        0.08,
      );
      final darkFill = lumemorMix(
        LumemorColors.dark.text,
        LumemorColors.dark.page,
        0.08,
      );
      expect(light, contains(_hexArgb(lightFill)));
      expect(dark, contains(_hexArgb(darkFill)));
    });

    test('the Android grounds are the page role in both faces', () {
      expect(
        File('android/app/src/main/res/values/colors.xml').readAsStringSync(),
        contains(
          '<color name="launch_ground">${_hexArgb(LumemorColors.light.page)}</color>',
        ),
      );
      expect(
        File('android/app/src/main/res/values-night/colors.xml')
            .readAsStringSync(),
        contains(
          '<color name="launch_ground">${_hexArgb(LumemorColors.dark.page)}</color>',
        ),
      );
      // The iOS colour set carries the same two values.
      final ios = File(
        'ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json',
      ).readAsStringSync();
      expect(ios, contains('"red" : "0xFB"'));
      expect(ios, contains('"red" : "0x14"'));
    });

    test('the launch drawable centres the mark on the ground', () {
      for (final file in [
        'android/app/src/main/res/drawable/launch_background.xml',
        'android/app/src/main/res/drawable-v21/launch_background.xml',
      ]) {
        final drawable = File(file).readAsStringSync();
        expect(drawable, contains('@color/launch_ground'), reason: file);
        expect(
          drawable,
          contains('android:drawable="@drawable/launch_mark"'),
          reason: file,
        );
        expect(drawable, contains('android:gravity="center"'), reason: file);
      }
    });

    test('Android 12+ carries the blank mark through the system splash', () {
      // The platform draws its own glass on 31+; if these styles omitted the
      // icon, the system would fall back to the launcher icon (the coloured
      // mark) and reintroduce the flash.
      for (final file in [
        'android/app/src/main/res/values-v31/styles.xml',
        'android/app/src/main/res/values-night-v31/styles.xml',
      ]) {
        final style = File(file).readAsStringSync();
        expect(
          style,
          contains(
            'android:windowSplashScreenAnimatedIcon">@drawable/launch_mark',
          ),
          reason: file,
        );
        expect(
          style,
          contains(
            'android:windowSplashScreenBackground">@color/launch_ground',
          ),
          reason: file,
        );
      }
    });
  });
}

/// The distinct RGB values of an image's opaque pixels, plus how many
/// pixels any tile covered.
typedef _Decoded = ({Set<int> distinctColours, int inkCount});

Future<_Decoded> _decode(List<int> bytes) async {
  final codec = await ui.instantiateImageCodec(Uint8List.fromList(bytes));
  final frame = await codec.getNextFrame();
  final data = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final pixels = data!.buffer.asUint8List();
  final colours = <int>{};
  var ink = 0;
  for (var index = 0; index < pixels.length; index += 4) {
    // Only the solid interior: the PNG's antialiased edges are blended
    // against transparency, which is the edge's business, not the fill's.
    if (pixels[index + 3] != 255) continue;
    ink++;
    colours.add(
      pixels[index] << 16 | pixels[index + 1] << 8 | pixels[index + 2],
    );
  }
  return (distinctColours: colours, inkCount: ink);
}

/// A colour as a packed 0xRRGGBB integer.
int _rgb(Color color) {
  final argb = color.toARGB32();
  return argb & 0xFFFFFF;
}

/// A token colour as the Android XML spells it (`#RRGGBB`).
String _hexArgb(Color color) {
  final argb = color.toARGB32();
  final rgb = argb & 0xFFFFFF;
  return '#${rgb.toRadixString(16).toUpperCase().padLeft(6, '0')}';
}
