// The app's translation layer: flat keys from the shared i18n files, looked
// up through the generated catalog (i18n_catalog.g.dart).
//
// The values are ICU-style: simple `{name}` placeholders and the plural form
// `{count, plural, one {...} other {...}}` (with `#`, and the exact `=0` /
// `=1` selectors the trash copy uses). The parser below covers that subset;
// anything richer belongs in the i18n files' own tooling, not here.

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'i18n_catalog.g.dart';

class LumemorI18n {
  LumemorI18n(this.locale)
    : _catalog = kLumemorCatalogs[locale] ?? kLumemorCatalogs['en']!;

  final String locale;
  final Map<String, String> _catalog;

  /// The device locale resolved against the supported catalogs. Chinese
  /// resolves to the official zh-Hans; any other language falls back to en.
  static String resolve(Locale device) {
    if (device.languageCode == 'en') return 'en';
    if (device.languageCode == 'zh' && device.scriptCode != 'Hant') {
      return 'zh-Hans';
    }
    return 'en';
  }

  static Locale toLocale(String locale) {
    if (locale == 'zh-Hans') {
      return const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
    }
    return Locale(locale);
  }

  bool has(String key) => _catalog.containsKey(key);

  String t(String key, [Map<String, Object?> args = const {}]) {
    final pattern = _catalog[key];
    if (pattern == null) {
      assert(false, 'missing i18n key: $key');
      return key;
    }
    return _format(pattern, args, 0);
  }

  String _format(String pattern, Map<String, Object?> args, int depth) {
    final out = StringBuffer();
    var index = 0;
    while (index < pattern.length) {
      final char = pattern[index];
      if (char != '{') {
        out.write(char);
        index++;
        continue;
      }
      final end = _matchingBrace(pattern, index);
      if (end < 0) {
        out.write(char);
        index++;
        continue;
      }
      final inner = pattern.substring(index + 1, end);
      out.write(_resolveInner(inner, args, depth));
      index = end + 1;
    }
    return out.toString();
  }

  String _resolveInner(String inner, Map<String, Object?> args, int depth) {
    final parts = _splitTopLevel(inner, ',');
    if (parts.length >= 3 && parts[1].trim() == 'plural') {
      final name = parts[0].trim();
      final value = args[name];
      final number = value is num ? value : 0;
      final selectors = _parseSelectors(parts.sublist(2).join(','));
      final body =
          selectors['=${_trimNumber(number)}'] ??
          selectors[number == 1
              ? 'one'
              : number == 0 && selectors.containsKey('zero')
              ? 'zero'
              : 'other'] ??
          selectors['other'] ??
          '';
      return _format(
        body.replaceAll('#', _formatNumber(number)),
        args,
        depth + 1,
      );
    }
    final name = parts.first.trim();
    final value = args[name];
    return value == null ? '' : '$value';
  }

  List<String> _splitTopLevel(String value, String separator) {
    final parts = <String>[];
    var depth = 0;
    var start = 0;
    for (var i = 0; i < value.length; i++) {
      final char = value[i];
      if (char == '{') depth++;
      if (char == '}') depth--;
      if (char == separator && depth == 0) {
        parts.add(value.substring(start, i));
        start = i + 1;
      }
    }
    parts.add(value.substring(start));
    return parts;
  }

  Map<String, String> _parseSelectors(String source) {
    final selectors = <String, String>{};
    var index = 0;
    while (index < source.length) {
      while (index < source.length && source[index].trim().isEmpty) {
        index++;
      }
      final wordStart = index;
      while (index < source.length &&
          source[index] != '{' &&
          source[index].trim().isNotEmpty) {
        index++;
      }
      final word = source.substring(wordStart, index).trim();
      while (index < source.length && source[index].trim().isEmpty) {
        index++;
      }
      if (word.isEmpty || index >= source.length || source[index] != '{') {
        break;
      }
      final end = _matchingBrace(source, index);
      if (end < 0) break;
      selectors[word] = source.substring(index + 1, end);
      index = end + 1;
    }
    return selectors;
  }

  int _matchingBrace(String value, int open) {
    var depth = 0;
    for (var i = open; i < value.length; i++) {
      if (value[i] == '{') depth++;
      if (value[i] == '}') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }

  String _trimNumber(num value) =>
      value == value.roundToDouble() ? value.round().toString() : '$value';

  String _formatNumber(num value) {
    final target = locale == 'zh-Hans' ? 'zh' : locale;
    try {
      return NumberFormat.decimalPattern(target).format(value);
    } on ArgumentError {
      return NumberFormat.decimalPattern('en').format(value);
    }
  }
}

/// Provides the app's translator to the widget tree.
class LumemorI18nScope extends InheritedWidget {
  const LumemorI18nScope({super.key, required this.i18n, required super.child});

  final LumemorI18n i18n;

  static LumemorI18n of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<LumemorI18nScope>();
    assert(scope != null, 'LumemorI18nScope is missing above this widget');
    return scope!.i18n;
  }

  @override
  bool updateShouldNotify(LumemorI18nScope oldWidget) =>
      oldWidget.i18n.locale != i18n.locale;
}

extension LumemorI18nContext on BuildContext {
  LumemorI18n get i18n => LumemorI18nScope.of(this);

  String t(String key, [Map<String, Object?> args = const {}]) =>
      i18n.t(key, args);
}
