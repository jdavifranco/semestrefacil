import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/data/database/app_database.dart';

void main() {
  test('opens at the current schema version', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    final row = await database.customSelect('PRAGMA user_version').getSingle();

    expect(row.read<int>('user_version'), database.schemaVersion);
  });
}
