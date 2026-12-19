import '../../models/office_bearer.dart';
import '../database/database_helper.dart';
import '../database/database_schema.dart';

class OfficeBearerRepository {
  OfficeBearerRepository({required DatabaseHelper dbHelper})
      : _dbHelper = dbHelper;

  final DatabaseHelper _dbHelper;

  Future<List<OfficeBearer>> getAllOfficeBearers() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.tableOfficeBearers,
      orderBy: '''
        CASE role
          WHEN 'President' THEN 1
          WHEN 'Secretary' THEN 2
          WHEN 'JCM Member' THEN 3
          ELSE 4
        END, name ASC
      ''',
    );
    return rows.map(OfficeBearer.fromMap).toList();
  }

  Future<OfficeBearer> insert(OfficeBearer bearer) async {
    final db = await _dbHelper.database;
    final id = await db.insert(
      DatabaseSchema.tableOfficeBearers,
      bearer.toMap(),
    );
    return bearer.copyWith(id: id);
  }

  Future<OfficeBearer> update(OfficeBearer bearer) async {
    final db = await _dbHelper.database;
    await db.update(
      DatabaseSchema.tableOfficeBearers,
      bearer.toMap(),
      where: 'id = ?',
      whereArgs: [bearer.id],
    );
    return bearer;
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseSchema.tableOfficeBearers,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
