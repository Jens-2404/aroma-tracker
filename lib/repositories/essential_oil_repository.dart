import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:aroma_tracker/core/database/app_database.dart';
import 'package:aroma_tracker/core/database/database_provider.dart';
import 'package:aroma_tracker/models/essential_oil.dart' as model;
import 'package:drift/drift.dart' as drift;

part 'essential_oil_repository.g.dart';

/// Repository for Essential Oil operations
class EssentialOilRepository {
  final AppDatabase _database;

  EssentialOilRepository(this._database);

  /// Get all oils for a user
  Stream<List<EssentialOil>> watchUserOils(String userId) {
    return (_database.select(_database.essentialOils)
          ..where((oil) => oil.userId.equals(userId))
          ..orderBy([
            (oil) => drift.OrderingTerm.desc(oil.createdAt),
          ]))
        .watch();
  }

  /// Get oils that are expiring soon (warning or critical status)
  Stream<List<EssentialOil>> watchExpiringOils(String userId) {
    return (_database.select(_database.essentialOils)
          ..where((oil) => oil.userId.equals(userId))
          ..orderBy([
            (oil) => drift.OrderingTerm.asc(oil.openDate),
          ]))
        .watch();
  }

  /// Get a single oil by ID
  Future<EssentialOil?> getOilById(String id) {
    return (_database.select(_database.essentialOils)
          ..where((oil) => oil.id.equals(id)))
        .getSingleOrNull();
  }

  /// Add a new oil
  Future<void> addOil(EssentialOilsCompanion oil) {
    return _database.into(_database.essentialOils).insert(oil);
  }

  /// Update an oil
  Future<void> updateOil(EssentialOil oil) {
    return (_database.update(_database.essentialOils)
          ..where((o) => o.id.equals(oil.id)))
        .write(oil);
  }

  /// Delete an oil
  Future<void> deleteOil(String id) {
    return (_database.delete(_database.essentialOils)
          ..where((oil) => oil.id.equals(id)))
        .go();
  }

  /// Get oil count for user
  Future<int> getOilCount(String userId) async {
    final count = _database.selectOnly(_database.essentialOils)
      ..addColumns([_database.essentialOils.id.count()])
      ..where(_database.essentialOils.userId.equals(userId));

    final result = await count.getSingle();
    return result.read(_database.essentialOils.id.count()) ?? 0;
  }

  /// Get oils by category
  Stream<List<EssentialOil>> watchOilsByCategory(
    String userId,
    model.OilCategory category,
  ) {
    return (_database.select(_database.essentialOils)
          ..where((oil) =>
              oil.userId.equals(userId) & oil.category.equals(category.name)))
        .watch();
  }

  /// Get oils by status
  Stream<List<EssentialOil>> watchOilsByStatus(
    String userId,
    model.OilStatus status,
  ) {
    return (_database.select(_database.essentialOils)
          ..where((oil) =>
              oil.userId.equals(userId) & oil.status.equals(status.name)))
        .watch();
  }
}

/// Provider for Essential Oil Repository
@riverpod
EssentialOilRepository essentialOilRepository(
  EssentialOilRepositoryRef ref,
) {
  final database = ref.watch(appDatabaseProvider);
  return EssentialOilRepository(database);
}

/// Provider for watching all user oils
@riverpod
Stream<List<EssentialOil>> userOils(UserOilsRef ref, String userId) {
  final repository = ref.watch(essentialOilRepositoryProvider);
  return repository.watchUserOils(userId);
}

/// Provider for watching expiring oils
@riverpod
Stream<List<EssentialOil>> expiringOils(ExpiringOilsRef ref, String userId) {
  final repository = ref.watch(essentialOilRepositoryProvider);
  return repository.watchExpiringOils(userId);
}
