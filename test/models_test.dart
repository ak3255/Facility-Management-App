import 'package:facility_management/models/backup_metadata.dart';
import 'package:facility_management/models/calendar_event.dart';
import 'package:facility_management/models/facility_info.dart';
import 'package:facility_management/models/holiday.dart';
import 'package:facility_management/models/member.dart';
import 'package:facility_management/models/office_bearer.dart';
import 'package:facility_management/models/other_facility.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Model Serialization', () {
    final now = DateTime(2026, 5, 10, 14, 30);

    test('FacilityInfo round-trip', () {
      final info = FacilityInfo(
        id: 1,
        name: 'Civic Center',
        description: 'Main community center',
        address: 'Sector 5',
        contactInfo: '+91 98100 00100',
        updatedAt: now,
      );
      final restored = FacilityInfo.fromMap(info.toMap());
      expect(restored.id, 1);
      expect(restored.name, 'Civic Center');
      expect(restored.address, 'Sector 5');
    });

    test('OfficeBearer round-trip', () {
      final bearer = OfficeBearer(
        id: 2,
        role: OfficeBearerRole.secretary,
        name: 'Ananya Deshmukh',
        mobile: '+91 98222 33445',
        email: 'secretary@facility.local',
        updatedAt: now,
      );
      final restored = OfficeBearer.fromMap(bearer.toMap());
      expect(restored.role, OfficeBearerRole.secretary);
      expect(restored.name, 'Ananya Deshmukh');
    });

    test('Member round-trip', () {
      final member = Member(
        id: 3,
        fullName: 'Aarav Mehta',
        mobile: '+91 98401 10001',
        email: 'aarav@facility.local',
        createdAt: now,
        updatedAt: now,
      );
      final restored = Member.fromMap(member.toMap());
      expect(restored.fullName, 'Aarav Mehta');
      expect(restored.email, 'aarav@facility.local');
    });

    test('Holiday round-trip derives year and month', () {
      final holiday = Holiday(
        id: 4,
        name: 'Foundation Day',
        date: DateTime(2026, 11, 14),
        description: 'Annual celebration',
        createdAt: now,
      );
      final map = holiday.toMap();
      expect(map['year'], 2026);
      expect(map['month'], 11);
      final restored = Holiday.fromMap(map);
      expect(restored.name, 'Foundation Day');
      expect(restored.date, DateTime(2026, 11, 14));
    });

    test('CalendarEvent round-trip', () {
      final event = CalendarEvent(
        id: 5,
        title: 'Safety Drill',
        date: DateTime(2026, 6, 20),
        time: '10:00 AM',
        description: 'Quarterly drill',
        createdAt: now,
        updatedAt: now,
      );
      final restored = CalendarEvent.fromMap(event.toMap());
      expect(restored.title, 'Safety Drill');
      expect(restored.time, '10:00 AM');
    });

    test('OtherFacility round-trip', () {
      final facility = OtherFacility(
        id: 6,
        categoryId: 2,
        categoryName: 'Guest House',
        name: 'Executive Suites',
        description: '4 suites available',
        location: 'Block B',
        createdAt: now,
        updatedAt: now,
      );
      final map = facility.toMap();
      map['category_name'] = 'Guest House';
      final restored = OtherFacility.fromMap(map);
      expect(restored.categoryId, 2);
      expect(restored.categoryName, 'Guest House');
      expect(restored.name, 'Executive Suites');
    });

    test('BackupMetadata JSON round-trip', () {
      final meta = BackupMetadata(
        formatVersion: 1,
        appVersion: '1.0.0',
        schemaVersion: 1,
        createdAt: now,
        encrypted: true,
        recordCounts: {'members': 10, 'holidays': 4},
      );
      final restored = BackupMetadata.fromJson(meta.toJson());
      expect(restored.appVersion, '1.0.0');
      expect(restored.encrypted, isTrue);
      expect(restored.recordCounts['members'], 10);
    });
  });
}
