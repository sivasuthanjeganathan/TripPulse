import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/core/database/app_database.dart';
import 'package:trippulse/features/trips/domain/models/calendar_date.dart';

import 'fixtures.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  group('linked plans', () {
    setUp(() async {
      await insertPlan(db);
      await insertPlan(db, second: true);
    });

    Future<void> checkOtherPlan() async {
      final other = await (db.select(
        db.trips,
      )..where((t) => t.id.equals(otherTripId))).getSingle();
      expect(other.name, 'Hill country');
      final stop = await (db.select(
        db.tripStops,
      )..where((s) => s.tripId.equals(otherTripId))).getSingle();
      expect(stop.id, otherStopId);
      final day = await (db.select(
        db.itineraryDays,
      )..where((d) => d.tripId.equals(otherTripId))).getSingle();
      expect(day.id, otherDayId);
      final activity = await (db.select(
        db.itineraryActivities,
      )..where((a) => a.itineraryDayId.equals(otherDayId))).getSingle();
      expect(activity.id, otherActivityId);
      expect(activity.tripStopId, otherStopId);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    }

    test(
      'trip deletion removes its stops, days and linked activities together',
      () async {
        await (db.delete(db.trips)..where((t) => t.id.equals(tripId))).go();
        expect((await db.select(db.trips).getSingle()).id, otherTripId);
        expect((await db.select(db.tripStops).getSingle()).id, otherStopId);
        expect((await db.select(db.itineraryDays).getSingle()).id, otherDayId);
        expect(
          (await db.select(db.itineraryActivities).getSingle()).id,
          otherActivityId,
        );
        await checkOtherPlan();
      },
    );

    test('deleting a day cascades to activities and preserves stops', () async {
      await (db.delete(
        db.itineraryDays,
      )..where((d) => d.id.equals(dayId))).go();
      expect((await db.select(db.itineraryDays).getSingle()).id, otherDayId);
      expect(
        (await db.select(db.itineraryActivities).getSingle()).id,
        otherActivityId,
      );
      expect(await db.select(db.tripStops).get(), hasLength(2));
      expect(await db.select(db.trips).get(), hasLength(2));
      await checkOtherPlan();
    });

    test(
      'stop deletion clears only its association and retains the activity',
      () async {
        final query = db.select(db.itineraryActivities)
          ..where((a) => a.id.equals(activityId));
        final before = await query.getSingle();
        await (db.delete(db.tripStops)..where((s) => s.id.equals(stopId))).go();
        expect((await db.select(db.tripStops).getSingle()).id, otherStopId);
        expect(
          await query.getSingle(),
          before.copyWith(tripStopId: const Value(null)),
        );
        await checkOtherPlan();
      },
    );
  });

  test(
    'a constraint error rolls back a complete set of related inserts',
    () async {
      await expectLater(
        db.transaction(() async {
          await insertPlan(db);
          await db
              .into(db.itineraryActivities)
              .insert(activity(id: otherActivityId, stop: otherStopId));
        }),
        throwsConstraint,
      );
      expect(await db.select(db.trips).get(), isEmpty);
      expect(await db.select(db.tripStops).get(), isEmpty);
      expect(await db.select(db.itineraryDays).get(), isEmpty);
      expect(await db.select(db.itineraryActivities).get(), isEmpty);
    },
  );

  test('trip edits cannot exclude a planned day at either end', () async {
    await insertPlan(db);
    await db
        .into(db.itineraryDays)
        .insert(
          day(id: otherDayId)
              .copyWith(date: Value(firstDate), dayNumber: const Value(1)),
        );
    for (final change in [
      'start_date = start_date + 1',
      'end_date = end_date - 1',
    ]) {
      await expectLater(
        db.customStatement('UPDATE trips SET $change'),
        throwsConstraint,
      );
    }
    final saved = await db.select(db.trips).getSingle();
    expect(saved.startDate, firstDate);
    expect(saved.endDate, lastDate);
    expect(await db.select(db.itineraryDays).get(), hasLength(2));
  });

  test(
    'moving the start without adjusting day numbers fails even at commit',
    () async {
      await insertPlan(db);
      const move = 'UPDATE trips SET start_date = start_date - 1';
      await expectLater(db.customStatement(move), throwsConstraint);
      await expectLater(
        db.transaction(() async {
          await db.customStatement(move);
          await db.delete(db.tripStops).go();
          expect(
            (await db.select(db.itineraryActivities).getSingle()).tripStopId,
            isNull,
          );
        }),
        throwsConstraint,
      );
      expect((await db.select(db.trips).getSingle()).startDate, firstDate);
      expect((await db.select(db.itineraryDays).getSingle()).dayNumber, 3);
      expect(
        (await db.select(db.itineraryActivities).getSingle()).tripStopId,
        stopId,
      );
      expect((await db.select(db.tripStops).getSingle()).id, stopId);
    },
  );

  test(
    'coordinated start changes preserve adjacent dates, IDs and activities',
    () async {
      final leapDay = CalendarDate(2024, 2, 29);
      await db.transaction(() async {
        await insertPlan(db);
        await db
            .into(db.itineraryDays)
            .insert(
              day(id: otherDayId)
                  .copyWith(date: Value(leapDay), dayNumber: const Value(2)),
            );
      });
      final original = await db.select(db.itineraryActivities).getSingle();
      // Increment higher numbers first so the immediate UNIQUE check never collides.
      await db.transaction(() async {
        await db.customStatement(
          'UPDATE trips SET start_date = start_date - 1',
        );
        await db.customStatement(
          'UPDATE itinerary_days SET day_number = 4 WHERE id = ?',
          [dayId],
        );
        await db.customStatement(
          'UPDATE itinerary_days SET day_number = 3 WHERE id = ?',
          [otherDayId],
        );
      });
      expect(
        (await db.select(db.trips).getSingle()).startDate,
        CalendarDate(2024, 2, 27),
      );
      expect(
        (await db.select(db.itineraryDays).get()).map((d) => d.dayNumber),
        unorderedEquals([3, 4]),
      );
      // Decrement in the opposite order.
      await db.transaction(() async {
        await db.customStatement(
          'UPDATE trips SET start_date = start_date + 1',
        );
        await db.customStatement(
          'UPDATE itinerary_days SET day_number = 2 WHERE id = ?',
          [otherDayId],
        );
        await db.customStatement(
          'UPDATE itinerary_days SET day_number = 3 WHERE id = ?',
          [dayId],
        );
      });
      final days = await db.select(db.itineraryDays).get();
      expect(
        days.map((d) => (d.id, d.date, d.dayNumber)),
        unorderedEquals([(otherDayId, leapDay, 2), (dayId, lastDate, 3)]),
      );
      expect(await db.select(db.itineraryActivities).getSingle(), original);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    },
  );
}
