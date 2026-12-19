class AppConstants {
  AppConstants._();

  static const String appName = 'Facility Manager';
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;
  static const int databaseSchemaVersion = 1;
  static const String databaseFileName = 'facility_secure.db';
  static const String backupExtension = 'fmbak';
  static const String mediaRootFolder = 'facility_media';

  // Auto-lock durations in minutes (0 = lock immediately on background)
  static const List<int> autoLockTimeoutOptionsMinutes = [0, 1, 2, 5, 10, 15];

  static const String prefThemeMode = 'pref_theme_mode';
  static const String prefAutoLockMinutes = 'pref_auto_lock_minutes';
  static const String prefBiometricEnabled = 'pref_biometric_enabled';
  static const String prefLastBackupIso = 'pref_last_backup_iso';
}
