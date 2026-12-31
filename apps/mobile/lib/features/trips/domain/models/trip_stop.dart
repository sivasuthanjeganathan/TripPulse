import '../trip_id.dart';
import '../validation/trip_validation.dart';

final class TripStop {
  TripStop({
    required this.id,
    required this.tripId,
    required this.name,
    required this.position,
    this.latitude,
    this.longitude,
    this.notes,
  }) {
    requireTripEntityId('id', id);
    requireTripEntityId('tripId', tripId);
    requireText('name', name);
    requirePosition(position);
    if ((latitude == null) != (longitude == null)) {
      throw const TripValidationException(
        'coordinates',
        'Supply both coordinates or neither.',
      );
    }
    _checkCoordinate('latitude', latitude, 90);
    _checkCoordinate('longitude', longitude, 180);
  }

  final String id;
  final String tripId;
  final String name;
  final int position;
  final double? latitude;
  final double? longitude;
  final String? notes;

  static void _checkCoordinate(String field, double? value, int limit) {
    if (value != null && (!value.isFinite || value.abs() > limit)) {
      throw TripValidationException(
        field,
        'Expected a finite value from -$limit to $limit degrees.',
      );
    }
  }

  /// Replace or clear both coordinates together.
  TripStop copyWith({
    String? name,
    int? position,
    ({double latitude, double longitude})? Function()? coordinates,
    String? Function()? notes,
  }) {
    final point = coordinates?.call();
    return TripStop(
      id: id,
      tripId: tripId,
      name: name ?? this.name,
      position: position ?? this.position,
      latitude: coordinates == null ? latitude : point?.latitude,
      longitude: coordinates == null ? longitude : point?.longitude,
      notes: notes == null ? this.notes : notes(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TripStop &&
      id == other.id &&
      tripId == other.tripId &&
      name == other.name &&
      position == other.position &&
      latitude == other.latitude &&
      longitude == other.longitude &&
      notes == other.notes;

  @override
  int get hashCode =>
      Object.hash(id, tripId, name, position, latitude, longitude, notes);
}
