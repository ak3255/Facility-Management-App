import '../../core/utils/date_utils.dart';
import '../../models/calendar_event.dart';
import '../database/database_helper.dart';
import '../database/database_schema.dart';

class EventRepository {
  EventRepository({required DatabaseHelper dbHelper}) : _dbHelper = dbHelper;

  final DatabaseHelper _dbHelper;

  Future<List<CalendarEvent>> getAllEvents() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.tableCalendarEvents,
      orderBy: 'date ASC, time ASC',
    );
    return rows.map(CalendarEvent.fromMap).toList();
  }

  Future<List<CalendarEvent>> getUpcomingEvents({int limit = 10}) async {
    final db = await _dbHelper.database;
    final todayIso = AppDateUtils.toIsoDate(DateTime.now());
    final rows = await db.query(
      DatabaseSchema.tableCalendarEvents,
      where: 'date >= ?',
      whereArgs: [todayIso],
      orderBy: 'date ASC, time ASC',
      limit: limit,
    );
    return rows.map(CalendarEvent.fromMap).toList();
  }

  Future<CalendarEvent> insert(CalendarEvent event) async {
    final db = await _dbHelper.database;
    final id = await db.insert(
      DatabaseSchema.tableCalendarEvents,
      event.toMap(),
    );
    return event.copyWith(id: id);
  }

  Future<CalendarEvent> update(CalendarEvent event) async {
    final db = await _dbHelper.database;
    await db.update(
      DatabaseSchema.tableCalendarEvents,
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
    return event;
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseSchema.tableCalendarEvents,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
