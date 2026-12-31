import '../validation/trip_validation.dart';

/// A Gregorian calendar day. UTC midnight is only an arithmetic aid and
/// never converted to a device timezone.
final class CalendarDate implements Comparable<CalendarDate> {
  factory CalendarDate(int year, int month, int day) {
    const invalid = TripValidationException('date', 'Invalid calendar date.');
    if (year < 1 || month < 1 || month > 12 || day < 1 || day > 31) {
      throw invalid;
    }

    final DateTime midnight;
    try {
      midnight = DateTime.utc(year, month, day);
    } on ArgumentError {
      throw invalid;
    }
    // DateTime normalizes overflow, including February 29 in a common year.
    if (midnight.year != year ||
        midnight.month != month ||
        midnight.day != day) {
      throw invalid;
    }
    return CalendarDate._(midnight);
  }

  /// Take the displayed year, month and day without converting the instant.
  factory CalendarDate.fromDateTime(DateTime value) =>
      CalendarDate(value.year, value.month, value.day);

  const CalendarDate._(this._midnight);

  final DateTime _midnight;

  int get year => _midnight.year;
  int get month => _midnight.month;
  int get day => _midnight.day;

  int daysUntil(CalendarDate other) =>
      other._midnight.difference(_midnight).inDays;

  @override
  int compareTo(CalendarDate other) => _midnight.compareTo(other._midnight);

  @override
  bool operator ==(Object other) =>
      other is CalendarDate && _midnight == other._midnight;

  @override
  int get hashCode => _midnight.hashCode;
}
