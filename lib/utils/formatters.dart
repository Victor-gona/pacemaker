const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// 23/July/2026
String formatDate(DateTime d) => '${d.day}/${_months[d.month - 1]}/${d.year}';

/// 8:30 AM
String formatTime(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final period = d.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $period';
}

/// 8 hours, 1 hour, 7 hr 45 min, 20 min
String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0 && m == 0) return 'Less than a minute';
  if (h == 0) return '$m min';
  if (m == 0) return h == 1 ? '1 hour' : '$h hours';
  return '$h hr $m min';
}

/// 29 Oct
String formatShortDate(DateTime d) =>
    '${d.day} ${_months[d.month - 1].substring(0, 3)}';

/// The Monday of the week that [d] falls in (time stripped).
DateTime mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));

/// 25 hours, 7 hr 45 min, or "0 hours" when nothing was worked.
String formatTotalHours(Duration d) =>
    d.inMinutes == 0 ? '0 hours' : formatDuration(d);