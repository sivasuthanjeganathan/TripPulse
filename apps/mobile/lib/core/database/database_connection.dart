import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

/// Directory lookup and database opening wait for the first query. The caller
/// owns the returned instance and closes it to stop the background isolate.
AppDatabase openAppDatabase({
  Future<Directory> Function() documentsDirectory =
      getApplicationDocumentsDirectory,
}) => AppDatabase(
  LazyDatabase(() async {
    final directory = await documentsDirectory();
    final file = File.fromUri(directory.uri.resolve('trippulse.sqlite'));
    return NativeDatabase.createInBackground(file);
  }),
);
