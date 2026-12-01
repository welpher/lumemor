@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/app.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Future<void> _openPeopleTab(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(LumemorCapsule),
      matching: find.text('People'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openNamingDialog(WidgetTester tester) async {
  await _openPeopleTab(tester);
  await tester.tap(find.text('4 more people to name'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('6 photos'));
  await tester.pumpAndSettle();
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
}
