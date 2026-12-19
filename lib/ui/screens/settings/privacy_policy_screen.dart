import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        Icons.wifi_off_rounded,
        'Your information stays on this device',
        'Facility details and contacts are saved on this device. The app does not send them to an online account.',
      ),
      (
        Icons.fingerprint_rounded,
        'App lock',
        'Use your PIN, or fingerprint if enabled, to open the app. It can lock automatically when you leave it unattended.',
      ),
      (
        Icons.folder_outlined,
        'Photos stay with the app',
        'Photos you add are kept in the app on this device.',
      ),
      (
        Icons.backup_outlined,
        'Backups are password-protected',
        'A backup includes your saved information and photos. You will need its password to restore it, so keep the password safe.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Your Data & Privacy')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final item in items) ...[
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: CircleAvatar(child: Icon(item.$1)),
                title: Text(
                  item.$2,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(item.$3),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline_rounded),
              title: Text('Moving to a new device?'),
              subtitle: Text(
                'Use Backup & Restore before uninstalling the app or changing devices. Without a backup, saved information may not be recoverable.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
