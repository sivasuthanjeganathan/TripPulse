import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/core/database/app_database.dart';
import 'package:trippulse/features/trips/domain/models/calendar_date.dart';

import 'fixtures.dart';

void main() {
  late AppDatabase db;
  setUp(() async {
    db = memoryDatabase();
    await insertPlan(db);
  });

  // Raw statements bypass domain validation, converters and companion checks.
  Future<void> rejectValues(
    String table,
    String column,
    List<Object?> values,
  ) async {
    for (final value in values) {
      await expectLater(
        db.customStatement('UPDATE $table SET $column = ?', [value]),
        throwsConstraint,
        reason: '$table.$column accepted $value',
      );
    }
  }

  test('every primary key rejects duplicates', () async {
    await expectLater(db.into(db.trips).insert(trip()), throwsConstraint);
    await expectLater(db.into(db.tripStops).insert(stop()), throwsConstraint);
    await expectLater(
      db.into(db.itineraryDays).insert(day()),
      throwsConstraint,
    );
    await expectLater(
      db.into(db.itineraryActivities).insert(activity()),
      throwsConstraint,
    );
  });

  test('IDs must be non-null canonical lowercase UUID v4 strings', () async {
    for (final invalid in [
      null,
      '',
      tripId.toUpperCase(),
      tripId.replaceFirst('-4', '-5'),
      tripId.replaceFirst('-b', '-c'),
      'g${tripId.substring(1)}',
      '-${tripId.substring(1)}',
      '$tripId\u0000extra',
    ]) {
      await expectLater(
        db.customStatement(
          'INSERT INTO trip_stops (id, trip_id, name, position) VALUES (?, ?, ?, 0)',
          [invalid, tripId, 'Ella'],
        ),
        throwsConstraint,
        reason: 'Invalid ID $invalid',
      );
    }
  });

  test(
    'required text rejects null, empty and whitespace-only values',
    () async {
      for (final (table, column) in [
        ('trips', 'name'),
        ('trips', 'origin'),
        ('trips', 'destination'),
        ('trip_stops', 'name'),
        ('itinerary_activities', 'title'),
      ]) {
        await rejectValues(table, column, [
          null,
          '',
          ' \t\n\r',
          '\u00a0\u2003\u3000\ufeff',
        ]);
      }
    },
  );

  test(
    'trip bounds, positive group size and scalar enum keys are checked',
    () async {
      // No child range trigger can mask a broken trip CHECK.
      await db.delete(db.itineraryDays).go();
      await rejectValues('trips', 'start_date', [-719163, 100000001]);
      await rejectValues('trips', 'end_date', [0, 100000001]);
      await rejectValues('trips', 'group_size', [0, -1, 1.5]);
      await rejectValues('trips', 'updated_at', [-2, 8640000000000000001]);
      await rejectValues('trips', 'transport_mode', ['Train', 'fly', 0]);
      await rejectValues('trips', 'budget', ['high']);
      await rejectValues('trips', 'pace', ['fast']);
    },
  );

  test('non-finite typed writes cannot silently clear coordinates', () async {
    final original = await db.select(db.tripStops).getSingle();
    for (final value in [
      double.nan,
      double.infinity,
      double.negativeInfinity,
    ]) {
      await expectLater(
        () => db
            .update(db.tripStops)
            .write(
              TripStopsCompanion(
                latitude: Value(value),
                longitude: Value(value),
              ),
            ),
        throwsFormatException,
      );
    }
    expect(await db.select(db.tripStops).getSingle(), original);
  });

  test(
    'coordinates are paired and bounded, including the poles and date line',
    () async {
      await rejectValues('trip_stops', 'latitude', [
        null,
        90.01,
        -90.01,
        double.infinity,
        double.nan,
      ]);
      await rejectValues('trip_stops', 'longitude', [
        null,
        180.01,
        -180.01,
        double.negativeInfinity,
        double.nan,
      ]);
      for (final sign in [1, -1]) {
        await db.customStatement(
          'UPDATE trip_stops SET latitude = ?, longitude = ?',
          [90 * sign, 180 * sign],
        );
      }
    },
  );

  test(
    'positions, minute-of-day and duration bounds apply without uniqueness',
    () async {
      await rejectValues('trip_stops', 'position', [-1]);
      await rejectValues('itinerary_activities', 'position', [-1]);
      await rejectValues('itinerary_activities', 'start_time', [-1, 1440]);
      await rejectValues('itinerary_activities', 'duration_minutes', [0, -1]);
      await db.into(db.tripStops).insert(stop(id: otherStopId));
      await db
          .into(db.itineraryActivities)
          .insert(activity(id: otherActivityId));
      for (final table in ['trip_stops', 'itinerary_activities']) {
        final siblings = await db
            .customSelect('SELECT position FROM $table ORDER BY position, id')
            .get();
        expect(siblings.map((row) => row.read<int>('position')), [0, 0]);
      }
    },
  );

  test('orphans and nonexistent optional references fail', () async {
    await expectLater(
      db.into(db.tripStops).insert(stop(id: otherStopId, parent: otherTripId)),
      throwsConstraint,
    );
    await expectLater(
      db
          .into(db.itineraryDays)
          .insert(day(id: otherDayId, parent: otherTripId)),
      throwsConstraint,
    );
    await expectLater(
      db
          .into(db.itineraryActivities)
          .insert(
            activity(id: otherActivityId, parent: otherDayId, stop: null),
          ),
      throwsConstraint,
    );
    await rejectValues('itinerary_activities', 'trip_stop_id', [otherStopId]);
  });

  test(
    'activities reject a different trip’s stop on insert and update',
    () async {
      await insertPlan(db, second: true);
      await expectLater(
        db
            .into(db.itineraryActivities)
            .insert(activity(id: otherTripId, stop: otherStopId)),
        throwsConstraint,
      );
      await expectLater(
        db.customStatement(
          'UPDATE itinerary_activities SET trip_stop_id = ? WHERE id = ?',
          [otherStopId, activityId],
        ),
        throwsConstraint,
      );
      expect((await db.select(db.itineraryActivities).get()).length, 2);
    },
  );

  test('updates cannot replace IDs, creation time or owning parents', () async {
    for (final table in [
      'trips',
      'trip_stops',
      'itinerary_days',
      'itinerary_activities',
    ]) {
      await rejectValues(table, 'id', [otherTripId]);
    }
    await rejectValues('trips', 'created_at', [0]);
    await db.into(db.trips).insert(trip(id: otherTripId));
    await rejectValues('trip_stops', 'trip_id', [otherTripId]);
    await rejectValues('itinerary_days', 'trip_id', [otherTripId]);
    await db
        .into(db.itineraryDays)
        .insert(day(id: otherDayId, parent: otherTripId));
    await db.customStatement(
      'UPDATE itinerary_activities SET trip_stop_id = NULL',
    );
    await rejectValues('itinerary_activities', 'itinerary_day_id', [
      otherDayId,
    ]);
  });

  test('per-trip date and day-number uniqueness apply immediately', () async {
    final duplicate = throwsA(
      isA<SqliteException>().having(
        (error) => error.extendedResultCode,
        'SQLITE_CONSTRAINT_UNIQUE',
        2067,
      ),
    );
    await expectLater(
      db
          .into(db.itineraryDays)
          .insert(day(id: otherDayId).copyWith(dayNumber: const Value(2))),
      duplicate,
    );
    await expectLater(
      db
          .into(db.itineraryDays)
          .insert(day(id: otherDayId).copyWith(date: Value(firstDate))),
      duplicate,
    );
  });

  test(
    'day insert and update check parent range and one-based offset with gaps',
    () async {
      await rejectValues('itinerary_days', 'day_number', [-1, 0, 1, 2, 4]);
      await rejectValues('itinerary_days', 'date', [-719163, 100000001, 0]);
      final tomorrow = CalendarDate(2024, 3, 2);
      await expectLater(
        db
            .into(db.itineraryDays)
            .insert(
              day(id: otherDayId)
                  .copyWith(date: Value(tomorrow), dayNumber: const Value(4)),
            ),
        throwsConstraint,
      );
      await expectLater(
        db.customStatement(
          'UPDATE itinerary_days SET date = date + 1, day_number = 4',
        ),
        throwsConstraint,
      );
      await expectLater(
        db
            .into(db.itineraryDays)
            .insert(
              day(id: otherDayId)
                  .copyWith(date: Value(firstDate), dayNumber: const Value(2)),
            ),
        throwsConstraint,
      );
      await db
          .into(db.itineraryDays)
          .insert(
            day(id: otherDayId)
                .copyWith(date: Value(firstDate), dayNumber: const Value(1)),
          );
      final rows = await db
          .customSelect('SELECT day_number FROM itinerary_days ORDER BY date')
          .get();
      expect(rows.map((r) => r.read<int>('day_number')), [1, 3]);
    },
  );
}
