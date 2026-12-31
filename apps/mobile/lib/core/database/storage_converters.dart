import 'dart:convert';

import 'package:drift/drift.dart';

import '../../features/trips/domain/models/calendar_date.dart';
import '../../features/trips/domain/models/trip_preferences.dart';

/// Integer calendar days since 1970-01-01, independent of local time.
final class CalendarDayConverter extends TypeConverter<CalendarDate, int> {
  const CalendarDayConverter();

  static final _epoch = CalendarDate(1970, 1, 1);

  @override
  int toSql(CalendarDate value) => _epoch.daysUntil(value);

  @override
  CalendarDate fromSql(int fromDb) {
    if (fromDb < -719162 || fromDb > 100000000) {
      throw const FormatException('Calendar day outside the supported range.');
    }
    return CalendarDate.fromDateTime(
      DateTime.fromMillisecondsSinceEpoch(
        fromDb * Duration.millisecondsPerDay,
        isUtc: true,
      ),
    );
  }
}

final class UtcMicrosConverter extends TypeConverter<DateTime, int> {
  const UtcMicrosConverter();

  @override
  int toSql(DateTime value) => value.microsecondsSinceEpoch;

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMicrosecondsSinceEpoch(fromDb, isUtc: true);
}

/// SQLite turns a bound NaN into NULL. Reject it before two NaNs can look
/// like an omitted coordinate pair. SQL checks the range for each axis.
final class CoordinateConverter extends TypeConverter<double, double> {
  const CoordinateConverter();

  static double _check(double value) {
    if (!value.isFinite) {
      throw const FormatException('Expected a finite coordinate.');
    }
    return value;
  }

  @override
  double toSql(double value) => _check(value);

  @override
  double fromSql(double fromDb) => _check(fromDb);
}

final class StorageKeyConverter<T extends Enum>
    extends TypeConverter<T, String> {
  StorageKeyConverter(List<T> values, this._key)
    : _byKey = {for (final value in values) _key(value): value};

  final String Function(T) _key;
  final Map<String, T> _byKey;

  @override
  T fromSql(String fromDb) =>
      _byKey[fromDb] ?? (throw FormatException('Unknown $T storage key.'));

  @override
  String toSql(T value) => _key(value);
}

final transportConverter = StorageKeyConverter(
  TransportMode.values,
  (mode) => mode.storageKey,
);
final budgetConverter = StorageKeyConverter(
  BudgetLevel.values,
  (level) => level.storageKey,
);
final paceConverter = StorageKeyConverter(
  TravelPace.values,
  (pace) => pace.storageKey,
);

final class InterestsConverter
    extends TypeConverter<Set<TravelInterest>, String> {
  const InterestsConverter();

  static final _interest = StorageKeyConverter(
    TravelInterest.values,
    (interest) => interest.storageKey,
  );

  @override
  String toSql(Set<TravelInterest> value) =>
      jsonEncode(value.map(_interest.toSql).toList()..sort());

  @override
  Set<TravelInterest> fromSql(String fromDb) {
    final Object? decoded = jsonDecode(fromDb);
    if (decoded is! List<Object?>) {
      throw const FormatException('Expected an array of interest keys.');
    }
    final interests = <TravelInterest>{};
    for (final key in decoded) {
      if (key is! String || !interests.add(_interest.fromSql(key))) {
        throw const FormatException('Invalid or duplicate travel interest.');
      }
    }
    return Set.unmodifiable(interests);
  }
}
