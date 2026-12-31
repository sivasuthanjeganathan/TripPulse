import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/core/database/app_database.dart';
import 'package:trippulse/features/trips/domain/models/calendar_date.dart';
import 'package:trippulse/features/trips/domain/models/trip_preferences.dart';

import '../../features/trips/domain/fixtures.dart';

export '../../features/trips/domain/fixtures.dart'
    show activityId, dayId, otherTripId, stopId, tripId;

const otherDayId = '4677fe32-642a-4222-8d78-c374b9879b59';
const otherStopId = '46e37471-db13-4bbb-b171-eaf6906c0e90';
const otherActivityId = '325a8acf-3142-46a0-a735-e10f9be9ef11';
final firstDate = CalendarDate(2024, 2, 28);
final lastDate = CalendarDate(2024, 3, 1);
final created = DateTime.utc(1969, 12, 31, 23, 59, 59, 999, 999);
final modified = DateTime.utc(2024, 1, 1, 12, 34, 56, 789, 123);

AppDatabase memoryDatabase() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

// SQLITE_CONSTRAINT, including CHECK, UNIQUE, trigger and FK failures.
final throwsConstraint = throwsA(
  isA<SqliteException>().having((error) => error.resultCode, 'resultCode', 19),
);

TripsCompanion trip({String id = tripId}) => TripsCompanion.insert(
  id: id,
  name: 'Hill country',
  origin: 'Kandy',
  destination: 'Kandy',
  startDate: firstDate,
  endDate: lastDate,
  transportMode: TransportMode.train,
  groupSize: 2,
  interests: const {},
  createdAt: created.toLocal(),
  updatedAt: modified.toLocal(),
);

TripStopsCompanion stop({String id = stopId, String parent = tripId}) =>
    TripStopsCompanion.insert(
      id: id,
      tripId: parent,
      name: 'Ella',
      position: 0,
      latitude: const Value(6.87),
      longitude: const Value(81.05),
    );

ItineraryDaysCompanion day({String id = dayId, String parent = tripId}) =>
    ItineraryDaysCompanion.insert(
      id: id,
      tripId: parent,
      date: lastDate,
      dayNumber: 3,
    );

ItineraryActivitiesCompanion activity({
  String id = activityId,
  String parent = dayId,
  String? stop = stopId,
}) => ItineraryActivitiesCompanion.insert(
  id: id,
  itineraryDayId: parent,
  tripStopId: Value(stop),
  title: 'Walk',
  startTime: const Value(1439),
  durationMinutes: const Value(20),
  position: 0,
  notes: const Value('Bring a torch'),
);

Future<void> insertPlan(AppDatabase db, {bool second = false}) async {
  final owner = second ? otherTripId : tripId;
  final stopKey = second ? otherStopId : stopId;
  final dayKey = second ? otherDayId : dayId;
  await db.into(db.trips).insert(trip(id: owner));
  await db.into(db.tripStops).insert(stop(id: stopKey, parent: owner));
  await db.into(db.itineraryDays).insert(day(id: dayKey, parent: owner));
  await db
      .into(db.itineraryActivities)
      .insert(
        activity(
          id: second ? otherActivityId : activityId,
          parent: dayKey,
          stop: stopKey,
        ),
      );
}
