import 'package:intl/intl.dart';

/// Common display formatters shared across all features.
///
/// All date/time helpers convert to local time first, so values parsed
/// from UTC API timestamps are shown in the device's timezone.

// ---------------------------------------------------------------------------
// NAMES
// ---------------------------------------------------------------------------

/// Returns avatar initials for [name].
///
/// - `"John Smith"`      -> `"JS"`
/// - `"John Paul Smith"` -> `"JS"` (first + last word)
/// - `"John"`            -> `"J"`
/// - `""` / `null`       -> [fallback]
///
/// Pass `maxLetters: 1` to get only the first letter.
String getInitials(String? name, {int maxLetters = 2, String fallback = '?'}) {
  final parts = (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();

  if (parts.isEmpty) return fallback;

  if (maxLetters <= 1 || parts.length == 1) {
    return parts.first[0].toUpperCase();
  }

  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

// ---------------------------------------------------------------------------
// DATES & TIMES
// ---------------------------------------------------------------------------

/// `05/03/2026`
String formatDate(DateTime date) =>
    DateFormat('dd/MM/yyyy').format(date.toLocal());

/// `9:05 AM`
String formatTime(DateTime date) => DateFormat('h:mm a').format(date.toLocal());

/// `Mar 5, 2026`
String formatShortDate(DateTime date) =>
    DateFormat('MMM d, yyyy').format(date.toLocal());

/// `March 5, 2026`
String formatLongDate(DateTime date) =>
    DateFormat('MMMM d, yyyy').format(date.toLocal());

/// `Thu, March 5, 2026`
String formatFullDate(DateTime date) =>
    DateFormat('EEE, MMMM d, yyyy').format(date.toLocal());
