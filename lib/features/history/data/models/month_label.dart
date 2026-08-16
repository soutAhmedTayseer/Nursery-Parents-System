const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// `"2026-08"` -> `"August 2026"`. Keeping the wire format (`YYYY-MM`) as the
/// cubit's source of truth and formatting only at render time means sorting
/// and comparing months never has to parse a display string back apart.
String monthLabel(String monthKey) {
  final parts = monthKey.split('-');
  final year = parts[0];
  final month = int.parse(parts[1]);
  return '${_monthNames[month - 1]} $year';
}
