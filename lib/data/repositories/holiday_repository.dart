import '../../models/holiday.dart';
import '../database/database_helper.dart';
import '../database/database_schema.dart';

class HolidayRepository {
  HolidayRepository({required DatabaseHelper dbHelper}) : _dbHelper = dbHelper;

  final DatabaseHelper _dbHelper;

  Future<List<Holiday>> getHolidays({
    int? year,
    int? month,
    String? query,
  }) async {
    final db = await _dbHelper.database;
    final whereParts = <String>[];
    final whereArgs = <Object?>[];

    if (year != null) {
      whereParts.add('year = ?');
      whereArgs.add(year);
    }
    if (month != null) {
      whereParts.add('month = ?');
      whereArgs.add(month);
    }
    if (query != null && query.trim().isNotEmpty) {
      final q = '%${query.trim()}%';
      whereParts.add('(name LIKE ? OR description LIKE ?)');
      whereArgs.addAll([q, q]);
    }

    final rows = await db.query(
      DatabaseSchema.tableHolidays,
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'date ASC',
    );
    return rows.map(Holiday.fromMap).toList();
  }

  Future<List<int>> getAvailableYears() async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery(
      'SELECT DISTINCT year FROM ${DatabaseSchema.tableHolidays} ORDER BY year DESC',
    );
    return rows.map((r) => r['year'] as int).toList();
  }

  Future<Holiday> insert(Holiday holiday) async {
    final db = await _dbHelper.database;
    final id = await db.insert(DatabaseSchema.tableHolidays, holiday.toMap());
    return holiday.copyWith(id: id);
  }

  Future<void> insertBatch(List<Holiday> holidays) async {
    final db = await _dbHelper.database;
    final batch = db.batch();
    for (final holiday in holidays) {
      batch.insert(DatabaseSchema.tableHolidays, holiday.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<Holiday> update(Holiday holiday) async {
    final db = await _dbHelper.database;
    await db.update(
      DatabaseSchema.tableHolidays,
      holiday.toMap(),
      where: 'id = ?',
      whereArgs: [holiday.id],
    );
    return holiday;
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseSchema.tableHolidays,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
