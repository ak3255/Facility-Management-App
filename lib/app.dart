import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/backup_provider.dart';
import 'providers/event_provider.dart';
import 'providers/facility_provider.dart';
import 'providers/holiday_provider.dart';
import 'providers/member_provider.dart';
import 'providers/office_bearer_provider.dart';
import 'providers/other_facility_provider.dart';
import 'providers/security_provider.dart';
import 'providers/theme_provider.dart';
import 'ui/screens/lock_screen.dart';
import 'ui/screens/main_shell.dart';

class FacilityManagementApp extends StatefulWidget {
  const FacilityManagementApp({super.key});

  @override
  State<FacilityManagementApp> createState() => _FacilityManagementAppState();
}

class _FacilityManagementAppState extends State<FacilityManagementApp>
    with WidgetsBindingObserver {
  bool _dataLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final security = context.read<SecurityProvider>();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      security.onAppBackgrounded();
    } else if (state == AppLifecycleState.resumed) {
      security.onAppResumed();
    }
  }

  Future<void> _loadInitialData() async {
    if (_dataLoaded) return;
    _dataLoaded = true;
    await Future.wait([
      context.read<FacilityProvider>().loadFacility(),
      context.read<OfficeBearerProvider>().loadBearers(),
      context.read<MemberProvider>().loadMembers(),
      context.read<HolidayProvider>().loadHolidays(),
      context.read<EventProvider>().loadEvents(),
      context.read<OtherFacilityProvider>().loadAll(),
      context.read<BackupProvider>().loadBackupInfo(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final security = context.watch<SecurityProvider>();

    if (security.initialized && !security.isLocked && !_dataLoaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadInitialData();
      });
    }

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: !security.initialized
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            )
          : security.isLocked
              ? LockScreen(
                  onUnlocked: () {
                    _loadInitialData();
                  },
                )
              : const MainShell(),
    );
  }
}
