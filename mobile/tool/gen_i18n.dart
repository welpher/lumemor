// Generates lib/core/i18n_catalog.g.dart from ../../i18n/{en,zh-Hans}.json.
//
// The product repo keeps one flat key-value file per locale and the web
// consumes it at build time; the app consumes the same files through this
// tiny generator (tech-stack §7.2's "small JSON-to-Dart generator"). The
// generated file is committed, and `test/i18n_test.dart` fails when it drifts
// from the JSON. Run from mobile/:
//
//   dart run tool/gen_i18n.dart
//
// No dependencies beyond dart:io and dart:convert on purpose.

import 'dart:convert';
import 'dart:io';

const List<String> _locales = ['en', 'zh-Hans'];
const String _output = 'lib/core/i18n_catalog.g.dart';

void main() {
  final entries = <String, Map<String, String>>{};
  for (final locale in _locales) {
    final file = File('../i18n/$locale.json');
    if (!file.existsSync()) {
      stderr.writeln('missing ${file.path} (run from mobile/)');
      exit(1);
    }
    final decoded = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final strings = <String, String>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is! String) {
        stderr.writeln('${file.path}: ${entry.key} is not a string');
        exit(1);
      }
      strings[entry.key] = value;
    }
    entries[locale] = strings;
  }

  final buffer = StringBuffer()
    ..writeln('// GENERATED FILE - DO NOT EDIT.')
    ..writeln('//')
    ..writeln('// Produced by tool/gen_i18n.dart from ../../i18n/*.json. The')
    ..writeln(
      '// generator is the only writer; test/i18n_test.dart fails on drift.',
    )
    ..writeln()
    ..writeln('/// The supported locales, in resolution order.')
    ..writeln('const List<String> kLumemorLocales = [')
    ..writeAll(_locales.map((l) => "  '${_escape(l)}',\n"))
    ..writeln('];')
    ..writeln()
    ..writeln('/// Every key of every supported locale.')
    ..writeln('const Map<String, Map<String, String>> kLumemorCatalogs = {');

  for (final locale in _locales) {
    final strings = entries[locale]!;
    final keys = strings.keys.toList()..sort();
    buffer.writeln("  '${_escape(locale)}': {");
    for (final key in keys) {
      buffer.writeln("    '${_escape(key)}': '${_escape(strings[key]!)}',");
    }
    buffer.writeln('  },');
  }
  buffer.writeln('};');

  final output = File(_output);
  output.writeAsStringSync(buffer.toString());
  stdout.writeln('wrote ${output.path} (${entries.length} locales)');
}

/// A single-quoted Dart string body: backslashes, quotes, dollars and the
/// control characters JSON can carry.
String _escape(String value) {
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    final char = String.fromCharCode(rune);
    switch (char) {
      case '\\':
        buffer.write(r'\\');
      case "'":
        buffer.write(r"\'");
      case r'$':
        buffer.write(r'\$');
      case '\n':
        buffer.write(r'\n');
      case '\r':
        buffer.write(r'\r');
      case '\t':
        buffer.write(r'\t');
      default:
        if (rune < 0x20) {
          buffer.write('\\u{${rune.toRadixString(16)}}');
        } else {
          buffer.write(char);
        }
    }
  }
  return buffer.toString();
}
