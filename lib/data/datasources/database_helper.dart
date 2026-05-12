import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide DatabaseException;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exceptions.dart';
import '../migrations/v1_initial_schema.dart';
import '../migrations/v2_rotation_pool.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  static const int _currentVersion = 4;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      sqfliteFfiInit();

      final dir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(dir.path, AppConstants.dbFileName);

      final db = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: _currentVersion,
          onCreate: (db, version) async {
            await _runMigrations(db);
            await _runV2Migrations(db);
            await _runV3Migrations(db);
            await _runV4Migrations(db);
          },
          onUpgrade: (db, oldVersion, newVersion) async {
            if (oldVersion < 2) {
              await _runV2Migrations(db);
            }
            if (oldVersion < 3) {
              await _runV3Migrations(db);
            }
            if (oldVersion < 4) {
              await _runV4Migrations(db);
            }
          },
        ),
      );

      await db.execute('PRAGMA foreign_keys = ON');

      return db;
    } catch (e) {
      throw DatabaseException('Failed to initialize database: $e');
    }
  }

  Future<void> _runMigrations(Database db) async {
    final batch = db.batch();

    for (final table in V1InitialSchema.allTables) {
      batch.execute(table);
    }

    batch.execute(V1InitialSchema.createIndexes);
    batch.execute(V1InitialSchema.insertDefaultRules);

    await batch.commit(noResult: true);
  }

  Future<void> _runV2Migrations(Database db) async {
    for (final table in V2RotationPool.newTables) {
      await db.execute(table);
    }

    final alterStatements = V2RotationPool.addSchedulingRulesFields.split(';');
    for (final stmt in alterStatements) {
      final trimmed = stmt.trim();
      if (trimmed.isNotEmpty) {
        try {
          await db.execute(trimmed + ';');
        } catch (_) {}
      }
    }
  }

  Future<void> _runV3Migrations(Database db) async {
    final v3Alters = [
      "ALTER TABLE scheduling_rules ADD COLUMN saturday_bonus_multiplier REAL NOT NULL DEFAULT 1.2",
      "ALTER TABLE scheduling_rules ADD COLUMN sunday_bonus_multiplier REAL NOT NULL DEFAULT 1.5",
    ];
    for (final stmt in v3Alters) {
      try {
        await db.execute(stmt);
      } catch (_) {}
    }
  }

  Future<void> _runV4Migrations(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS custom_status_templates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        status_name TEXT NOT NULL,
        constraints_json TEXT DEFAULT '',
        enabled INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        updated_at TEXT
      )
    ''');
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<int> insert(String table, Map<String, dynamic> row) async {
    final db = await database;
    try {
      return await db.insert(table, row);
    } catch (e) {
      throw DatabaseException('Failed to insert into $table: $e');
    }
  }

  Future<int> update(
    String table,
    Map<String, dynamic> row,
    String where, [
    List<dynamic>? whereArgs,
  ]) async {
    final db = await database;
    try {
      return await db.update(table, row, where: where, whereArgs: whereArgs);
    } catch (e) {
      throw DatabaseException('Failed to update $table: $e');
    }
  }

  Future<int> delete(String table, String where, [List<dynamic>? whereArgs]) async {
    final db = await database;
    try {
      return await db.delete(table, where: where, whereArgs: whereArgs);
    } catch (e) {
      throw DatabaseException('Failed to delete from $table: $e');
    }
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final db = await database;
    try {
      return await db.query(
        table,
        columns: columns,
        where: where,
        whereArgs: whereArgs,
        orderBy: orderBy,
        limit: limit,
        offset: offset,
      );
    } catch (e) {
      throw DatabaseException('Failed to query $table: $e');
    }
  }

  Future<Map<String, dynamic>?> querySingle(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final results = await query(
      table,
      where: where,
      whereArgs: whereArgs,
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    try {
      return await db.rawQuery(sql, arguments);
    } catch (e) {
      throw DatabaseException('Failed to execute raw query: $e');
    }
  }

  Future<int> rawInsert(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    try {
      return await db.rawInsert(sql, arguments);
    } catch (e) {
      throw DatabaseException('Failed to execute raw insert: $e');
    }
  }

  Future<int> rawUpdate(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    try {
      return await db.rawUpdate(sql, arguments);
    } catch (e) {
      throw DatabaseException('Failed to execute raw update: $e');
    }
  }

  Future<int> rawDelete(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    try {
      return await db.rawDelete(sql, arguments);
    } catch (e) {
      throw DatabaseException('Failed to execute raw delete: $e');
    }
  }

  Future<void> batch(Batch batch) async {
    try {
      await batch.commit(noResult: true);
    } catch (e) {
      throw DatabaseException('Failed to execute batch: $e');
    }
  }

  Future<String> getDatabasePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, AppConstants.dbFileName);
  }
}