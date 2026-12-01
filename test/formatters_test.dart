import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/utils/formatters.dart';

void main() {
  test('getInitials returns initials from a name', () {
    expect(getInitials('John Doe'), 'JD');
    expect(getInitials('Alice'), 'A');
    expect(getInitials('  Mary  Jane  Watson  '), 'MW');
    expect(getInitials('John Doe', maxLetters: 1), 'J');
    expect(getInitials(''), '?');
    expect(getInitials(null, fallback: 'P'), 'P');
  });

  test('date/time formatters produce expected strings', () {
    final date = DateTime(2024, 8, 5, 18, 7);

    expect(formatDate(date), '05/08/2024');
    expect(formatTime(date), '6:07 PM');
    expect(formatTime(DateTime(2024, 8, 5, 0, 30)), '12:30 AM');
    expect(formatTime(DateTime(2024, 8, 5, 12, 0)), '12:00 PM');
    expect(formatShortDate(date), 'Aug 5, 2024');
    expect(formatLongDate(date), 'August 5, 2024');
    expect(formatFullDate(date), 'Mon, August 5, 2024');
  });
}
