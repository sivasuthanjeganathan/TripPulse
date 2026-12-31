import 'dart:io';

import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/core/database/app_database.dart';
import 'package:trippulse/core/database/database_connection.dart';

import 'fixtures.dart';

Future<int> pragma(AppDatabase db, String name) async =>
    (await db.customSelect('PRAGMA $name').getSingle()).read<int>(name);

Future<void> checkConnection(AppDatabase db) async {
  expect(db.schemaVersion, 1);
  expect(await pragma(db, 'user_version'), 1);
  expect(await pragma(db, 'foreign_keys'), 1);
  expect(await pragma(db, 'temp_store'), 2);
  expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  final check = await db.customSelect('PRAGMA integrity_check').getSingle();
  expect(check.read<String>('integrity_check'), 'ok');
}

Future<Directory> temporaryDirectory() async {
  final dir = await Directory.systemTemp.createTemp('trippulse db ');
  addTearDown(() => dir.delete(recursive: true));
  return dir;
}

void main() {
  test('version 1 starts with four empty strict tables', () async {
    final db = memoryDatabase();
    await checkConnection(db);
    final tables = await db
        .customSelect(
          "SELECT name, strict FROM pragma_table_list WHERE schema = 'main' AND name NOT GLOB 'sqlite_*'",
        )
        .get();
    expect(
      tables.map((t) => t.read<String>('name')),
      unorderedEquals([
        'trips',
        'trip_stops',
        'itinerary_days',
        'itinerary_activities',
      ]),
    );
    for (final table in tables) {
      expect(table.read<int>('strict'), 1);
      final name = table.read<String>('name');
      expect(await db.customSelect('SELECT * FROM $name').get(), isEmpty);
    }
  });

  test('index columns include ordering, uniqueness and stop lookups', () async {
    final db = memoryDatabase();
    final indexes = await db.customSelect('''
      SELECT m.name, i."unique" AS is_unique, i.partial,
        (SELECT group_concat(name, ',') FROM pragma_index_info(i.name)) AS columns
      FROM sqlite_master m, pragma_index_list(m.name) i
      WHERE m.type = 'table' AND i.origin != 'pk'
    ''').get();
    expect(
      indexes.map(
        (row) => (
          row.read<String>('name'),
          row.read<String>('columns'),
          row.read<int>('is_unique'),
          row.read<int>('partial'),
        ),
      ),
      unorderedEquals([
        ('trips', 'start_date,id', 1, 0),
        ('trip_stops', 'trip_id,position,id', 0, 0),
        ('itinerary_days', 'trip_id,date', 1, 0),
        ('itinerary_days', 'trip_id,day_number', 1, 0),
        ('itinerary_activities', 'itinerary_day_id,position,id', 0, 0),
        ('itinerary_activities', 'trip_stop_id', 0, 1),
      ]),
    );
  });

  test(
    'lazy background connection persists a linked plan across close and reopen',
    () async {
      final dir = await temporaryDirectory();
      var lookups = 0;
      AppDatabase open() => openAppDatabase(
        documentsDirectory: () async {
          lookups++;
          return dir;
        },
      );

      final first = open();
      try {
        expect(lookups, 0);
        await checkConnection(first);
        await first.transaction(() => insertPlan(first));
        expect(lookups, 1);
      } finally {
        await first.close();
      }
      final file = File.fromUri(dir.uri.resolve('trippulse.sqlite'));
      expect(await file.length(), greaterThan(0));

      final db = open();
      addTearDown(db.close);
      await checkConnection(db);
      expect(lookups, 2);
      final savedTrip = await db.select(db.trips).getSingle();
      expect(savedTrip.id, tripId);
      expect(savedTrip.name, 'Hill country');
      expect(savedTrip.createdAt, created);
      expect(savedTrip.updatedAt, modified);
      final savedStop = await db.select(db.tripStops).getSingle();
      expect(savedStop.id, stopId);
      expect(savedStop.tripId, tripId);
      expect(savedStop.longitude, 81.05);
      expect(savedStop.latitude, 6.87);
      final savedDay = await db.select(db.itineraryDays).getSingle();
      expect(savedDay.id, dayId);
      expect(savedDay.tripId, tripId);
      expect(savedDay.date, lastDate);
      expect(savedDay.dayNumber, 3);
      final savedActivity = await db.select(db.itineraryActivities).getSingle();
      expect(savedActivity.id, activityId);
      expect(savedActivity.itineraryDayId, dayId);
      expect(savedActivity.tripStopId, stopId);
      expect(savedActivity.startTime, 1439);
      expect(savedActivity.durationMinutes, 20);
      expect(savedActivity.notes, 'Bring a torch');
      await expectLater(
        db
            .into(db.tripStops)
            .insert(stop(id: otherStopId, parent: otherTripId)),
        throwsA(
          isA<DriftRemoteException>().having(
            (error) => error.remoteCause.toString(),
            'cause',
            contains('FOREIGN KEY constraint failed'),
          ),
        ),
      );
    },
  );

  for (final version in [0, 2]) {
    test(
      'refuses nonempty version $version without resetting data or version',
      () async {
        final dir = await temporaryDirectory();
        final file = File.fromUri(dir.uri.resolve('trippulse.sqlite'));
        final original = AppDatabase(NativeDatabase(file));
        try {
          await insertPlan(original);
          await original.customStatement('PRAGMA user_version = $version');
        } finally {
          await original.close();
        }

        final incompatible = AppDatabase(NativeDatabase(file));
        try {
          await expectLater(
            incompatible.select(incompatible.trips).get(),
            version == 0 ? throwsStateError : throwsUnsupportedError,
          );
        } finally {
          await incompatible.close();
        }

        // Inspect the original file without running Drift's migrations.
        final check = AppDatabase(
          NativeDatabase(file, enableMigrations: false),
        );
        addTearDown(check.close);
        expect(await pragma(check, 'user_version'), version);
        expect((await check.select(check.trips).getSingle()).id, tripId);
        expect(
          (await check.select(check.itineraryActivities).getSingle())
              .tripStopId,
          stopId,
        );
      },
    );
  }
}
