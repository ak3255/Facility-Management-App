import '../../models/facility_info.dart';
import '../database/database_helper.dart';
import '../database/database_schema.dart';

class FacilityRepository {
  FacilityRepository({required DatabaseHelper dbHelper}) : _dbHelper = dbHelper;

  final DatabaseHelper _dbHelper;

  Future<FacilityInfo?> getFacilityInfo() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.tableFacilityInfo,
      orderBy: 'id DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return FacilityInfo.fromMap(rows.first);
  }

  Future<FacilityInfo> saveFacilityInfo(FacilityInfo info) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final updated = info.copyWith(updatedAt: now);

    if (updated.id == null) {
      // Ensure single primary facility profile
      await db.delete(DatabaseSchema.tableFacilityInfo);
      final id = await db.insert(
        DatabaseSchema.tableFacilityInfo,
        updated.toMap(),
      );
      return updated.copyWith(id: id);
    } else {
      await db.update(
        DatabaseSchema.tableFacilityInfo,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
      return updated;
    }
  }

  Future<void> deleteFacilityInfo(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseSchema.tableFacilityInfo,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
