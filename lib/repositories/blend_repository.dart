import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:aroma_tracker/core/database/app_database.dart';
import 'package:aroma_tracker/core/database/database_provider.dart';
import 'package:drift/drift.dart' as drift;

part 'blend_repository.g.dart';

/// Repository for Blend operations
class BlendRepository {
  final AppDatabase _database;

  BlendRepository(this._database);

  /// Get all blends for a user
  Stream<List<Blend>> watchUserBlends(String userId) {
    return (_database.select(_database.blends)
          ..where((blend) => blend.userId.equals(userId))
          ..orderBy([
            (blend) => drift.OrderingTerm.desc(blend.createdAt),
          ]))
        .watch();
  }

  /// Get favorite blends
  Stream<List<Blend>> watchFavoriteBlends(String userId) {
    return (_database.select(_database.blends)
          ..where((blend) =>
              blend.userId.equals(userId) & blend.isFavorite.equals(true))
          ..orderBy([
            (blend) => drift.OrderingTerm.desc(blend.rating),
          ]))
        .watch();
  }

  /// Get a single blend by ID
  Future<Blend?> getBlendById(String id) {
    return (_database.select(_database.blends)
          ..where((blend) => blend.id.equals(id)))
        .getSingleOrNull();
  }

  /// Add a new blend
  Future<void> addBlend(BlendsCompanion blend) {
    return _database.into(_database.blends).insert(blend);
  }

  /// Update a blend
  Future<void> updateBlend(Blend blend) {
    return (_database.update(_database.blends)
          ..where((b) => b.id.equals(blend.id)))
        .write(blend);
  }

  /// Delete a blend
  Future<void> deleteBlend(String id) {
    return (_database.delete(_database.blends)
          ..where((blend) => blend.id.equals(id)))
        .go();
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final blend = await getBlendById(id);
    if (blend != null) {
      await updateBlend(blend.copyWith(isFavorite: isFavorite));
    }
  }

  /// Increment usage count
  Future<void> incrementUsage(String id) async {
    final blend = await getBlendById(id);
    if (blend != null) {
      await (_database.update(_database.blends)
            ..where((b) => b.id.equals(id)))
          .write(
        BlendsCompanion(
          usageCount: drift.Value(blend.usageCount + 1),
          lastUsedAt: drift.Value(DateTime.now()),
        ),
      );
    }
  }
}

/// Provider for Blend Repository
@riverpod
BlendRepository blendRepository(BlendRepositoryRef ref) {
  final database = ref.watch(appDatabaseProvider);
  return BlendRepository(database);
}

/// Provider for watching all user blends
@riverpod
Stream<List<Blend>> userBlends(UserBlendsRef ref, String userId) {
  final repository = ref.watch(blendRepositoryProvider);
  return repository.watchUserBlends(userId);
}

/// Provider for watching favorite blends
@riverpod
Stream<List<Blend>> favoriteBlends(FavoriteBlendsRef ref, String userId) {
  final repository = ref.watch(blendRepositoryProvider);
  return repository.watchFavoriteBlends(userId);
}
