import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/features/trips/domain/models/calendar_date.dart';

import 'fixtures.dart';

void main() {
  test('counts days in both directions across month and year boundaries', () {
    final start = CalendarDate(2023, 12, 31);
    final end = CalendarDate(2024, 2, 1);
    expect(start.daysUntil(end), 32);
    expect(end.daysUntil(start), -32);
    expect(start.compareTo(end), isNegative);
    expect(end.compareTo(start), isPositive);
  });

  test('leap years include century rules and the extra day', () {
    expect(CalendarDate(2000, 2, 28).daysUntil(CalendarDate(2000, 3, 1)), 2);
    expect(CalendarDate(1900, 2, 28).daysUntil(CalendarDate(1900, 3, 1)), 1);
    expect(CalendarDate(2024, 2, 29).day, 29);
  });

  test('rejects invalid dates instead of rolling them into another month', () {
    for (final (year, month, day) in [
      (0, 1, 1),
      (2023, 0, 1),
      (2023, 13, 1),
      (2023, 1, 0),
      (2023, 4, 31),
      (2023, 2, 29),
      (1900, 2, 29),
      (2024, 2, 30),
      (300000, 1, 1),
    ]) {
      expect(() => CalendarDate(year, month, day), throwsFor('date'));
    }
  });

  test('takes displayed date fields without shifting UTC or local inputs', () {
    final date = CalendarDate(2024, 1, 1);
    for (final value in [
      DateTime(2024, 1, 1, 0, 1),
      DateTime(2024, 1, 1, 23, 59),
      DateTime.utc(2024, 1, 1, 0, 1),
      DateTime.utc(2024, 1, 1, 23, 59),
    ]) {
      final result = CalendarDate.fromDateTime(value);
      expect(result, date);
      expect(result.hashCode, date.hashCode);
      expect(result.compareTo(date), 0);
    }
  });

  test('calendar distance ignores daylight saving changes', () {
    for (final (month, day) in [(3, 10), (11, 3)]) {
      final start = CalendarDate.fromDateTime(DateTime(2024, month, day));
      final end = CalendarDate.fromDateTime(DateTime(2024, month, day + 1));
      expect(start.daysUntil(end), 1);
    }
  });
}
