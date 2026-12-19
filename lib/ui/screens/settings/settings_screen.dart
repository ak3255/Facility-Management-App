import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../data/database/database_helper.dart';
import '../../../providers/event_provider.dart';
import '../../../providers/facility_provider.dart';
import '../../../providers/holiday_provider.dart';
import '../../../providers/member_provider.dart';
import '../../../providers/office_bearer_provider.dart';
import '../../../providers/other_facility_provider.dart';
import '../../../providers/security_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../services/media_storage_service.dart';
import '../../widgets/auth_prompt_dialog.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../backup/backup_restore_screen.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _reloadAllModules() async {
    if (!mounted) return;
    await Future.wait([
      context.read<FacilityProvider>().loadFacility(),
      context.read<OfficeBearerProvider>().loadBearers(),
      context.read<MemberProvider>().loadMembers(),
      context.read<HolidayProvider>().loadHolidays(),
      context.read<EventProvider>().loadEvents(),
      context.read<OtherFacilityProvider>().loadAll(),
    ]);
  }

  Future<void> _changePin() async {
    final formKey = GlobalKey<FormState>();
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change App PIN'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: currentCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 8,
                decoration: const InputDecoration(
                  labelText: 'Current PIN',
                  counterText: '',
                ),
                validator: Validators.pin,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: newCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'New PIN (4 or 6 digits)',
                  counterText: '',
                ),
                maxLength: 6,
                validator: Validators.pinChoice,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: confirmCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'Confirm New PIN',
                  counterText: '',
                ),
                validator: (v) =>
                    v != newCtrl.text ? 'PINs do not match' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('Update PIN'),
          ),
        ],
      ),
    );

    final currentPin = currentCtrl.text;
    final newPin = newCtrl.text;
    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();

    if (submitted != true || !mounted) return;
    final ok = await context.read<SecurityProvider>().changePin(
          currentPin: currentPin,
          newPin: newPin,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'App PIN updated successfully.'
              : 'Current PIN was incorrect.',
        ),
      ),
    );
  }

  Future<void> _clearAllData() async {
    final authed = await AuthPromptDialog.verify(
      context,
      title: 'Authentication Required',
      subtitle: 'Verify your identity before clearing the database.',
    );
    if (!authed) return;
    if (!mounted) return;

    final confirmed = await ConfirmDeleteDialog.show(
      context,
      title: 'Clear All Facility Data?',
      message:
          'This will permanently erase all facility details, office bearers, members, holidays, events, other facilities, and stored photos. This cannot be undone unless you have a backup.',
      confirmLabel: 'Erase All',
    );
    if (!confirmed) return;
    if (!mounted) return;

    final database = context.read<DatabaseHelper>();
    final mediaStorage = context.read<MediaStorageService>();
    await database.clearAllUserData();
    await mediaStorage.clearAllMedia();
    await _reloadAllModules();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local facility data cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final security = context.watch<SecurityProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Appearance',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'App Theme',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                        label: Text('System'),
                      ),
                    ],
                    selected: {themeProvider.themeMode},
                    onSelectionChanged: (selection) {
                      themeProvider.setThemeMode(selection.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Security & Privacy',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.pin_outlined),
                  title: const Text('Change App PIN'),
                  subtitle: const Text('Choose a new 4- or 6-digit PIN'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _changePin,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint_rounded),
                  title: const Text('Biometric Unlock'),
                  subtitle: Text(
                    security.biometricAvailable
                        ? 'Use fingerprint or device biometrics'
                        : 'Biometrics not available on this device',
                  ),
                  value: security.biometricEnabled,
                  onChanged: security.biometricAvailable
                      ? (val) => security.setBiometricEnabled(val)
                      : null,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.timer_outlined),
                  title: const Text('Auto-Lock Inactivity Timeout'),
                  trailing: DropdownButton<int>(
                    value: security.autoLockMinutes,
                    underline: const SizedBox.shrink(),
                    items: AppConstants.autoLockTimeoutOptionsMinutes
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(m == 0 ? 'Immediate' : '$m min'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) security.setAutoLockMinutes(val);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('Lock App Now'),
                  onTap: security.lockApp,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Data & Backups',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Backup & Restore'),
                  subtitle: const Text(
                    'Save a protected copy or restore your information',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const BackupRestoreScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever_outlined,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    'Clear All Data',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  subtitle: const Text(
                    'Remove saved facility information and photos from this device',
                  ),
                  onTap: _clearAllData,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'About',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Your Data & Privacy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PrivacyPolicyScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text(AppConstants.appName),
                  subtitle: Text(
                    'Version ${AppConstants.appVersion} (Build ${AppConstants.buildNumber}) • 100% Offline',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
