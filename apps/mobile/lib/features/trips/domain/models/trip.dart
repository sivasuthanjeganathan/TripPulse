import '../trip_id.dart';
import '../validation/trip_validation.dart';
import 'calendar_date.dart';
import 'trip_preferences.dart';

final class Trip {
  Trip({
    required this.id,
    required this.name,
    required this.origin,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.transportMode,
    required this.groupSize,
    required this.preferences,
    this.notes,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : createdAt = createdAt.toUtc(),
       updatedAt = updatedAt.toUtc() {
    requireTripEntityId('id', id);
    requireText('name', name);
    requireText('origin', origin);
    requireText('destination', destination);
    if (endDate.compareTo(startDate) < 0) {
      throw const TripValidationException(
        'endDate',
        'Trip ends before it starts.',
      );
    }
    if (groupSize < 1) {
      throw const TripValidationException(
        'groupSize',
        'Include at least one traveller.',
      );
    }
    if (this.updatedAt.isBefore(this.createdAt)) {
      throw const TripValidationException(
        'updatedAt',
        'Update precedes creation.',
      );
    }
  }

  final String id;
  final String name;
  final String origin;
  final String destination;
  final CalendarDate startDate;
  final CalendarDate endDate;
  final TransportMode transportMode;
  final int groupSize;
  final TripPreferences preferences;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get durationDays => startDate.daysUntil(endDate) + 1;

  /// Supply an edit timestamp explicitly. Use `notes: () => null` to clear notes.
  Trip copyWith({
    String? name,
    String? origin,
    String? destination,
    CalendarDate? startDate,
    CalendarDate? endDate,
    TransportMode? transportMode,
    int? groupSize,
    TripPreferences? preferences,
    String? Function()? notes,
    DateTime? updatedAt,
  }) => Trip(
    id: id,
    name: name ?? this.name,
    origin: origin ?? this.origin,
    destination: destination ?? this.destination,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    transportMode: transportMode ?? this.transportMode,
    groupSize: groupSize ?? this.groupSize,
    preferences: preferences ?? this.preferences,
    notes: notes == null ? this.notes : notes(),
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Trip &&
      id == other.id &&
      name == other.name &&
      origin == other.origin &&
      destination == other.destination &&
      startDate == other.startDate &&
      endDate == other.endDate &&
      transportMode == other.transportMode &&
      groupSize == other.groupSize &&
      preferences == other.preferences &&
      notes == other.notes &&
      createdAt == other.createdAt &&
      updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    origin,
    destination,
    startDate,
    endDate,
    transportMode,
    groupSize,
    preferences,
    notes,
    createdAt,
    updatedAt,
  );
}
