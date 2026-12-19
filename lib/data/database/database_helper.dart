import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../../services/secure_storage_service.dart';
import 'database_schema.dart';

class DatabaseExceptionWrapped implements Exception {
  DatabaseExceptionWrapped(this.message, [this.cause]);
  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

class DatabaseHelper {
  DatabaseHelper({
    required SecureStorageService secureStorage,
    Future<Database> Function()? databaseOpener,
  })  : _secureStorage = secureStorage,
        _databaseOpener = databaseOpener;

  final SecureStorageService _secureStorage;
  final Future<Database> Function()? _databaseOpener;
  Database? _database;
  Future<Database>? _openingDatabase;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    final pendingOpen = _openingDatabase;
    if (pendingOpen != null) return pendingOpen;

    final opening = _openEncryptedDatabase();
    _openingDatabase = opening;
    try {
      _database = await opening;
      return _database!;
    } finally {
      if (identical(_openingDatabase, opening)) {
        _openingDatabase = null;
      }
    }
  }

  Future<String> getDatabasePath() async {
    final dbDir = await getDatabasesPath();
    return p.join(dbDir, AppConstants.databaseFileName);
  }

  Future<Database> _openEncryptedDatabase() async {
    final databaseOpener = _databaseOpener;
    if (databaseOpener != null) return databaseOpener();

    try {
      final path = await getDatabasePath();
      final password = await _secureStorage.getOrCreateDatabaseKey();

      return await openDatabase(
        path,
        password: password,
        version: AppConstants.databaseSchemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON;');
        },
        onCreate: (db, version) async {
          final batch = db.batch();
          for (final stmt in DatabaseSchema.createTableStatements) {
            batch.execute(stmt);
          }
          for (final idx in DatabaseSchema.createIndexStatements) {
            batch.execute(idx);
          }
          await batch.commit(noResult: true);
          await _seedDefaultCategories(db);
        },
      );
    } catch (e) {
      throw DatabaseExceptionWrapped(
        'Failed to open encrypted local database.',
        e,
      );
    }
  }

  Future<void> _seedDefaultCategories(Database db) async {
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    for (final categoryName in DatabaseSchema.defaultCategories) {
      batch.insert(
        DatabaseSchema.tableFacilityCategories,
        {
          'name': categoryName,
          'is_default': 1,
          'created_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> ensureDefaultCategories() async {
    final db = await database;
    await _seedDefaultCategories(db);
  }

  Future<void> closeDatabase() async {
    final pendingOpen = _openingDatabase;
    if (pendingOpen != null) {
      await pendingOpen;
    }
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }

  Future<Map<String, int>> getTableRecordCounts() async {
    final db = await database;
    final tables = [
      DatabaseSchema.tableFacilityInfo,
      DatabaseSchema.tableOfficeBearers,
      DatabaseSchema.tableMembers,
      DatabaseSchema.tableHolidays,
      DatabaseSchema.tableCalendarEvents,
      DatabaseSchema.tableFacilityCategories,
      DatabaseSchema.tableOtherFacilities,
    ];
    final counts = <String, int>{};
    for (final table in tables) {
      final result = await db.rawQuery('SELECT COUNT(*) as cnt FROM $table');
      counts[table] = Sqflite.firstIntValue(result) ?? 0;
    }
    return counts;
  }

  /// Clears all user records inside a single transaction while keeping default categories.
  Future<void> clearAllUserData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(DatabaseSchema.tableOtherFacilities);
      await txn.delete(DatabaseSchema.tableFacilityCategories);
      await txn.delete(DatabaseSchema.tableCalendarEvents);
      await txn.delete(DatabaseSchema.tableHolidays);
      await txn.delete(DatabaseSchema.tableMembers);
      await txn.delete(DatabaseSchema.tableOfficeBearers);
      await txn.delete(DatabaseSchema.tableFacilityInfo);
    });
    await ensureDefaultCategories();
  }

  /// Replaces the encrypted SQLite database file from a restored file, or falls back to JSON restore.
  Future<void> replaceDatabaseFile(File sourceDbFile) async {
    await closeDatabase();
    final destPath = await getDatabasePath();
    final destFile = File(destPath);
    if (await destFile.exists()) {
      await destFile.delete();
    }
    await sourceDbFile.copy(destPath);
    // Reopen immediately to verify integrity with current key
    await database;
  }
}
