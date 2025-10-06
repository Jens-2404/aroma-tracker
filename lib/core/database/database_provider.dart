import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:aroma_tracker/core/database/app_database.dart';

part 'database_provider.g.dart';

/// Provider for the app database
@riverpod
AppDatabase appDatabase(AppDatabaseRef ref) {
  final database = AppDatabase();
  ref.onDispose(() {
    database.close();
  });
  return database;
}
