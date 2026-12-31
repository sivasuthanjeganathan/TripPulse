import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/core/database/app_database.dart';
import 'package:trippulse/core/database/storage_converters.dart';
import 'package:trippulse/features/trips/domain/models/calendar_date.dart';
import 'package:trippulse/features/trips/domain/models/trip_preferences.dart';

import 'fixtures.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  test('historical round trip preserves UUID, UTC microseconds and nulls on update', () async {
    await db.into(db.trips).insert(trip());
    final row = await db.select(db.trips).getSingle();
    expect(row.id, tripId);
    expect(row.origin, row.destination);
    expect(row.notes, isNull);
    expect(row.pace, isNull);
    expect(row.budget, isNull);
    expect(row.interests, isEmpty);
    expect(row.createdAt.isUtc, isTrue);
    expect(row.createdAt, created);
    expect(row.updatedAt.isUtc, isTrue);
    expect(row.updatedAt, modified);
    final raw = await db.customSelect('SELECT * FROM trips').getSingle();
    expect(raw.read<int>('created_at'), -1);
    expect(raw.read<int>('updated_at'), modified.microsecondsSinceEpoch);
    expect(raw.read<String>('interests'), '[]');

    final next = modified.add(const Duration(microseconds: 1));
    final update = db.update(db.trips)..where((t) => t.id.equals(tripId));
    expect(
      await update.write(
        TripsCompanion(
          name: const Value('New plan'),
          notes: const Value('Pack light'),
          updatedAt: Value(next),
        ),
      ),
      1,
    );
    final edited = await db.select(db.trips).getSingle();
    expect(edited.name, 'New plan');
    expect(edited.notes, 'Pack light');
    expect(edited.createdAt, created);
    expect(edited.updatedAt, next);
  });

  test(
    'calendar days cover the domain, including leap and DST transition dates',
    () async {
      for (final date in [
        CalendarDate(1, 1, 1),
        CalendarDate(1970, 1, 1),
        CalendarDate(2024, 2, 29),
        CalendarDate(2024, 3, 10),
        CalendarDate(2024, 11, 3),
        CalendarDate(275760, 9, 13),
      ]) {
        await db
            .into(db.trips)
            .insert(
              trip().copyWith(startDate: Value(date), endDate: Value(date)),
            );
        await db
            .into(db.itineraryDays)
            .insert(
              day().copyWith(date: Value(date), dayNumber: const Value(1)),
            );
        final saved = await db.select(db.trips).getSingle();
        expect(saved.startDate, date);
        expect(saved.endDate, date);
        final savedDay = await db.select(db.itineraryDays).getSingle();
        expect(savedDay.date, date);
        expect(
          savedDay.expectedStart,
          CalendarDate(1970, 1, 1).daysUntil(date),
        );
        await db.delete(db.trips).go();
      }
    },
  );

  test(
    'calendar order crosses the four-digit year boundary and breaks ties by ID',
    () async {
      final earlier = CalendarDate(9999, 12, 31);
      final later = CalendarDate(10000, 1, 1);
      await db
          .into(db.trips)
          .insert(
            trip(id: otherTripId)
                .copyWith(startDate: Value(later), endDate: Value(later)),
          );
      await db
          .into(db.trips)
          .insert(
            trip().copyWith(startDate: Value(earlier), endDate: Value(later)),
          );
      final query = db.select(db.trips)
        ..orderBy([
          (t) => OrderingTerm.asc(t.startDate),
          (t) => OrderingTerm.asc(t.id),
        ]);
      expect((await query.get()).map((r) => r.id), [tripId, otherTripId]);
      await db.update(db.trips).write(TripsCompanion(startDate: Value(later)));
      expect((await query.get()).map((r) => r.id), [otherTripId, tripId]);
    },
  );

  test('all scalar enum keys and canonical interest sets round-trip', () async {
    final keys = TravelInterest.values.map((e) => e.storageKey).toList()
      ..sort();
    await db.into(db.trips).insert(trip());
    for (final (index, mode) in TransportMode.values.indexed) {
      final budget = BudgetLevel.values[index % BudgetLevel.values.length];
      final pace = TravelPace.values[index % TravelPace.values.length];
      final interests = index.isEven
          ? TravelInterest.values
          : TravelInterest.values.reversed;
      await db
          .update(db.trips)
          .write(
            TripsCompanion(
              transportMode: Value(mode),
              budget: Value(budget),
              pace: Value(pace),
              interests: Value(interests.toSet()),
            ),
          );
      final raw = await db.customSelect('SELECT * FROM trips').getSingle();
      expect(raw.read<String>('transport_mode'), mode.storageKey);
      expect(raw.read<String>('budget'), budget.storageKey);
      expect(raw.read<String>('pace'), pace.storageKey);
      expect(raw.read<String>('interests'), jsonEncode(keys));
      final row = await db.select(db.trips).getSingle();
      expect(row.transportMode, mode);
      expect(row.budget, budget);
      expect(row.pace, pace);
      expect(row.interests, unorderedEquals(TravelInterest.values));
      expect(row.interests.clear, throwsUnsupportedError);
    }
  });

  test('malformed or unsupported encodings fail explicitly', () async {
    expect(() => transportConverter.fromSql('plane'), throwsFormatException);
    expect(() => budgetConverter.fromSql(''), throwsFormatException);
    expect(() => paceConverter.fromSql('slow'), throwsFormatException);
    expect(
      () => const CalendarDayConverter().fromSql(-719163),
      throwsFormatException,
    );
    await db.into(db.trips).insert(trip());
    for (final encoding in ['bad', '{}', 'null']) {
      await expectLater(
        db.customStatement('UPDATE trips SET interests = ?', [encoding]),
        throwsConstraint,
      );
      expect(
        () => const InterestsConverter().fromSql(encoding),
        throwsFormatException,
      );
    }
    for (final encoding in ['["unknown"]', '[42]', '["food","food"]']) {
      await db.customStatement('UPDATE trips SET interests = ?', [encoding]);
      await expectLater(db.select(db.trips).getSingle(), throwsFormatException);
    }
  });

  test(
    'optional coordinates, associations and schedules stay nullable',
    () async {
      await insertPlan(db);
      await db
          .update(db.tripStops)
          .write(
            const TripStopsCompanion(
              latitude: Value(null),
              longitude: Value(null),
            ),
          );
      final savedStop = await db.select(db.tripStops).getSingle();
      expect(savedStop.latitude, isNull);
      expect(savedStop.longitude, isNull);
      expect(savedStop.notes, isNull);
      await db
          .into(db.itineraryActivities)
          .insert(
            activity(id: otherActivityId, stop: null).copyWith(
              startTime: const Value(null),
              durationMinutes: const Value(null),
              notes: const Value(null),
            ),
          );
      final query = db.select(db.itineraryActivities)
        ..where((a) => a.id.equals(otherActivityId));
      final unscheduled = await query.getSingle();
      expect(unscheduled.startTime, isNull);
      expect(unscheduled.durationMinutes, isNull);
      expect(unscheduled.tripStopId, isNull);
      expect(unscheduled.notes, isNull);
      await db
          .update(db.itineraryActivities)
          .write(const ItineraryActivitiesCompanion(startTime: Value(0)));
      expect((await query.getSingle()).startTime, 0);
    },
  );
}
