import 'package:flutter_test/flutter_test.dart';
import 'package:trippulse/features/trips/domain/models/calendar_date.dart';
import 'package:trippulse/features/trips/domain/models/trip.dart';
import 'package:trippulse/features/trips/domain/models/trip_preferences.dart';
import 'package:trippulse/features/trips/domain/validation/trip_validation.dart';

const tripId = 'cfc1680b-1af5-4384-b251-c334c4a7f43f';
const otherTripId = 'b6636886-74fd-4c8f-8b68-389cc47426ea';
const stopId = 'c2135501-5a48-4104-8099-b47a469d5780';
const dayId = '8423a9bb-a879-42ca-a9b6-2cc35826689a';
const activityId = '57c16be3-d654-433f-aca6-07525f42b370';

Trip tripFixture({String id = tripId}) => Trip(
  id: id,
  name: 'New year break',
  origin: 'Galle',
  destination: 'Matara',
  startDate: CalendarDate(2023, 12, 31),
  endDate: CalendarDate(2024, 1, 2),
  transportMode: TransportMode.train,
  groupSize: 2,
  preferences: TripPreferences(interests: {TravelInterest.food}),
  notes: 'Pack light',
  createdAt: DateTime.utc(2023, 11, 1).toLocal(),
  updatedAt: DateTime.utc(2023, 11, 2).toLocal(),
);

Matcher throwsFor(String field) => throwsA(
  isA<TripValidationException>()
      .having((error) => error.field, 'field', field)
      .having((error) => error.message, 'message', isNotEmpty),
);
