import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/shell/app_shell.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:lumemor/core/i18n_catalog.g.dart';
import 'package:lumemor/core/tokens.dart';
import 'package:lumemor/shell/top_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

void main() {
  testWidgets('four tabs render with their labels', (tester) async {
    await pumpLumemor(tester);
    final capsule = find.byType(LumemorCapsule);
    expect(capsule, findsOneWidget);
    for (final label in ['Timeline', 'Albums', 'People', 'Me']) {
      expect(
        find.descendant(of: capsule, matching: find.text(label)),
        findsOneWidget,
      );
    }
  });

  testWidgets('a tab switch shows its page and moves the accent pill', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(LumemorCapsule),
        matching: find.text('Albums'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My albums'), findsOneWidget);
    final selected = tester.widget<AnimatedContainer>(
      find
          .descendant(
            of: find.byType(LumemorCapsule),
            matching: find.byType(AnimatedContainer),
          )
          .at(1),
    );
    expect(
      (selected.decoration! as BoxDecoration).color,
      LumemorColors.light.accent,
    );
  });

  testWidgets('the backup entry announces the mobile backup state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpLumemor(tester);
    expect(find.bySemanticsLabel('Backup · Backing up'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('icon buttons keep 44px hit boxes', (tester) async {
    await pumpLumemor(tester);
    final buttons = find.byType(LumemorIconButton);
    expect(buttons, findsNWidgets(2));
    for (var index = 0; index < 2; index++) {
      expect(tester.getSize(buttons.at(index)), const Size(44, 44));
    }
  });

  testWidgets('a pushed page has a back button, a title and no tab bar', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();

    // Search is the pushed page with a field instead of a centered title
    // (§7.10): the back key, the focused field, and no tab bar behind it.
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    expect(find.byType(LumemorCapsule), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(LumemorCapsule), findsOneWidget);
  });

  /// Any sheet proves the mechanism (§7.2/§7.14). The timeline's memory card
  /// used to be the vehicle; it is a full player now (§7.16), so the me
  /// page's appearance sheet is.
  Future<void> openAppearanceSheet(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(LumemorCapsule),
        matching: find.text('Me'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
  }

  testWidgets('a sheet closes with Escape', (tester) async {
    await pumpLumemor(tester);
    await openAppearanceSheet(tester);
    expect(find.text('System'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('System'), findsNothing);
  });

  testWidgets('a sheet closes on a scrim tap', (tester) async {
    await pumpLumemor(tester);
    await openAppearanceSheet(tester);
    await tester.tapAt(const Offset(20, 120));
    await tester.pumpAndSettle();
    expect(find.text('System'), findsNothing);
  });

  testWidgets('the dark preference reaches the resolved theme', (tester) async {
    await pumpLumemor(tester, theme: 'dark');
    final context = tester.element(find.byType(LumemorShell));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('zh-Hans renders from the shared catalog', (tester) async {
    await pumpLumemor(tester, locale: 'zh-Hans');
    final zh = kLumemorCatalogs['zh-Hans']!;
    expect(find.text(zh['nav_timeline']!), findsWidgets);
    expect(find.textContaining('2026'), findsWidgets);
  });

  testWidgets('the light preference resolves to the light theme', (
    tester,
  ) async {
    await pumpLumemor(tester, theme: 'light');
    final context = tester.element(find.byType(LumemorShell));
    expect(Theme.of(context).brightness, Brightness.light);
  });
}
