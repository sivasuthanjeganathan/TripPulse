import 'package:uuid/uuid.dart';

import 'validation/trip_validation.dart';

/// Call once per new trip, stop, day or activity. Pass the resulting ID to the
/// model. Callers can substitute a deterministic function in tests.
String newTripEntityId() => const Uuid().v4();

void requireTripEntityId(String field, String value) {
  // Compare IDs as strings throughout the domain, using one canonical form.
  if (!Uuid.isValidUUID(fromString: value) ||
      value[14] != '4' ||
      value != value.toLowerCase()) {
    throw TripValidationException(field, 'Expected a lowercase UUID v4.');
  }
}
