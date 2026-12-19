import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';

class MediaStorageService {
  MediaStorageService({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;
  Directory? _cachedDocsDir;

  Future<Directory> getAppDocsDirectory() async {
    _cachedDocsDir ??= await getApplicationDocumentsDirectory();
    return _cachedDocsDir!;
  }

  Future<Directory> getMediaRootDirectory() async {
    final docsDir = await getAppDocsDirectory();
    final mediaDir = Directory(p.join(docsDir.path, AppConstants.mediaRootFolder));
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }
    return mediaDir;
  }

  /// Copies a user-selected image into the app's private storage directory
  /// and returns a portable relative path (e.g. `facility_media/members/<uuid>.jpg`).
  Future<String> saveImageToPrivateStorage(
    String sourcePath, {
    required String categoryFolder,
  }) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw const FileSystemException('Selected image file could not be found.');
    }

    final mediaRoot = await getMediaRootDirectory();
    final targetFolder = Directory(p.join(mediaRoot.path, categoryFolder));
    if (!await targetFolder.exists()) {
      await targetFolder.create(recursive: true);
    }

    final ext = p.extension(sourcePath).toLowerCase();
    final safeExt = ext.isNotEmpty && ext.length <= 5 ? ext : '.jpg';
    final fileName = '${_uuid.v4()}$safeExt';
    final destPath = p.join(targetFolder.path, fileName);

    await sourceFile.copy(destPath);
    return p.posix.join(AppConstants.mediaRootFolder, categoryFolder, fileName);
  }

  /// Resolves a stored relative path (or legacy absolute path) to a [File].
  Future<File?> resolveImageFile(String? storedPath) async {
    if (storedPath == null || storedPath.trim().isEmpty) return null;
    final docsDir = await getAppDocsDirectory();

    final candidate = p.isAbsolute(storedPath)
        ? File(storedPath)
        : File(p.joinAll([docsDir.path, ...storedPath.split('/')]));

    if (await candidate.exists()) {
      return candidate;
    }
    return null;
  }

  Future<void> deleteImage(String? storedPath) async {
    final file = await resolveImageFile(storedPath);
    if (file != null && await file.exists()) {
      await file.delete();
    }
  }

  Future<void> clearAllMedia() async {
    final mediaRoot = await getMediaRootDirectory();
    if (await mediaRoot.exists()) {
      await mediaRoot.delete(recursive: true);
    }
    await mediaRoot.create(recursive: true);
  }
}
