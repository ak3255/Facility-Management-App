import 'package:flutter/foundation.dart';

import '../data/repositories/facility_repository.dart';
import '../models/facility_info.dart';
import '../services/media_storage_service.dart';

class FacilityProvider extends ChangeNotifier {
  FacilityProvider({
    required FacilityRepository repository,
    required MediaStorageService mediaStorage,
  })  : _repository = repository,
        _mediaStorage = mediaStorage;

  final FacilityRepository _repository;
  final MediaStorageService _mediaStorage;

  FacilityInfo? _facility;
  bool _isLoading = false;
  String? _errorMessage;

  FacilityInfo? get facility => _facility;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadFacility() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _facility = await _repository.getFacilityInfo();
    } catch (e) {
      _errorMessage = 'Unable to load facility information.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveFacility({
    required String name,
    required String description,
    String? address,
    String? contactInfo,
    String? newLocalPhotoSourcePath,
    bool removeExistingPhoto = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      String? photoPath = _facility?.photoPath;
      if (removeExistingPhoto) {
        await _mediaStorage.deleteImage(photoPath);
        photoPath = null;
      } else if (newLocalPhotoSourcePath != null) {
        final oldPath = photoPath;
        photoPath = await _mediaStorage.saveImageToPrivateStorage(
          newLocalPhotoSourcePath,
          categoryFolder: 'facility',
        );
        if (oldPath != null && oldPath != photoPath) {
          await _mediaStorage.deleteImage(oldPath);
        }
      }

      final model = FacilityInfo(
        id: _facility?.id,
        name: name.trim(),
        photoPath: photoPath,
        description: description.trim(),
        address: address?.trim().isEmpty == true ? null : address?.trim(),
        contactInfo:
            contactInfo?.trim().isEmpty == true ? null : contactInfo?.trim(),
        updatedAt: DateTime.now(),
      );
      _facility = await _repository.saveFacilityInfo(model);
      return true;
    } catch (_) {
      _errorMessage = 'Could not save facility information.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteFacility() async {
    final current = _facility;
    if (current?.id == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _mediaStorage.deleteImage(current!.photoPath);
      await _repository.deleteFacilityInfo(current.id!);
      _facility = null;
      return true;
    } catch (_) {
      _errorMessage = 'Could not delete facility information.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
