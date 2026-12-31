import 'package:drift/drift.dart';

import '../../features/trips/domain/models/calendar_date.dart';
import '../../features/trips/domain/models/trip_preferences.dart';
import 'storage_converters.dart';

part 'app_database.g.dart';

/// Owns its executor. The creator must await [close] when finished.
@DriftDatabase(include: {'schema.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      // SQLite also reports version zero for unversioned databases.
      final existing = await customSelect(
        "SELECT 1 FROM sqlite_master WHERE name NOT GLOB 'sqlite_*' LIMIT 1",
      ).getSingleOrNull();
      if (existing != null) {
        throw StateError(
          'Refusing to initialize a nonempty unversioned database.',
        );
      }
      await transaction(migrator.createAll);
    },
    onUpgrade: (migrator, from, to) async {
      throw UnsupportedError('No database migration from $from to $to.');
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Avoid the inaccessible Android /tmp directory without mutating the
      // process-wide SQLite temporary directory across isolates.
      await customStatement('PRAGMA temp_store = MEMORY');
    },
  );
}
