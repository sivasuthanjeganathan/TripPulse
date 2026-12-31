import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/features/trips/domain/models/trip_stop.dart';

import 'fixtures.dart';

TripStop _stop({
  String id = stopId,
  String parent = tripId,
  double? latitude,
  double? longitude,
}) => TripStop(
  id: id,
  tripId: parent,
  name: 'Rest stop',
  position: 0,
  latitude: latitude,
  longitude: longitude,
  notes: 'Meet here',
);

void main() {
  test('a named stop needs no location provider or coordinates', () {
    final stop = _stop();
    expect(stop.latitude, isNull);
    expect(stop.longitude, isNull);
    expect({stop, _stop(), stop.copyWith()}, hasLength(1));
    expect(stop.copyWith(position: 1), isNot(stop));
    expect(stop.copyWith(name: 'Another stop'), isNot(stop));
    expect(_stop(parent: otherTripId), isNot(stop));
  });

  test('boundary coordinates can be set, preserved and cleared together', () {
    final stop = _stop(latitude: -90, longitude: 180);
    final edited = stop.copyWith(
      coordinates: () => (latitude: 90.0, longitude: -180.0),
    );
    expect(edited, _stop(latitude: 90, longitude: -180));
    expect(edited, isNot(stop));
    final moved = edited.copyWith(position: 2, notes: () => null);
    expect(moved.id, stopId);
    expect(moved.tripId, tripId);
    expect(moved.latitude, 90);
    expect(moved.longitude, -180);
    expect(moved.notes, isNull);
    expect(edited.copyWith(coordinates: () => null), _stop());
  });

  test('neither half of a coordinate pair can be supplied alone', () {
    expect(() => _stop(latitude: 0), throwsFor('coordinates'));
    expect(() => _stop(longitude: 0), throwsFor('coordinates'));
  });

  test('rejects out of range, infinite and NaN values on both axes', () {
    for (final value in [
      double.nan,
      double.infinity,
      double.negativeInfinity,
      -90.01,
      90.01,
    ]) {
      expect(() => _stop(latitude: value, longitude: 0), throwsFor('latitude'));
    }
    for (final value in [
      double.nan,
      double.infinity,
      double.negativeInfinity,
      -180.01,
      180.01,
    ]) {
      expect(
        () => _stop(latitude: 0, longitude: value),
        throwsFor('longitude'),
      );
    }
  });

  test('rejects invalid IDs, blank names and negative positions', () {
    expect(() => _stop(id: ''), throwsFor('id'));
    expect(() => _stop(parent: '  '), throwsFor('tripId'));
    expect(() => _stop().copyWith(name: '  '), throwsFor('name'));
    expect(() => _stop().copyWith(position: -1), throwsFor('position'));
  });
}
