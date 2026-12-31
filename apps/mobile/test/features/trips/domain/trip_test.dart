import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/features/trips/domain/models/calendar_date.dart';
import 'package:trippulse/features/trips/domain/models/trip_preferences.dart';
import 'package:trippulse/features/trips/domain/trip_id.dart';

import 'fixtures.dart';

void main() {
  test('historical trips count both ends across New Year', () {
    final trip = tripFixture();
    expect(trip.durationDays, 3);
    expect(trip.createdAt.isUtc, isTrue);
    expect(trip.updatedAt.isUtc, isTrue);
    expect(trip.createdAt, DateTime.utc(2023, 11, 1));
    expect(trip.updatedAt, DateTime.utc(2023, 11, 2));
  });

  test('same-day round trips and a single traveller are valid', () {
    final trip = tripFixture();
    final dayTrip = trip.copyWith(
      destination: trip.origin,
      endDate: trip.startDate,
      groupSize: 1,
      updatedAt: trip.createdAt,
    );
    expect(dayTrip.durationDays, 1);
    expect(dayTrip.origin, dayTrip.destination);
  });

  test('keeps leap day in inclusive duration with no prototype size caps', () {
    final trip = tripFixture().copyWith(
      startDate: CalendarDate(2024, 2, 28),
      endDate: CalendarDate(2024, 3, 1),
      groupSize: 51,
      name: 'A' * 100,
    );
    expect(trip.durationDays, 3);
  });

  test('rejects blank trip name and endpoints independently', () {
    final trip = tripFixture();
    for (final blank in ['', '  \t\n']) {
      expect(() => trip.copyWith(name: blank), throwsFor('name'));
      expect(() => trip.copyWith(origin: blank), throwsFor('origin'));
      expect(() => trip.copyWith(destination: blank), throwsFor('destination'));
    }
  });

  test('rejects reversed travel dates and non-positive group sizes', () {
    final trip = tripFixture();
    expect(
      () => trip.copyWith(endDate: CalendarDate(2023, 12, 30)),
      throwsFor('endDate'),
    );
    for (final size in [0, -1]) {
      expect(() => trip.copyWith(groupSize: size), throwsFor('groupSize'));
    }
  });

  test(
    'compares audit timestamps as instants, including subsecond changes',
    () {
      final trip = tripFixture();
      final before = trip.createdAt.subtract(const Duration(microseconds: 1));
      expect(
        () => trip.copyWith(updatedAt: before.toLocal()),
        throwsFor('updatedAt'),
      );
    },
  );

  test('new IDs are canonical UUID v4 and reconstruction preserves them', () {
    final id = newTripEntityId();
    expect(newTripEntityId(), isNot(id));
    expect(
      id,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(tripFixture(id: id).id, id);
    expect(tripFixture(id: id).copyWith(name: 'Changed').id, id);
  });

  test('rejects missing, malformed and non-v4 identifiers', () {
    for (final id in [
      '',
      '  ',
      '123',
      tripId.toUpperCase(),
      'cfc1680b-1af5-1384-b251-c334c4a7f43f',
      'cfc1680b-1af5-4384-7251-c334c4a7f43f',
    ]) {
      expect(() => tripFixture(id: id), throwsFor('id'));
    }
  });

  test(
    'deterministic reconstruction has value equality including preferences',
    () {
      final trip = tripFixture();
      expect({trip, tripFixture(), trip.copyWith()}, hasLength(1));
      expect(tripFixture(id: otherTripId), isNot(trip));
      expect(trip.copyWith(preferences: TripPreferences()), isNot(trip));
      expect(trip.copyWith(transportMode: TransportMode.bus), isNot(trip));
      expect(trip.copyWith(updatedAt: trip.createdAt), isNot(trip));
    },
  );

  test(
    'editing a trip keeps its identity and creation time, and can clear notes',
    () {
      final trip = tripFixture();
      final later = DateTime.utc(2023, 11, 3);
      final edited = trip.copyWith(name: 'Weekend', updatedAt: later.toLocal());
      expect(edited.id, tripId);
      expect(edited.createdAt, trip.createdAt);
      expect(edited.updatedAt, later);
      expect(edited.updatedAt.isUtc, isTrue);
      expect(edited.notes, trip.notes);
      expect(edited.copyWith(notes: () => null).notes, isNull);
      expect(edited.copyWith(notes: () => 'New').notes, 'New');
      expect(trip.notes, 'Pack light');
    },
  );

  test('interests are immutable and equality ignores selection order', () {
    final selection = {TravelInterest.beaches, TravelInterest.food};
    final first = TripPreferences(interests: selection);
    final second = TripPreferences(
      interests: selection.toList().reversed.toSet(),
    );
    selection.clear();
    expect(first.interests, hasLength(2));
    expect(() => first.interests.clear(), throwsUnsupportedError);
    expect(first, second);
    expect(first.hashCode, second.hashCode);
    expect(
      first.copyWith(interests: {TravelInterest.hiking, TravelInterest.food}),
      isNot(first),
    );
  });

  test('budget and pace can be independently selected and cleared', () {
    final choices = TripPreferences(
      budget: BudgetLevel.low,
      pace: TravelPace.packed,
    );
    expect(
      choices.copyWith(budget: () => null),
      TripPreferences(pace: TravelPace.packed),
    );
    expect(
      choices.copyWith(pace: () => null),
      TripPreferences(budget: BudgetLevel.low),
    );
    expect(
      choices.copyWith(interests: {TravelInterest.nature}),
      isNot(choices),
    );
  });

  test('storage keys remain attached to the same choices in any order', () {
    expect(
      {for (final mode in TransportMode.values) mode: mode.storageKey},
      {
        TransportMode.car: 'car',
        TransportMode.van: 'van',
        TransportMode.bus: 'bus',
        TransportMode.train: 'train',
        TransportMode.motorcycle: 'motorcycle',
      },
    );
    expect(
      {for (final budget in BudgetLevel.values) budget: budget.storageKey},
      {
        BudgetLevel.low: 'low',
        BudgetLevel.medium: 'medium',
        BudgetLevel.premium: 'premium',
      },
    );
    expect(
      {for (final pace in TravelPace.values) pace: pace.storageKey},
      {
        TravelPace.relaxed: 'relaxed',
        TravelPace.balanced: 'balanced',
        TravelPace.packed: 'packed',
      },
    );
    expect(
      {for (final item in TravelInterest.values) item: item.storageKey},
      {
        TravelInterest.beaches: 'beaches',
        TravelInterest.temples: 'temples',
        TravelInterest.heritage: 'heritage',
        TravelInterest.nature: 'nature',
        TravelInterest.wildlife: 'wildlife',
        TravelInterest.waterfalls: 'waterfalls',
        TravelInterest.hiking: 'hiking',
        TravelInterest.food: 'food',
        TravelInterest.viewpoints: 'viewpoints',
        TravelInterest.adventure: 'adventure',
        TravelInterest.familyFriendly: 'family_friendly',
        TravelInterest.budgetFriendly: 'budget_friendly',
      },
    );
  });
}
