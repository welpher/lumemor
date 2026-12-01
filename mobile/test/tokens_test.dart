import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/core/theme_preference.dart';
import 'package:lumemor/core/tokens.dart';

void main() {
  test('colours live only in the token file', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.endsWith('core/tokens.dart')) continue;
      final source = entity.readAsStringSync();
      if (RegExp(r'Color\(0x|Color\.fromARGB|\bColors\.').hasMatch(source)) {
        offenders.add(entity.path);
      }
    }
    expect(offenders, isEmpty, reason: 'colour literals outside tokens.dart');
  });

  test('the web theme key and its three values are unchanged', () {
    expect(themeStorageKey, 'lumemor:theme');
    expect(themeStoredValues, ['system', 'light', 'dark']);
    for (final preference in ThemePreference.values) {
      expect(themeStoredValues, contains(preference.storedValue));
    }
  });

  test('the shell metrics mirror the mobile pins', () {
    expect(LumemorMetrics.capsuleInset, 14);
    expect(LumemorRadii.pill, 999);
    expect(LumemorMetrics.glassOpacity, .94);
    expect(LumemorMetrics.glassBlur, 20);
    expect(LumemorMetrics.collapseThreshold, 12);
    expect(LumemorMetrics.tileColumns, 3);
    expect(LumemorMetrics.tileSeam, 2);
    expect(LumemorMetrics.scrubberTrackWidth, 2);
    expect(LumemorMetrics.scrubberHandleWidth, 3);
    expect(LumemorMetrics.scrubberHandleHeight, 26);
    expect(LumemorMetrics.sheetMaxHeight, .86);
    expect(LumemorMotion.sheet, const Duration(milliseconds: 240));
    expect(LumemorMotion.longPress, const Duration(milliseconds: 420));
  });

  test('the light and dark roles are the theme.css pairs', () {
    expect(LumemorColors.light.page, LumemorPalette.paper);
    expect(LumemorColors.light.card, LumemorPalette.surface);
    expect(LumemorColors.light.accent, LumemorPalette.violet700);
    expect(LumemorColors.light.accentOn, LumemorPalette.surface);
    expect(LumemorColors.dark.page, LumemorPalette.night);
    expect(LumemorColors.dark.card, LumemorPalette.nightSurface);
    expect(LumemorColors.dark.accent, LumemorPalette.violet300);
    expect(LumemorColors.dark.accentOn, LumemorPalette.navy900);
    expect(LumemorColors.dark.text, LumemorPalette.creamText);
  });
}
