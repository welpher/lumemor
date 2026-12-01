@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/app.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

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
}
