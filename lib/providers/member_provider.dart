import 'package:flutter/foundation.dart';

import '../data/repositories/member_repository.dart';
import '../models/member.dart';
import '../services/media_storage_service.dart';

class MemberProvider extends ChangeNotifier {
  MemberProvider({
    required MemberRepository repository,
    required MediaStorageService mediaStorage,
  })  : _repository = repository,
        _mediaStorage = mediaStorage;

  final MemberRepository _repository;
  final MediaStorageService _mediaStorage;

  List<Member> _members = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Member> get members => List.unmodifiable(_members);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  Future<void> loadMembers({String? query}) async {
    if (query != null) {
      _searchQuery = query;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _members = await _repository.getAllMembers(query: _searchQuery);
    } catch (_) {
      _errorMessage = 'Unable to load members directory.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    await loadMembers();
  }

  Future<bool> saveMember({
    Member? existing,
    required String fullName,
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
          categoryFolder: 'members',
        );
        if (oldPath != null && oldPath != photoPath) {
          await _mediaStorage.deleteImage(oldPath);
        }
      }

      final now = DateTime.now();
      final record = Member(
        id: existing?.id,
        fullName: fullName.trim(),
        mobile: mobile.trim(),
        email: email.trim(),
        photoPath: photoPath,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );

      if (existing?.id == null) {
        await _repository.insert(record);
      } else {
        await _repository.update(record);
      }
      _members = await _repository.getAllMembers(query: _searchQuery);
      return true;
    } catch (_) {
      _errorMessage = 'Failed to save member.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteMember(Member member) async {
    if (member.id == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _mediaStorage.deleteImage(member.photoPath);
      await _repository.delete(member.id!);
      _members = await _repository.getAllMembers(query: _searchQuery);
      return true;
    } catch (_) {
      _errorMessage = 'Failed to delete member.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
