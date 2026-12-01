import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'i18n.dart';

/// Data formatting for the mobile surfaces: numbers, bytes and timestamps are
/// values, not copy -- they are localized by `intl`, never by a translation
/// key. Sentence copy still comes from `context.t`.
String _intlLocale(BuildContext context) =>
    context.i18n.locale == 'zh-Hans' ? 'zh' : context.i18n.locale;

String formatInt(BuildContext context, int value) =>
    NumberFormat.decimalPattern(_intlLocale(context)).format(value);

String formatDateTime(BuildContext context, DateTime value) =>
    DateFormat.yMMMd(_intlLocale(context)).add_Hm().format(value.toLocal());

/// A human byte size (`1,284 GB` style keeps the locale's separators). The
/// unit suffix is the SI symbol every locale uses.
String formatBytes(BuildContext context, int bytes) {
  if (bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final fraction = unit == 0 || value >= 100 ? 0 : 1;
  return '${NumberFormat.decimalPatternDigits(locale: _intlLocale(context), decimalDigits: fraction).format(value)} ${units[unit]}';
}
