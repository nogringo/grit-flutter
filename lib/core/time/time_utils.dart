import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Time/date helpers shared across features.

/// Today's date with the time component stripped to midnight (local).
DateTime today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

/// Strips the time component off [date].
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Formats a time-of-day honouring the 24-hour preference.
String formatTime(DateTime time, {required bool is24Hr}) {
  final pattern = is24Hr ? 'HH:mm' : 'hh:mm a';
  return DateFormat(pattern).format(time);
}

/// Formats a [TimeOfDay] honouring the 24-hour preference.
String formatTimeOfDay(TimeOfDay tod, {required bool is24Hr}) {
  final dt = DateTime(2000, 1, 1, tod.hour, tod.minute);
  return formatTime(dt, is24Hr: is24Hr);
}

/// Localised full date, e.g. "Jun 13, 2026".
String formatDate(DateTime date, {String? localeName}) {
  return DateFormat.yMMMd(localeName).format(date);
}

/// Abbreviated weekday names (Mon..Sun) for the given locale, indexed 0..6.
List<String> shortWeekdayNames([String? localeName]) {
  final symbols = DateFormat('', localeName).dateSymbols.SHORTWEEKDAYS;
  // DateSymbols.SHORTWEEKDAYS is [Sun, Mon, ..., Sat]; reorder to Mon..Sun.
  return [
    symbols[1],
    symbols[2],
    symbols[3],
    symbols[4],
    symbols[5],
    symbols[6],
    symbols[0],
  ];
}
