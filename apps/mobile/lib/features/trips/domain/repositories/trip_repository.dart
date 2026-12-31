import '../models/itinerary_activity.dart';
import '../models/itinerary_day.dart';
import '../models/trip.dart';
import '../models/trip_stop.dart';

/// Failed futures and stream errors expose these reasons instead of store types.
enum TripRepositoryFailure implements Exception {
  /// Missing target, parent or referenced stop.
  notFound,

  /// Create or add attempted to reuse an existing ID.
  alreadyExists,

  /// Ownership, calendar, uniqueness or ordering constraints would be broken.
  conflict,

  /// The underlying store could not complete the operation.
  storage,
}

/// One consistency boundary for a trip and its children.
///
/// Collection reads return ordered snapshots, empty for an existing parent
/// without children. A missing parent or write target fails with
/// [TripRepositoryFailure.notFound]. Only single-trip reads return null.
/// Watches emit the current snapshot first, then committed changes.
///
/// All writes are atomic. Create/add only insert. Updates only replace existing
/// records with the same ID, parent and creation time where applicable.
/// Check references and contextual validation against current data in the
/// same transaction. Failures leave all records unchanged.
///
/// Stops and activities are ordered by position then ID within their parent.
/// Add inserts at 0 through the current count. Insertions and removals shift
/// siblings to keep positions dense. Updates preserve position. Reorders must
/// supply every current sibling ID exactly once and assign positions from zero
/// in list order. Reject duplicates, missing or foreign IDs as conflicts.
abstract interface class TripRepository {
  /// Order by start date, then ID, both ascending.
  Future<List<Trip>> getTrips();
  Stream<List<Trip>> watchTrips();

  Future<Trip?> getTrip(String tripId);

  /// Emit null when absent, including after deletion.
  Stream<Trip?> watchTrip(String tripId);

  Future<void> createTrip(Trip trip);

  /// Reject edits that strand existing days outside the new range. Preserve
  /// dates and activities and recompute day numbers if the start changes.
  Future<void> updateTrip(Trip trip);

  /// Remove the trip, all its days, activities and stops together.
  Future<void> deleteTrip(String tripId);

  Future<List<TripStop>> getStops(String tripId);
  Future<void> addStop(TripStop stop);
  Future<void> updateStop(TripStop stop);

  /// Clear references to the stop while retaining the activities.
  Future<void> removeStop(String stopId);
  Future<void> reorderStops(String tripId, List<String> orderedStopIds);

  /// Order by ascending date. Each date occurs at most once per trip.
  Future<List<ItineraryDay>> getDays(String tripId);

  /// Day writes must satisfy [ItineraryDay.validateFor] and date uniqueness.
  Future<void> addDay(ItineraryDay day);
  Future<void> updateDay(ItineraryDay day);

  /// Explicitly removing a day also removes its activities.
  Future<void> removeDay(String dayId);

  Future<List<ItineraryActivity>> getActivities(String dayId);

  /// Activity writes must satisfy [ItineraryActivity.validateFor] against
  /// the owning day and any referenced stop.
  Future<void> addActivity(ItineraryActivity activity);
  Future<void> updateActivity(ItineraryActivity activity);
  Future<void> removeActivity(String activityId);
  Future<void> reorderActivities(String dayId, List<String> orderedActivityIds);
}
