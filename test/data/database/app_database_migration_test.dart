import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/data/database/app_database.dart';

void main() {
  test('an update from version 1.2.0 keeps the data and takes photos', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        // The database as that version left it.
        setup: (raw) => raw
          ..execute(
            'CREATE TABLE disciplines (id INTEGER NOT NULL PRIMARY KEY '
            'AUTOINCREMENT, name TEXT NOT NULL, color_index INTEGER NOT NULL)',
          )
          ..execute(
            'CREATE TABLE activities (id INTEGER NOT NULL PRIMARY KEY '
            'AUTOINCREMENT, discipline_id INTEGER NOT NULL REFERENCES '
            'disciplines (id), type TEXT NOT NULL, title TEXT NOT NULL, '
            'date TEXT NOT NULL)',
          )
          ..execute("INSERT INTO disciplines VALUES (1, 'Cálculo II', 0)")
          ..execute(
            'INSERT INTO activities VALUES '
            "(1, 1, 'exam', 'Prova 1', '2026-12-20')",
          )
          ..execute('PRAGMA user_version = 2'),
      ),
    );
    addTearDown(database.close);

    final activity = await database.select(database.activities).getSingle();
    expect(activity.title, 'Prova 1');
    expect(activity.date, DateTime(2026, 12, 20));

    final photo = await database
        .into(database.photos)
        .insertReturning(
          PhotosCompanion.insert(
            disciplineId: 1,
            fileName: '1.jpg',
            date: DateTime(2026, 12, 14),
          ),
        );
    expect(photo.date, DateTime(2026, 12, 14));
  });
}
