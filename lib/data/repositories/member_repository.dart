import '../../models/member.dart';
import '../database/database_helper.dart';
import '../database/database_schema.dart';

class MemberRepository {
  MemberRepository({required DatabaseHelper dbHelper}) : _dbHelper = dbHelper;

  final DatabaseHelper _dbHelper;

  Future<List<Member>> getAllMembers({String? query}) async {
    final db = await _dbHelper.database;
    final trimmed = query?.trim() ?? '';
    final List<Map<String, dynamic>> rows;
    if (trimmed.isEmpty) {
      rows = await db.query(
        DatabaseSchema.tableMembers,
        orderBy: 'LOWER(full_name) ASC',
      );
    } else {
      rows = await db.query(
        DatabaseSchema.tableMembers,
        where: 'full_name LIKE ? OR mobile LIKE ? OR email LIKE ?',
        whereArgs: ['%$trimmed%', '%$trimmed%', '%$trimmed%'],
        orderBy: 'LOWER(full_name) ASC',
      );
    }
    return rows.map(Member.fromMap).toList();
  }

  Future<Member> insert(Member member) async {
    final db = await _dbHelper.database;
    final id = await db.insert(DatabaseSchema.tableMembers, member.toMap());
    return member.copyWith(id: id);
  }

  Future<Member> update(Member member) async {
    final db = await _dbHelper.database;
    await db.update(
      DatabaseSchema.tableMembers,
      member.toMap(),
      where: 'id = ?',
      whereArgs: [member.id],
    );
    return member;
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseSchema.tableMembers,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
