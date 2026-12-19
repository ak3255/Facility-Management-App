import 'package:facility_management/core/utils/date_utils.dart';
import 'package:facility_management/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('validates mobile numbers properly', () {
      expect(Validators.mobileNumber('+91 98111 22334'), isNull);
      expect(Validators.mobileNumber('9811122334'), isNull);
      expect(Validators.mobileNumber('123'), isNotNull);
      expect(Validators.mobileNumber('abc123456'), isNotNull);
      expect(Validators.mobileNumber('', isRequired: false), isNull);
      expect(Validators.mobileNumber('', isRequired: true), isNotNull);
    });

    test('validates email addresses properly', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('first.last@facility.org'), isNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email('user@'), isNotNull);
      expect(Validators.email('', isRequired: false), isNull);
    });

    test('validates PIN and passphrase strength', () {
      expect(Validators.pin('1234'), isNull);
      expect(Validators.pin('123456'), isNull);
      expect(Validators.pin('123'), isNotNull);
      expect(Validators.pin('12ab'), isNotNull);

      expect(Validators.passphrase('StrongPass123'), isNull);
      expect(Validators.passphrase('short'), isNotNull);
    });
  });

  group('AppDateUtils', () {
    test('formats and parses ISO dates round-trip', () {
      final date = DateTime(2026, 8, 15);
      final iso = AppDateUtils.toIsoDate(date);
      expect(iso, '2026-08-15');
      expect(AppDateUtils.parseIsoDate(iso), date);
    });

    test('detects upcoming or today dates accurately', () {
      final today = DateTime.now();
      final tomorrow = today.add(const Duration(days: 1));
      final yesterday = today.subtract(const Duration(days: 1));

      expect(AppDateUtils.isUpcomingOrToday(today), isTrue);
      expect(AppDateUtils.isUpcomingOrToday(tomorrow), isTrue);
      expect(AppDateUtils.isUpcomingOrToday(yesterday), isFalse);
    });
  });
}
