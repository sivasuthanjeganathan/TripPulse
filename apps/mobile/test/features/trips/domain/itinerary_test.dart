import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/features/trips/domain/models/calendar_date.dart';
import 'package:trippulse/features/trips/domain/models/itinerary_activity.dart';
import 'package:trippulse/features/trips/domain/models/itinerary_day.dart';
import 'package:trippulse/features/trips/domain/models/trip_stop.dart';

import 'fixtures.dart';

ItineraryDay _day({String id = dayId, String parent = tripId}) => ItineraryDay(
  id: id,
  tripId: parent,
  date: CalendarDate(2023, 12, 31),
  dayNumber: 1,
);

ItineraryActivity _activity({String id = activityId, String parent = dayId}) =>
    ItineraryActivity(
      id: id,
      itineraryDayId: parent,
      title: 'Lunch',
      position: 0,
    );

void main() {
  group('ItineraryDay', () {
    test('numbers follow calendar offsets from one, even with a gap', () {
      final trip = tripFixture();
      final first = _day();
      first.validateFor(trip);
      final last = first.copyWith(dayNumber: 3, date: trip.endDate);
      last.validateFor(trip);
      expect(last.id, first.id);
      expect(last.tripId, first.tripId);
      expect(last, isNot(first));
      expect({first, first.copyWith(), _day()}, hasLength(1));
    });

    test('rejects invalid IDs and non-positive numbering without a parent', () {
      expect(() => _day(id: ''), throwsFor('id'));
      expect(() => _day(parent: '\t'), throwsFor('tripId'));
      for (final number in [0, -1]) {
        expect(
          () => _day().copyWith(dayNumber: number),
          throwsFor('dayNumber'),
        );
      }
    });

    test('rejects another trip and mismatched day numbers in context', () {
      final trip = tripFixture();
      expect(
        () => _day(parent: otherTripId).validateFor(trip),
        throwsFor('tripId'),
      );
      expect(
        () => _day().copyWith(dayNumber: 2).validateFor(trip),
        throwsFor('dayNumber'),
      );
    });

    test('both sides of the parent date range are checked after edits', () {
      final trip = tripFixture();
      final first = _day();
      final last = first.copyWith(dayNumber: 3, date: trip.endDate);
      final shortened = trip.copyWith(
        startDate: CalendarDate(2024, 1, 1),
        endDate: CalendarDate(2024, 1, 1),
      );
      expect(() => first.validateFor(shortened), throwsFor('date'));
      expect(() => last.validateFor(shortened), throwsFor('date'));
      first.copyWith(date: shortened.startDate).validateFor(shortened);
    });
  });

  group('ItineraryActivity', () {
    test('an unscheduled activity can have a duration and no stop', () {
      final activity = _activity().copyWith(durationMinutes: () => 45);
      activity.validateFor(_day());
      expect(activity.startTime, isNull);
      expect(activity.tripStopId, isNull);
      expect(activity.durationMinutes, 45);
      expect({activity, activity.copyWith()}, hasLength(1));
      expect(activity, isNot(_activity()));
    });

    test('both midnight and the last minute are valid wall-clock times', () {
      final midnight = _activity().copyWith(startTime: () => 0);
      final late = midnight.copyWith(
        startTime: () => 1439,
        durationMinutes: () => 30,
      );
      expect(midnight.startTime, 0);
      expect(late.startTime, 1439);
      expect(late, isNot(midnight));
    });

    test('the referenced stop must exist and belong to the same trip', () {
      final day = _day();
      final activity = _activity().copyWith(tripStopId: () => stopId);
      TripStop stop(String id, String parent) =>
          TripStop(id: id, tripId: parent, name: 'Cafe', position: 0);
      activity.validateFor(day, stop: stop(stopId, tripId));
      expect(() => activity.validateFor(day), throwsFor('tripStopId'));
      expect(
        () => activity.validateFor(day, stop: stop(otherTripId, tripId)),
        throwsFor('tripStopId'),
      );
      expect(
        () => activity.validateFor(day, stop: stop(stopId, otherTripId)),
        throwsFor('tripStopId'),
      );
      expect(
        () => _activity().validateFor(_day(id: otherTripId)),
        throwsFor('itineraryDayId'),
      );
    });

    test('unlinking a stop preserves the plan, and all optional data can be cleared', () {
      final scheduled = _activity().copyWith(
        tripStopId: () => stopId,
        startTime: () => 720,
        durationMinutes: () => 60,
        notes: () => 'Book a table',
      );
      final unlinked = scheduled.copyWith(tripStopId: () => null);
      unlinked.validateFor(_day());
      expect(unlinked.id, scheduled.id);
      expect(unlinked.itineraryDayId, dayId);
      expect(unlinked.startTime, 720);
      expect(unlinked.durationMinutes, 60);
      expect(unlinked.notes, 'Book a table');
      expect(scheduled.tripStopId, stopId);
      expect(
        unlinked.copyWith(
          startTime: () => null,
          durationMinutes: () => null,
          notes: () => null,
        ),
        _activity(),
      );
    });

    test('rejects invalid IDs, blank titles and negative positions', () {
      expect(() => _activity(id: ''), throwsFor('id'));
      expect(() => _activity(parent: ' '), throwsFor('itineraryDayId'));
      expect(
        () => _activity().copyWith(tripStopId: () => ''),
        throwsFor('tripStopId'),
      );
      expect(() => _activity().copyWith(title: '\t'), throwsFor('title'));
      expect(() => _activity().copyWith(position: -1), throwsFor('position'));
    });

    test('rejects invalid time and duration without requiring a schedule', () {
      for (final time in [-1, 1440]) {
        expect(
          () => _activity().copyWith(startTime: () => time),
          throwsFor('startTime'),
        );
      }
      for (final duration in [-1, 0]) {
        expect(
          () => _activity().copyWith(durationMinutes: () => duration),
          throwsFor('durationMinutes'),
        );
      }
    });
  });
}
