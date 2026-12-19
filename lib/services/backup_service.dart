import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../core/constants/app_constants.dart';
import '../data/database/database_helper.dart';
import '../data/database/database_schema.dart';
import '../models/backup_metadata.dart';
import 'media_storage_service.dart';

class BackupException implements Exception {
  BackupException(this.message);
  final String message;

  @override
  String toString() => message;
}

class BackupInspectResult {
  const BackupInspectResult({
    required this.metadata,
    required this.payloadBytes,
  });

  final BackupMetadata metadata;
  final Uint8List payloadBytes;
}

class BackupService {
  BackupService({
    required DatabaseHelper dbHelper,
    required MediaStorageService mediaStorage,
  })  : _dbHelper = dbHelper,
        _mediaStorage = mediaStorage;

  final DatabaseHelper _dbHelper;
  final MediaStorageService _mediaStorage;

  static const String _magicHeader = 'FMBAK1';
  static const int _saltLength = 16;
  static const int _nonceLength = 12;
  static const int _macLength = 16;
  static const int _pbkdf2Iterations = 100000;

  final Pbkdf2 _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _pbkdf2Iterations,
    bits: 256,
  );
  final AesGcm _aesGcm = AesGcm.with256bits();

  /// Exports all facility data and photos into an AES-256-GCM encrypted ZIP container.
  Future<Uint8List> createEncryptedBackupBytes({
    required String passphrase,
  }) async {
    if (passphrase.length < 8) {
      throw BackupException('Passphrase must be at least 8 characters.');
    }

    final db = await _dbHelper.database;
    final facilityInfo = await db.query(DatabaseSchema.tableFacilityInfo);
    final officeBearers = await db.query(DatabaseSchema.tableOfficeBearers);
    final members = await db.query(DatabaseSchema.tableMembers);
    final holidays = await db.query(DatabaseSchema.tableHolidays);
    final events = await db.query(DatabaseSchema.tableCalendarEvents);
    final categories = await db.query(DatabaseSchema.tableFacilityCategories);
    final otherFacilities = await db.query(DatabaseSchema.tableOtherFacilities);

    final recordCounts = <String, int>{
      DatabaseSchema.tableFacilityInfo: facilityInfo.length,
      DatabaseSchema.tableOfficeBearers: officeBearers.length,
      DatabaseSchema.tableMembers: members.length,
      DatabaseSchema.tableHolidays: holidays.length,
      DatabaseSchema.tableCalendarEvents: events.length,
      DatabaseSchema.tableFacilityCategories: categories.length,
      DatabaseSchema.tableOtherFacilities: otherFacilities.length,
    };

    final metadata = BackupMetadata(
      formatVersion: 1,
      appVersion: AppConstants.appVersion,
      schemaVersion: AppConstants.databaseSchemaVersion,
      createdAt: DateTime.now(),
      encrypted: true,
      recordCounts: recordCounts,
    );

    final dataPayload = {
      DatabaseSchema.tableFacilityInfo: facilityInfo,
      DatabaseSchema.tableOfficeBearers: officeBearers,
      DatabaseSchema.tableMembers: members,
      DatabaseSchema.tableHolidays: holidays,
      DatabaseSchema.tableCalendarEvents: events,
      DatabaseSchema.tableFacilityCategories: categories,
      DatabaseSchema.tableOtherFacilities: otherFacilities,
    };

    final archive = Archive();

    final manifestBytes = utf8.encode(jsonEncode(metadata.toJson()));
    archive.addFile(
      ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
    );

    final dataBytes = utf8.encode(jsonEncode(dataPayload));
    archive.addFile(ArchiveFile('data.json', dataBytes.length, dataBytes));

    // Bundle all referenced photos from private storage
    final photoPaths = <String>{
      for (final row in facilityInfo)
        if (row['photo_path'] is String &&
            (row['photo_path'] as String).isNotEmpty)
          row['photo_path'] as String,
      for (final row in officeBearers)
        if (row['photo_path'] is String &&
            (row['photo_path'] as String).isNotEmpty)
          row['photo_path'] as String,
      for (final row in members)
        if (row['photo_path'] is String &&
            (row['photo_path'] as String).isNotEmpty)
          row['photo_path'] as String,
      for (final row in otherFacilities)
        if (row['photo_path'] is String &&
            (row['photo_path'] as String).isNotEmpty)
          row['photo_path'] as String,
    };

    for (final storedPath in photoPaths) {
      final file = await _mediaStorage.resolveImageFile(storedPath);
      if (file != null && await file.exists()) {
        final bytes = await file.readAsBytes();
        final entryName = 'media/${_normalizeRelativePhotoPath(storedPath)}';
        archive.addFile(ArchiveFile(entryName, bytes.length, bytes));
      }
    }

    final zipBytes = ZipEncoder().encode(archive);
    if (zipBytes == null) {
      throw BackupException('Failed to encode backup archive.');
    }

    return _encryptBytes(Uint8List.fromList(zipBytes), passphrase);
  }

  /// Decrypts and inspects a backup file before wiping or overwriting current data.
  Future<BackupInspectResult> inspectEncryptedBackup({
    required Uint8List encryptedBytes,
    required String passphrase,
  }) async {
    final zipBytes = await _decryptBytes(encryptedBytes, passphrase);
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(zipBytes);
    } catch (_) {
      throw BackupException('Backup archive is corrupted or invalid.');
    }

    final manifestFile = archive.findFile('manifest.json');
    final dataFile = archive.findFile('data.json');
    if (manifestFile == null || dataFile == null) {
      throw BackupException('Backup file is missing required metadata or data.');
    }

    try {
      final manifestJson =
          jsonDecode(utf8.decode(manifestFile.content as List<int>))
              as Map<String, dynamic>;
      final metadata = BackupMetadata.fromJson(manifestJson);
      if (metadata.schemaVersion > AppConstants.databaseSchemaVersion) {
        throw BackupException(
          'Backup was created with a newer app schema (v${metadata.schemaVersion}). Please update the app first.',
        );
      }
      return BackupInspectResult(metadata: metadata, payloadBytes: zipBytes);
    } on BackupException {
      rethrow;
    } catch (_) {
      throw BackupException('Backup metadata could not be parsed.');
    }
  }

  /// Restores database rows and private media files from a verified decrypted ZIP payload.
  Future<void> restoreFromDecryptedZip(Uint8List zipBytes) async {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final dataFile = archive.findFile('data.json');
    if (dataFile == null) {
      throw BackupException('Backup archive does not contain data.json.');
    }

    final dataMap =
        jsonDecode(utf8.decode(dataFile.content as List<int>))
            as Map<String, dynamic>;

    // Restore media first into a clean private directory
    await _mediaStorage.clearAllMedia();
    final docsDir = await _mediaStorage.getAppDocsDirectory();
    for (final entry in archive.files) {
      if (!entry.isFile || !entry.name.startsWith('media/')) continue;
      final relPath = entry.name.substring('media/'.length);
      if (relPath.contains('..')) continue; // Prevent path traversal

      final targetFile = File(p.joinAll([docsDir.path, ...relPath.split('/')]));
      await targetFile.parent.create(recursive: true);
      await targetFile.writeAsBytes(entry.content as List<int>, flush: true);
    }

    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete(DatabaseSchema.tableOtherFacilities);
      await txn.delete(DatabaseSchema.tableFacilityCategories);
      await txn.delete(DatabaseSchema.tableCalendarEvents);
      await txn.delete(DatabaseSchema.tableHolidays);
      await txn.delete(DatabaseSchema.tableMembers);
      await txn.delete(DatabaseSchema.tableOfficeBearers);
      await txn.delete(DatabaseSchema.tableFacilityInfo);

      Future<void> insertRows(String table, {bool normalizePhoto = false}) async {
        final list = (dataMap[table] as List<dynamic>?) ?? const [];
        for (final item in list) {
          final row = Map<String, dynamic>.from(item as Map<String, dynamic>);
          if (normalizePhoto &&
              row['photo_path'] is String &&
              (row['photo_path'] as String).isNotEmpty) {
            row['photo_path'] =
                _normalizeRelativePhotoPath(row['photo_path'] as String);
          }
          await txn.insert(
            table,
            row,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      await insertRows(DatabaseSchema.tableFacilityInfo, normalizePhoto: true);
      await insertRows(DatabaseSchema.tableOfficeBearers, normalizePhoto: true);
      await insertRows(DatabaseSchema.tableMembers, normalizePhoto: true);
      await insertRows(DatabaseSchema.tableHolidays);
      await insertRows(DatabaseSchema.tableCalendarEvents);
      await insertRows(DatabaseSchema.tableFacilityCategories);
      await insertRows(DatabaseSchema.tableOtherFacilities, normalizePhoto: true);
    });

    await _dbHelper.ensureDefaultCategories();
  }

  /// Generates an unencrypted JSON snapshot of non-binary records (caller must warn user first).
  Future<Uint8List> exportUnencryptedJsonBytes() async {
    final db = await _dbHelper.database;
    final payload = {
      'exported_at': DateTime.now().toIso8601String(),
      'app_version': AppConstants.appVersion,
      'warning': 'Unencrypted personal data export',
      DatabaseSchema.tableFacilityInfo:
          await db.query(DatabaseSchema.tableFacilityInfo),
      DatabaseSchema.tableOfficeBearers:
          await db.query(DatabaseSchema.tableOfficeBearers),
      DatabaseSchema.tableMembers: await db.query(DatabaseSchema.tableMembers),
      DatabaseSchema.tableHolidays: await db.query(DatabaseSchema.tableHolidays),
      DatabaseSchema.tableCalendarEvents:
          await db.query(DatabaseSchema.tableCalendarEvents),
      DatabaseSchema.tableFacilityCategories:
          await db.query(DatabaseSchema.tableFacilityCategories),
      DatabaseSchema.tableOtherFacilities:
          await db.query(DatabaseSchema.tableOtherFacilities),
    };
    return Uint8List.fromList(
      utf8.encode(const JsonEncoder.withIndent('  ').convert(payload)),
    );
  }

  String _normalizeRelativePhotoPath(String storedPath) {
    final idx = storedPath.indexOf(AppConstants.mediaRootFolder);
    if (idx >= 0) {
      return storedPath.substring(idx).replaceAll('\\', '/');
    }
    return p.posix.join(
      AppConstants.mediaRootFolder,
      'restored',
      p.basename(storedPath),
    );
  }

  Future<Uint8List> _encryptBytes(
    Uint8List plainBytes,
    String passphrase,
  ) async {
    final random = Random.secure();
    final salt = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    final nonce = List<int>.generate(_nonceLength, (_) => random.nextInt(256));

    final key = await _pbkdf2.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );

    final secretBox = await _aesGcm.encrypt(
      plainBytes,
      secretKey: key,
      nonce: nonce,
    );

    final builder = BytesBuilder(copy: false)
      ..add(utf8.encode(_magicHeader))
      ..add(salt)
      ..add(secretBox.nonce)
      ..add(secretBox.mac.bytes)
      ..add(secretBox.cipherText);

    return builder.toBytes();
  }

  Future<Uint8List> _decryptBytes(
    Uint8List encryptedBytes,
    String passphrase,
  ) async {
    final headerBytes = utf8.encode(_magicHeader);
    final minLength =
        headerBytes.length + _saltLength + _nonceLength + _macLength;
    if (encryptedBytes.length <= minLength) {
      throw BackupException('Invalid or truncated backup file.');
    }

    final fileHeader = utf8.decode(
      encryptedBytes.sublist(0, headerBytes.length),
      allowMalformed: true,
    );
    if (fileHeader != _magicHeader) {
      throw BackupException('Unsupported backup file format.');
    }

    var offset = headerBytes.length;
    final salt = encryptedBytes.sublist(offset, offset + _saltLength);
    offset += _saltLength;
    final nonce = encryptedBytes.sublist(offset, offset + _nonceLength);
    offset += _nonceLength;
    final macBytes = encryptedBytes.sublist(offset, offset + _macLength);
    offset += _macLength;
    final cipherText = encryptedBytes.sublist(offset);

    final key = await _pbkdf2.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );

    try {
      final clear = await _aesGcm.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
        secretKey: key,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw BackupException(
        'Incorrect backup passphrase or the backup file has been modified.',
      );
    } catch (_) {
      throw BackupException('Failed to decrypt backup file.');
    }
  }
}
