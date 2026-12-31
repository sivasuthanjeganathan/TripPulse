import '../trip_id.dart';
import '../validation/trip_validation.dart';
import 'itinerary_day.dart';
import 'trip_stop.dart';

final class ItineraryActivity {
  ItineraryActivity({
    required this.id,
    required this.itineraryDayId,
    this.tripStopId,
    required this.title,
    this.startTime,
    this.durationMinutes,
    required this.position,
    this.notes,
  }) {
    requireTripEntityId('id', id);
    requireTripEntityId('itineraryDayId', itineraryDayId);
    if (tripStopId case final stopId?) {
      requireTripEntityId('tripStopId', stopId);
    }
    requireText('title', title);
    requirePosition(position);
    if (startTime case final minutes?
        when minutes < 0 || minutes >= Duration.minutesPerDay) {
      throw const TripValidationException(
        'startTime',
        'Expected minutes from 0 to 1439.',
      );
    }
    if (durationMinutes case final duration? when duration <= 0) {
      throw const TripValidationException(
        'durationMinutes',
        'Duration must be positive.',
      );
    }
  }

  final String id;
  final String itineraryDayId;
  final String? tripStopId;
  final String title;

  /// Minutes since local midnight on the itinerary date, or null if unscheduled.
  final int? startTime;
  final int? durationMinutes;
  final int position;
  final String? notes;

  /// Supply the referenced stop whenever the activity has a stop ID.
  void validateFor(ItineraryDay day, {TripStop? stop}) {
    if (day.id != itineraryDayId) {
      throw const TripValidationException(
        'itineraryDayId',
        'Activity belongs to another day.',
      );
    }
    if (stop?.id != tripStopId || (stop != null && stop.tripId != day.tripId)) {
      throw const TripValidationException(
        'tripStopId',
        'Expected the referenced stop in the same trip.',
      );
    }
  }

  /// Omit an optional field to preserve it or return null to clear it.
  ItineraryActivity copyWith({
    String? title,
    int? position,
    String? Function()? tripStopId,
    int? Function()? startTime,
    int? Function()? durationMinutes,
    String? Function()? notes,
  }) => ItineraryActivity(
    id: id,
    itineraryDayId: itineraryDayId,
    tripStopId: tripStopId == null ? this.tripStopId : tripStopId(),
    title: title ?? this.title,
    startTime: startTime == null ? this.startTime : startTime(),
    durationMinutes: durationMinutes == null
        ? this.durationMinutes
        : durationMinutes(),
    position: position ?? this.position,
    notes: notes == null ? this.notes : notes(),
  );

  @override
  bool operator ==(Object other) =>
      other is ItineraryActivity &&
      id == other.id &&
      itineraryDayId == other.itineraryDayId &&
      tripStopId == other.tripStopId &&
      title == other.title &&
      startTime == other.startTime &&
      durationMinutes == other.durationMinutes &&
      position == other.position &&
      notes == other.notes;

  @override
  int get hashCode => Object.hash(
    id,
    itineraryDayId,
    tripStopId,
    title,
    startTime,
    durationMinutes,
    position,
    notes,
  );
}
