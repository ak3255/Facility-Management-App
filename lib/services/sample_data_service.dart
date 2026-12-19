import 'package:sqflite_sqlcipher/sqflite.dart';

import '../core/utils/date_utils.dart';
import '../data/database/database_helper.dart';
import '../data/database/database_schema.dart';

/// Provides opt-in sample data for testing and demonstration (never hardcoded on boot).
class SampleDataService {
  SampleDataService({required DatabaseHelper dbHelper}) : _dbHelper = dbHelper;

  final DatabaseHelper _dbHelper;

  Future<void> seedSampleData() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final nowIso = now.toIso8601String();

    await _dbHelper.ensureDefaultCategories();
    final categories = await db.query(DatabaseSchema.tableFacilityCategories);
    final categoryMap = <String, int>{
      for (final row in categories)
        row['name'] as String: row['id'] as int,
    };

    await db.transaction((txn) async {
      // Facility Info
      final existingFacility =
          await txn.query(DatabaseSchema.tableFacilityInfo);
      if (existingFacility.isEmpty) {
        await txn.insert(DatabaseSchema.tableFacilityInfo, {
          'name': 'Greenwood Civic & Recreation Complex',
          'photo_path': null,
          'description':
              'Community administrative, residential, and recreational facility supporting residents, staff, and cultural programs.',
          'address': '42 Civic Center Avenue, Sector 5',
          'contact_info': '+91 98100 00100 | office@greenwood-facility.local',
          'updated_at': nowIso,
        });
      }

      // Office Bearers
      final existingBearers =
          await txn.query(DatabaseSchema.tableOfficeBearers);
      if (existingBearers.isEmpty) {
        final bearers = [
          {
            'role': 'President',
            'name': 'Rajeshwar Sharma',
            'mobile': '+91 98111 22334',
            'email': 'president@facility-demo.local',
            'photo_path': null,
            'updated_at': nowIso,
          },
          {
            'role': 'Secretary',
            'name': 'Ananya Deshmukh',
            'mobile': '+91 98222 33445',
            'email': 'secretary@facility-demo.local',
            'photo_path': null,
            'updated_at': nowIso,
          },
          {
            'role': 'JCM Member',
            'name': 'Vikram Nair',
            'mobile': '+91 98333 44556',
            'email': 'jcm@facility-demo.local',
            'photo_path': null,
            'updated_at': nowIso,
          },
        ];
        for (final bearer in bearers) {
          await txn.insert(DatabaseSchema.tableOfficeBearers, bearer);
        }
      }

      // 10 Sample Additional Members
      final existingMembers = await txn.query(DatabaseSchema.tableMembers);
      if (existingMembers.isEmpty) {
        final sampleMembers = [
          ('Aarav Mehta', '+91 98401 10001', 'aarav.mehta@facility-demo.local'),
          ('Priya Kulkarni', '+91 98401 10002', 'priya.k@facility-demo.local'),
          ('Rohan Verma', '+91 98401 10003', 'rohan.verma@facility-demo.local'),
          ('Sneha Iyer', '+91 98401 10004', 'sneha.iyer@facility-demo.local'),
          ('Karan Malhotra', '+91 98401 10005', 'karan.m@facility-demo.local'),
          ('Divya Menon', '+91 98401 10006', 'divya.menon@facility-demo.local'),
          ('Siddharth Joshi', '+91 98401 10007', 'siddharth.j@facility-demo.local'),
          ('Meera Krishnan', '+91 98401 10008', 'meera.k@facility-demo.local'),
          ('Nikhil Kapoor', '+91 98401 10009', 'nikhil.kapoor@facility-demo.local'),
          ('Pooja Chatterjee', '+91 98401 10010', 'pooja.c@facility-demo.local'),
        ];
        for (final m in sampleMembers) {
          await txn.insert(DatabaseSchema.tableMembers, {
            'full_name': m.$1,
            'mobile': m.$2,
            'email': m.$3,
            'photo_path': null,
            'created_at': nowIso,
            'updated_at': nowIso,
          });
        }
      }

      // Sample Holidays
      final existingHolidays = await txn.query(DatabaseSchema.tableHolidays);
      if (existingHolidays.isEmpty) {
        final y = now.year;
        final upcoming1 = now.add(const Duration(days: 6));
        final upcoming2 = now.add(const Duration(days: 22));
        final sampleHolidays = [
          (
            'New Year Holiday',
            DateTime(y, 1, 1),
            'Administrative office closed for New Year.',
          ),
          (
            'Facility Foundation Day',
            upcoming1,
            'Annual foundation day observance.',
          ),
          (
            'Community Harmony Day',
            upcoming2,
            'Cultural gathering and facility maintenance holiday.',
          ),
          (
            'Annual Maintenance Shutdown',
            DateTime(y, 12, 25),
            'Scheduled year-end facility closure.',
          ),
        ];
        for (final h in sampleHolidays) {
          await txn.insert(DatabaseSchema.tableHolidays, {
            'name': h.$1,
            'date': AppDateUtils.toIsoDate(h.$2),
            'year': h.$2.year,
            'month': h.$2.month,
            'description': h.$3,
            'created_at': nowIso,
          });
        }
      }

      // Sample Calendar Events
      final existingEvents =
          await txn.query(DatabaseSchema.tableCalendarEvents);
      if (existingEvents.isEmpty) {
        final event1 = now.add(const Duration(days: 2));
        final event2 = now.add(const Duration(days: 5));
        final event3 = now.add(const Duration(days: 12));
        final sampleEvents = [
          (
            'Monthly Committee Review',
            event1,
            '10:30 AM',
            'Review facility budget, maintenance schedule, and member requests.',
          ),
          (
            'Fire Safety & Inspection Drill',
            event2,
            '03:00 PM',
            'Routine inspection of extinguishers and emergency exits.',
          ),
          (
            'Quarterly General Body Meeting',
            event3,
            '05:30 PM',
            'Open meeting for all facility members in the Community Hall.',
          ),
        ];
        for (final e in sampleEvents) {
          await txn.insert(DatabaseSchema.tableCalendarEvents, {
            'title': e.$1,
            'date': AppDateUtils.toIsoDate(e.$2),
            'time': e.$3,
            'description': e.$4,
            'created_at': nowIso,
            'updated_at': nowIso,
          });
        }
      }

      // Sample Other Facilities
      final existingOther =
          await txn.query(DatabaseSchema.tableOtherFacilities);
      if (existingOther.isEmpty && categoryMap.isNotEmpty) {
        final fallbackCategoryId = categoryMap.values.first;
        final sampleOther = [
          (
            categoryMap['Meeting Room'] ?? fallbackCategoryId,
            'Conference Room A',
            'Equipped with 18-seat conference table, projector, and whiteboard.',
            'Ground Floor, East Wing',
            'Ananya Deshmukh',
            '+91 98222 33445',
          ),
          (
            categoryMap['Guest House'] ?? fallbackCategoryId,
            'Executive Guest Suites',
            'Four furnished guest rooms available for visiting delegates and families.',
            'Block B, 2nd Floor',
            'Rohan Verma',
            '+91 98401 10003',
          ),
          (
            categoryMap['Sports Facility'] ?? fallbackCategoryId,
            'Indoor Badminton & Gym',
            'Two wooden badminton courts and strength training area.',
            'Recreation Annex',
            'Karan Malhotra',
            '+91 98401 10005',
          ),
          (
            categoryMap['Library'] ?? fallbackCategoryId,
            'Quiet Reading Library',
            'Reference books, periodicals, and quiet study desks.',
            '1st Floor, North Block',
            'Meera Krishnan',
            '+91 98401 10008',
          ),
        ];
        for (final f in sampleOther) {
          await txn.insert(
            DatabaseSchema.tableOtherFacilities,
            {
              'category_id': f.$1,
              'name': f.$2,
              'photo_path': null,
              'description': f.$3,
              'location': f.$4,
              'contact_person': f.$5,
              'contact_number': f.$6,
              'created_at': nowIso,
              'updated_at': nowIso,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }
}
