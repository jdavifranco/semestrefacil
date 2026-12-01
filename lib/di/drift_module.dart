import 'package:injectable/injectable.dart';

import '../data/database/app_database.dart';

@module
abstract class DriftModule {
  /// Shared by every feature. The file only opens on the first query.
  @LazySingleton(dispose: closeDatabase)
  AppDatabase get database => AppDatabase();
}

Future<void> closeDatabase(AppDatabase database) => database.close();
