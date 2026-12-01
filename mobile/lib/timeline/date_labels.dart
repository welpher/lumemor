import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Date headings follow the app locale: its month-year form for the sticky
/// month band and its short month-day form for the day subsection. The
/// values are formatted dates, not new copy.
String monthLabelFor(BuildContext context, DateTime month) =>
    DateFormat.yMMMM(_intlLocale(context)).format(month);

String dayLabelFor(BuildContext context, DateTime day) =>
    DateFormat.MMMEd(_intlLocale(context)).format(day);

String _intlLocale(BuildContext context) {
  final tag = Localizations.localeOf(context).toLanguageTag();
  if (tag.startsWith('zh')) return 'zh';
  return 'en';
}
