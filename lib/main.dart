import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/database/database_helper.dart';
import 'data/repositories/event_repository.dart';
import 'data/repositories/facility_repository.dart';
import 'data/repositories/holiday_repository.dart';
import 'data/repositories/member_repository.dart';
import 'data/repositories/office_bearer_repository.dart';
import 'data/repositories/other_facility_repository.dart';
import 'providers/backup_provider.dart';
import 'providers/event_provider.dart';
import 'providers/facility_provider.dart';
import 'providers/holiday_provider.dart';
import 'providers/member_provider.dart';
import 'providers/office_bearer_provider.dart';
import 'providers/other_facility_provider.dart';
import 'providers/security_provider.dart';
import 'providers/theme_provider.dart';
import 'services/auth_service.dart';
import 'services/backup_service.dart';
import 'services/media_storage_service.dart';
import 'services/secure_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final secureStorage = SecureStorageService();
  final authService = AuthService();
  final mediaStorage = MediaStorageService();
  final dbHelper = DatabaseHelper(secureStorage: secureStorage);
  final backupService = BackupService(
    dbHelper: dbHelper,
    mediaStorage: mediaStorage,
  );
  final facilityRepo = FacilityRepository(dbHelper: dbHelper);
  final bearerRepo = OfficeBearerRepository(dbHelper: dbHelper);
  final memberRepo = MemberRepository(dbHelper: dbHelper);
  final holidayRepo = HolidayRepository(dbHelper: dbHelper);
  final eventRepo = EventRepository(dbHelper: dbHelper);
  final otherFacilityRepo = OtherFacilityRepository(dbHelper: dbHelper);

  final themeProvider = ThemeProvider();
  final securityProvider = SecurityProvider(
    secureStorage: secureStorage,
    authService: authService,
  );

  await Future.wait([
    themeProvider.loadTheme(),
    securityProvider.initialize(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        Provider<DatabaseHelper>.value(value: dbHelper),
        Provider<MediaStorageService>.value(value: mediaStorage),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<SecurityProvider>.value(value: securityProvider),
        ChangeNotifierProvider(
          create: (_) => FacilityProvider(
            repository: facilityRepo,
            mediaStorage: mediaStorage,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => OfficeBearerProvider(
            repository: bearerRepo,
            mediaStorage: mediaStorage,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MemberProvider(
            repository: memberRepo,
            mediaStorage: mediaStorage,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => HolidayProvider(repository: holidayRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => EventProvider(repository: eventRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => OtherFacilityProvider(
            repository: otherFacilityRepo,
            mediaStorage: mediaStorage,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => BackupProvider(backupService: backupService),
        ),
      ],
      child: const FacilityManagementApp(),
    ),
  );
}
