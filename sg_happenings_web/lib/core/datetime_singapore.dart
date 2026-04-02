// Singapore Standard Time (UTC+8, no DST). API stores UTC; UI shows SGT.

const Duration _sgtOffset = Duration(hours: 8);

/// Parse ISO-8601 from the API as a UTC instant.
/// Naive strings (no offset) are treated as UTC (matches DB storage).
DateTime? parseUtcInstant(String iso) {
  if (iso.isEmpty) return null;
  final d = DateTime.tryParse(iso);
  if (d == null) return null;
  if (d.isUtc) return d;
  return DateTime.utc(
    d.year,
    d.month,
    d.day,
    d.hour,
    d.minute,
    d.second,
    d.millisecond,
    d.microsecond,
  );
}

/// Format a UTC instant for display as Singapore wall time: `31 Mar 2026, 17:00 SGT`.
String formatSingaporeDateTime(String iso) {
  if (iso.isEmpty) return '—';
  final utc = parseUtcInstant(iso);
  if (utc == null) return iso;
  final sg = utc.add(_sgtOffset);
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final m = months[sg.month - 1];
  return '${sg.day} $m ${sg.year}, ${sg.hour.toString().padLeft(2, '0')}:${sg.minute.toString().padLeft(2, '0')} SGT';
}

/// Picker values are Singapore wall clock (year/month/day/hour/minute).
/// Converts to the UTC instant stored by the API.
DateTime singaporeWallToUtc(DateTime yearMonthDayHourMinute) {
  final wallAsUtcClock = DateTime.utc(
    yearMonthDayHourMinute.year,
    yearMonthDayHourMinute.month,
    yearMonthDayHourMinute.day,
    yearMonthDayHourMinute.hour,
    yearMonthDayHourMinute.minute,
  );
  return wallAsUtcClock.subtract(_sgtOffset);
}

/// UTC instant → Singapore wall as a plain [DateTime] for date/time pickers (components only).
DateTime utcToSingaporeWallForPicker(DateTime utc) {
  final sg = utc.add(_sgtOffset);
  return DateTime(sg.year, sg.month, sg.day, sg.hour, sg.minute);
}

/// Label for picker state: Singapore wall clock (same pattern as [formatSingaporeDateTime]).
String formatSingaporeWallLabel(DateTime? d) {
  if (d == null) return 'Not set';
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final m = months[d.month - 1];
  return '${d.day} $m ${d.year}, ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')} SGT';
}
