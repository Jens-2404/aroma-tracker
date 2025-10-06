import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:aroma_tracker/models/essential_oil.dart' as model;
import 'package:aroma_tracker/models/blend.dart' as model;

part 'app_database.g.dart';

/// Essential Oils table
class EssentialOils extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get brand => text()();
  TextColumn get category => textEnum<model.OilCategory>()();
  DateTimeColumn get purchaseDate => dateTime()();
  DateTimeColumn get openDate => dateTime().nullable()();
  TextColumn get status => textEnum<model.OilStatus>()();
  RealColumn get sizeMl => real().nullable()();
  RealColumn get price => real().nullable()();
  TextColumn get purchaseLocation => text().nullable()();
  TextColumn get batchNumber => text().nullable()();
  TextColumn get photoUrl => text().nullable()();
  TextColumn get tags => text().map(const StringListConverter())();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Blends table
class Blends extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get recipe => text().map(const RecipeConverter())();
  TextColumn get purpose => textEnum<model.BlendPurpose>().nullable()();
  IntColumn get rating => integer().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get photoUrls => text().map(const StringListConverter())();
  IntColumn get usageCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Converter for List<String>
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    if (fromDb.isEmpty) return [];
    return fromDb.split(',');
  }

  @override
  String toSql(List<String> value) {
    return value.join(',');
  }
}

/// Converter for Recipe (List<BlendIngredient>)
class RecipeConverter
    extends TypeConverter<List<model.BlendIngredient>, String> {
  const RecipeConverter();

  @override
  List<model.BlendIngredient> fromSql(String fromDb) {
    if (fromDb.isEmpty) return [];
    final List<dynamic> json =
        (const _JsonConverter<List<dynamic>>()).fromSql(fromDb);
    return json
        .map((item) => model.BlendIngredient.fromJson(item))
        .toList();
  }

  @override
  String toSql(List<model.BlendIngredient> value) {
    final json = value.map((item) => item.toJson()).toList();
    return (const _JsonConverter<List<dynamic>>()).toSql(json);
  }
}

/// Generic JSON converter
class _JsonConverter<T> extends TypeConverter<T, String> {
  const _JsonConverter();

  @override
  T fromSql(String fromDb) {
    return _jsonDecode(fromDb) as T;
  }

  @override
  String toSql(T value) {
    return _jsonEncode(value);
  }

  static dynamic _jsonDecode(String source) {
    // Simple JSON parsing - in production, use dart:convert
    // This is a placeholder
    return source;
  }

  static String _jsonEncode(dynamic value) {
    // Simple JSON encoding - in production, use dart:convert
    // This is a placeholder
    return value.toString();
  }
}

/// Main database class
@DriftDatabase(tables: [EssentialOils, Blends])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle migrations in the future
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'aroma_tracker.db'));
    return NativeDatabase(file);
  });
}
