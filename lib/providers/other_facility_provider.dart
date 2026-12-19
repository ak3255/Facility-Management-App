import 'package:flutter/foundation.dart';

import '../data/repositories/other_facility_repository.dart';
import '../models/facility_category.dart';
import '../models/other_facility.dart';
import '../services/media_storage_service.dart';

class OtherFacilityProvider extends ChangeNotifier {
  OtherFacilityProvider({
    required OtherFacilityRepository repository,
    required MediaStorageService mediaStorage,
  })  : _repository = repository,
        _mediaStorage = mediaStorage;

  final OtherFacilityRepository _repository;
  final MediaStorageService _mediaStorage;

  List<FacilityCategory> _categories = [];
  List<OtherFacility> _facilities = [];
  int? _selectedCategoryId;
  String _searchQuery = '';
  bool _isGridView = false;
  bool _isLoading = false;
  String? _errorMessage;

  List<FacilityCategory> get categories => List.unmodifiable(_categories);
  List<OtherFacility> get facilities => List.unmodifiable(_facilities);
  int? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get isGridView => _isGridView;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void toggleViewMode() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _categories = await _repository.getAllCategories();
      _facilities = await _repository.getFacilities(
        query: _searchQuery,
        categoryId: _selectedCategoryId,
      );
    } catch (error, stackTrace) {
      debugPrint('Unable to load other facilities: $error\n$stackTrace');
      _errorMessage = 'Unable to load other facilities.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setCategoryFilter(int? categoryId) async {
    _selectedCategoryId = categoryId;
    await loadAll();
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    await loadAll();
  }

  Future<FacilityCategory?> addCustomCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    try {
      final created = await _repository.insertCategory(trimmed);
      _categories = await _repository.getAllCategories();
      notifyListeners();
      return created;
    } catch (_) {
      _errorMessage = 'Category "$trimmed" already exists or could not be added.';
      notifyListeners();
      return null;
    }
  }

  Future<bool> saveFacility({
    OtherFacility? existing,
    required int categoryId,
    required String name,
    required String description,
    String? location,
    String? contactPerson,
    String? contactNumber,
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
          categoryFolder: 'other_facilities',
        );
        if (oldPath != null && oldPath != photoPath) {
          await _mediaStorage.deleteImage(oldPath);
        }
      }

      final now = DateTime.now();
      final record = OtherFacility(
        id: existing?.id,
        categoryId: categoryId,
        name: name.trim(),
        photoPath: photoPath,
        description: description.trim(),
        location: location?.trim().isEmpty == true ? null : location?.trim(),
        contactPerson:
            contactPerson?.trim().isEmpty == true ? null : contactPerson?.trim(),
        contactNumber:
            contactNumber?.trim().isEmpty == true ? null : contactNumber?.trim(),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );

      if (existing?.id == null) {
        await _repository.insertFacility(record);
      } else {
        await _repository.updateFacility(record);
      }
      await loadAll();
      return true;
    } catch (_) {
      _errorMessage = 'Failed to save facility.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteFacility(OtherFacility facility) async {
    if (facility.id == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _mediaStorage.deleteImage(facility.photoPath);
      await _repository.deleteFacility(facility.id!);
      await loadAll();
      return true;
    } catch (_) {
      _errorMessage = 'Failed to delete facility.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
