import 'package:flutter/foundation.dart';

import '../data/repositories/office_bearer_repository.dart';
import '../models/office_bearer.dart';
import '../services/media_storage_service.dart';

class OfficeBearerProvider extends ChangeNotifier {
  OfficeBearerProvider({
    required OfficeBearerRepository repository,
    required MediaStorageService mediaStorage,
  })  : _repository = repository,
        _mediaStorage = mediaStorage;

  final OfficeBearerRepository _repository;
  final MediaStorageService _mediaStorage;

  List<OfficeBearer> _bearers = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<OfficeBearer> get bearers => List.unmodifiable(_bearers);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadBearers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _bearers = await _repository.getAllOfficeBearers();
    } catch (error, stackTrace) {
      debugPrint('Unable to load office bearers: $error\n$stackTrace');
      _errorMessage = 'Unable to load office bearers.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveBearer({
    OfficeBearer? existing,
    required OfficeBearerRole role,
    required String name,
    required String mobile,
    required String email,
    String? newLocalPhotoSourcePath,
    bool removeExistingPhoto = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      String? photoPath = existing?.photoPath;
      if (removeExistingPhoto) {
        await _mediaStorage.deleteImage(photoPath);
        photoPath = null;
      } else if (newLocalPhotoSourcePath != null) {
        final oldPath = photoPath;
        photoPath = await _mediaStorage.saveImageToPrivateStorage(
          newLocalPhotoSourcePath,
          categoryFolder: 'office_bearers',
        );
        if (oldPath != null && oldPath != photoPath) {
          await _mediaStorage.deleteImage(oldPath);
        }
      }

      final record = OfficeBearer(
        id: existing?.id,
        role: role,
        name: name.trim(),
        mobile: mobile.trim(),
        email: email.trim(),
        photoPath: photoPath,
        updatedAt: DateTime.now(),
      );

      if (existing?.id == null) {
        await _repository.insert(record);
      } else {
        await _repository.update(record);
      }
      _bearers = await _repository.getAllOfficeBearers();
      return true;
    } catch (_) {
      _errorMessage = 'Failed to save office bearer.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteBearer(OfficeBearer bearer) async {
    if (bearer.id == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _mediaStorage.deleteImage(bearer.photoPath);
      await _repository.delete(bearer.id!);
      _bearers = await _repository.getAllOfficeBearers();
      return true;
    } catch (_) {
      _errorMessage = 'Failed to delete office bearer.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
