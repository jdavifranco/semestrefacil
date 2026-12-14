import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/activities/models/activity.dart';
import 'tables/activities_table.dart';
import 'tables/disciplines_table.dart';
import 'tables/photos_table.dart';

part 'app_database.g.dart';

// ---------------------------------------------------------------------------
// Database
// ---------------------------------------------------------------------------

@DriftDatabase(tables: [Disciplines, Activities, Photos])
class AppDatabase extends _$AppDatabase {
  /// Pass [executor] only in tests (e.g. `NativeDatabase.memory()`).
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Starts empty: the student creates the disciplines, by hand or from a
    // syllabus.
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(disciplines);
        await m.createTable(activities);
      }
      if (from < 3) {
        await m.createTable(photos);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'semestrefacil.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
