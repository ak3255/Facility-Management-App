import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/backup_provider.dart';
import '../../../providers/event_provider.dart';
import '../../../providers/facility_provider.dart';
import '../../../providers/holiday_provider.dart';
import '../../../providers/member_provider.dart';
import '../../../providers/office_bearer_provider.dart';
import '../../../providers/other_facility_provider.dart';
import '../../widgets/auth_prompt_dialog.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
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

  Future<String?> _askPassphrase({required bool isExport}) async {
    final formKey = GlobalKey<FormState>();
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.enhanced_encryption_outlined, size: 32),
        title: Text(
          isExport ? 'Encrypt Backup File' : 'Decrypt Backup File',
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isExport
                    ? 'Enter a strong passphrase (at least 8 characters). You will need this exact passphrase to restore this backup.'
                    : 'Enter the passphrase used when this encrypted backup was created.',
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Backup Passphrase',
                ),
                validator: Validators.passphrase,
              ),
              if (isExport) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm Passphrase',
                  ),
                  validator: (v) => v != passCtrl.text
                      ? 'Passphrases do not match'
                      : null,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(ctx).pop(passCtrl.text);
              }
            },
            child: Text(isExport ? 'Create Backup' : 'Decrypt'),
          ),
        ],
      ),
    );
    passCtrl.dispose();
    confirmCtrl.dispose();
    return result;
  }

  Future<void> _createEncryptedBackup() async {
    final authed = await AuthPromptDialog.verify(
      context,
      title: 'Authentication Required',
      subtitle: 'Verify your identity before exporting an encrypted backup.',
    );
    if (!authed || !mounted) return;

    final passphrase = await _askPassphrase(isExport: true);
    if (passphrase == null || !mounted) return;

    final backupProvider = context.read<BackupProvider>();
    final bytes = await backupProvider.generateEncryptedBackup(passphrase);
    if (bytes == null || !mounted) {
      if (mounted && backupProvider.errorMessage != null) {
        _showMessage(backupProvider.errorMessage!, isError: true);
      }
      return;
    }

    final stamp = AppDateUtils.toIsoDate(DateTime.now());
    final fileName = 'facility_backup_$stamp.${AppConstants.backupExtension}';
    final savedPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Encrypted Backup',
      fileName: fileName,
      bytes: bytes,
    );

    if (!mounted) return;
    if (savedPath == null) {
      _showMessage('Backup save cancelled.');
      return;
    }

    // Some platforms return a path without writing `bytes` automatically.
    final outFile = File(savedPath);
    if (!await outFile.exists() || await outFile.length() == 0) {
      await outFile.writeAsBytes(bytes, flush: true);
    }

    await backupProvider.markBackupCompleted();
    if (mounted) {
      _showMessage('Encrypted backup saved successfully.');
    }
  }

  Future<void> _restoreEncryptedBackup() async {
    final authed = await AuthPromptDialog.verify(
      context,
      title: 'Authentication Required',
      subtitle: 'Verify your identity before restoring a backup.',
    );
    if (!authed || !mounted) return;

    final picked = await FilePicker.platform.pickFiles(
      dialogTitle: 'Select Encrypted Backup (.fmbak)',
      type: FileType.any,
      withData: true,
    );
    if (picked == null || picked.files.isEmpty || !mounted) return;

    final file = picked.files.single;
    final bytes = file.bytes ??
        (file.path != null ? await File(file.path!).readAsBytes() : null);
    if (bytes == null || !mounted) {
      _showMessage('Unable to read the selected backup file.', isError: true);
      return;
    }

    final passphrase = await _askPassphrase(isExport: false);
    if (passphrase == null || !mounted) return;

    final backupProvider = context.read<BackupProvider>();
    final inspected = await backupProvider.inspectBackup(
      encryptedBytes: bytes,
      passphrase: passphrase,
    );
    if (inspected == null || !mounted) {
      _showMessage(
        backupProvider.errorMessage ?? 'Could not decrypt backup.',
        isError: true,
      );
      return;
    }

    final meta = inspected.metadata;
    final countsSummary = meta.recordCounts.entries
        .map((e) => '• ${e.key}: ${e.value}')
        .join('\n');

    final confirmOverwrite = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.restore_page_outlined, size: 32),
        title: const Text('Overwrite Current Data?'),
        content: SingleChildScrollView(
          child: Text(
            'Restoring this backup will replace all current facility data and photos.\n\n'
            'Backup Date: ${AppDateUtils.formatDisplayDate(meta.createdAt)}\n'
            'App Version: ${meta.appVersion}\n\n'
            'Records in backup:\n$countsSummary',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Restore & Overwrite'),
          ),
        ],
      ),
    );

    if (confirmOverwrite != true || !mounted) return;

    final restored = await backupProvider.performRestore(inspected.payloadBytes);
    if (!mounted) return;
    if (restored) {
      await _reloadAllModules();
      if (mounted) {
        _showMessage('Backup restored! All data is available offline.');
      }
    } else {
      _showMessage(
        backupProvider.errorMessage ?? 'Restore failed.',
        isError: true,
      );
    }
  }

  Future<void> _exportUnencryptedJson() async {
    final warnConfirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Theme.of(ctx).colorScheme.error,
          size: 36,
        ),
        title: const Text('Unencrypted Data Warning'),
        content: const Text(
          'You are about to export personal contact numbers, emails, and facility records as an UNENCRYPTED JSON file.\n\n'
          'Anyone with access to that file can read all personal details. For full protection, use AES-256 Encrypted Backup (.fmbak) instead.\n\n'
          'Do you still want to proceed?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Export Unencrypted'),
          ),
        ],
      ),
    );
    if (warnConfirmed != true || !mounted) return;

    final authed = await AuthPromptDialog.verify(
      context,
      title: 'Authentication Required',
      subtitle: 'Verify your identity before exporting personal data.',
    );
    if (!authed || !mounted) return;

    final backupProvider = context.read<BackupProvider>();
    final bytes = await backupProvider.generateUnencryptedJsonExport();
    if (bytes == null || !mounted) return;

    final stamp = AppDateUtils.toIsoDate(DateTime.now());
    final savedPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Unencrypted JSON Export',
      fileName: 'facility_export_$stamp.json',
      bytes: bytes,
    );
    if (savedPath == null || !mounted) return;

    final outFile = File(savedPath);
    if (!await outFile.exists() || await outFile.length() == 0) {
      await outFile.writeAsBytes(bytes, flush: true);
    }
    if (mounted) {
      _showMessage('Unencrypted JSON export saved.');
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BackupProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Restore')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withAlpha(26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.shield_outlined,
                      color: colorScheme.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AES-256 Encrypted Portable Backups',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Includes facility details, office bearers, members, holidays, events, other facilities, metadata, and all stored photos inside an AES-256-GCM encrypted ZIP archive.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (provider.lastBackupAt != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Last encrypted backup: ${AppDateUtils.formatDisplayDate(provider.lastBackupAt!)} at ${AppDateUtils.formatShortTime(provider.lastBackupAt!)}',
                style: theme.textTheme.bodySmall,
              ),
            ),
          if (provider.isBusy) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 16),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Create Encrypted Backup',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Choose where to save a single .fmbak file protected by your backup passphrase.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed:
                          provider.isBusy ? null : _createEncryptedBackup,
                      icon: const Icon(Icons.backup_outlined),
                      label: const Text('Export Encrypted Backup (.fmbak)'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Restore From Backup',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Select an existing .fmbak file and enter its passphrase. You will be asked to confirm before replacing existing records.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed:
                          provider.isBusy ? null : _restoreEncryptedBackup,
                      icon: const Icon(Icons.restore_outlined),
                      label: const Text('Restore Encrypted Backup'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.warning_amber_rounded,
                color: colorScheme.error,
              ),
              title: const Text('Export Unencrypted JSON'),
              subtitle: const Text(
                'Plaintext export without photos (not recommended for sensitive contacts)',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: provider.isBusy ? null : _exportUnencryptedJson,
            ),
          ),
        ],
      ),
    );
  }
}
