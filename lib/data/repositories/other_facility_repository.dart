import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../models/facility_category.dart';
import '../../models/other_facility.dart';
import '../database/database_helper.dart';
import '../database/database_schema.dart';

class OtherFacilityRepository {
  OtherFacilityRepository({required DatabaseHelper dbHelper})
      : _dbHelper = dbHelper;

  final DatabaseHelper _dbHelper;

  Future<List<FacilityCategory>> getAllCategories() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.tableFacilityCategories,
      orderBy: 'is_default DESC, LOWER(name) ASC',
    );
    return rows.map(FacilityCategory.fromMap).toList();
  }

  Future<FacilityCategory> insertCategory(String name) async {
    final db = await _dbHelper.database;
    final category = FacilityCategory(
      name: name.trim(),
      isDefault: false,
      createdAt: DateTime.now(),
    );
    final id = await db.insert(
      DatabaseSchema.tableFacilityCategories,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return category.copyWith(id: id);
  }

  Future<void> deleteCategory(int categoryId) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseSchema.tableFacilityCategories,
      where: 'id = ?',
      whereArgs: [categoryId],
    );
  }

  Future<List<OtherFacility>> getFacilities({
    String? query,
    int? categoryId,
  }) async {
    final db = await _dbHelper.database;
    final whereParts = <String>[];
    final args = <Object?>[];

    if (categoryId != null) {
      whereParts.add('f.category_id = ?');
      args.add(categoryId);
    }
    if (query != null && query.trim().isNotEmpty) {
      final q = '%${query.trim()}%';
      whereParts.add('(f.name LIKE ? OR f.description LIKE ? OR f.location LIKE ?)');
      args.addAll([q, q, q]);
    }

    final whereClause = whereParts.isEmpty ? '' : 'WHERE ${whereParts.join(' AND ')}';
    final rows = await db.rawQuery('''
      SELECT f.*, c.name AS category_name
      FROM ${DatabaseSchema.tableOtherFacilities} f
      LEFT JOIN ${DatabaseSchema.tableFacilityCategories} c
        ON f.category_id = c.id
      $whereClause
      ORDER BY LOWER(f.name) ASC
    ''', args);

    return rows.map(OtherFacility.fromMap).toList();
  }

  Future<OtherFacility> insertFacility(OtherFacility facility) async {
    final db = await _dbHelper.database;
    final id = await db.insert(
      DatabaseSchema.tableOtherFacilities,
      facility.toMap(),
    );
    return facility.copyWith(id: id);
  }

  Future<OtherFacility> updateFacility(OtherFacility facility) async {
    final db = await _dbHelper.database;
    await db.update(
      DatabaseSchema.tableOtherFacilities,
      facility.toMap(),
      where: 'id = ?',
      whereArgs: [facility.id],
    );
    return facility;
  }

  Future<void> deleteFacility(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseSchema.tableOtherFacilities,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
