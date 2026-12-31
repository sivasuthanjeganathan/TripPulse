import '../trip_id.dart';
import '../validation/trip_validation.dart';
import 'calendar_date.dart';
import 'trip.dart';

final class ItineraryDay {
  ItineraryDay({
    required this.id,
    required this.tripId,
    required this.date,
    required this.dayNumber,
  }) {
    requireTripEntityId('id', id);
    requireTripEntityId('tripId', tripId);
    if (dayNumber < 1) {
      throw const TripValidationException(
        'dayNumber',
        'Day numbers start at one.',
      );
    }
  }

  final String id;
  final String tripId;
  final CalendarDate date;
  final int dayNumber;

  /// Check against the current parent before saving. Gaps are allowed.
  void validateFor(Trip trip) {
    if (trip.id != tripId) {
      throw const TripValidationException(
        'tripId',
        'Day belongs to another trip.',
      );
    }
    final offset = trip.startDate.daysUntil(date);
    if (offset < 0 || offset >= trip.durationDays) {
      throw const TripValidationException(
        'date',
        'Day falls outside the trip.',
      );
    }
    if (dayNumber != offset + 1) {
      throw const TripValidationException(
        'dayNumber',
        'Day number does not match the trip date.',
      );
    }
  }

  ItineraryDay copyWith({CalendarDate? date, int? dayNumber}) => ItineraryDay(
    id: id,
    tripId: tripId,
    date: date ?? this.date,
    dayNumber: dayNumber ?? this.dayNumber,
  );

  @override
  bool operator ==(Object other) =>
      other is ItineraryDay &&
      id == other.id &&
      tripId == other.tripId &&
      date == other.date &&
      dayNumber == other.dayNumber;

  @override
  int get hashCode => Object.hash(id, tripId, date, dayNumber);
}
