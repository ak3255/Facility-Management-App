import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/utils/date_utils.dart';
import '../data/repositories/holiday_repository.dart';
import '../models/holiday.dart';

class HolidayProvider extends ChangeNotifier {
  HolidayProvider({required HolidayRepository repository})
      : _repository = repository;

  final HolidayRepository _repository;

  List<Holiday> _holidays = [];
  List<Holiday> _allHolidays = [];
  List<int> _availableYears = [];
  int _selectedYear = DateTime.now().year;
  int? _selectedMonth; // null = all months
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<Holiday> get holidays => List.unmodifiable(_holidays);
  List<Holiday> get allHolidays => List.unmodifiable(_allHolidays);
  List<int> get availableYears => List.unmodifiable(_availableYears);
  int get selectedYear => _selectedYear;
  int? get selectedMonth => _selectedMonth;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Holiday> get upcomingHolidays =>
      _allHolidays.where((h) => h.isUpcoming).take(5).toList();

  Future<void> loadHolidays() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final years = await _repository.getAvailableYears();
      final currentYear = DateTime.now().year;
      final yearSet = <int>{currentYear, _selectedYear, ...years};
      _availableYears = yearSet.toList()..sort((a, b) => b.compareTo(a));

      _allHolidays = await _repository.getHolidays();
      _holidays = await _repository.getHolidays(
        year: _selectedYear,
        month: _selectedMonth,
        query: _searchQuery,
      );
    } catch (_) {
      _errorMessage = 'Unable to load holiday list.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setYear(int year) async {
    _selectedYear = year;
    await loadHolidays();
  }

  Future<void> setMonth(int? month) async {
    _selectedMonth = month;
    await loadHolidays();
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    await loadHolidays();
  }

  Future<bool> saveHoliday({
    Holiday? existing,
    required String name,
    required DateTime date,
    required String description,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final normalizedDate = AppDateUtils.dateOnly(date);
      final record = Holiday(
        id: existing?.id,
        name: name.trim(),
        date: normalizedDate,
        description: description.trim(),
        createdAt: existing?.createdAt ?? DateTime.now(),
      );
      if (existing?.id == null) {
        await _repository.insert(record);
      } else {
        await _repository.update(record);
      }
      _selectedYear = normalizedDate.year;
      await loadHolidays();
      return true;
    } catch (_) {
      _errorMessage = 'Failed to save holiday.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteHoliday(Holiday holiday) async {
    if (holiday.id == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.delete(holiday.id!);
      await loadHolidays();
      return true;
    } catch (_) {
      _errorMessage = 'Failed to delete holiday.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Imports holidays from JSON (`[{"name": "...", "date": "YYYY-MM-DD", "description": "..."}]`)
  /// or CSV (`name,date,description` with optional header).
  Future<int> importHolidaysFromFileContent(
    String content, {
    required bool isJson,
  }) async {
    final now = DateTime.now();
    final parsed = <Holiday>[];

    if (isJson) {
      final decoded = jsonDecode(content);
      if (decoded is! List) {
        throw const FormatException('JSON file must contain an array of holidays.');
      }
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        final name = (item['name'] as String?)?.trim() ?? '';
        final dateStr = (item['date'] as String?)?.trim() ?? '';
        if (name.isEmpty || dateStr.isEmpty) continue;
        final date = AppDateUtils.parseIsoDate(dateStr);
        parsed.add(
          Holiday(
            name: name,
            date: date,
            description: (item['description'] as String?)?.trim() ?? '',
            createdAt: now,
          ),
        );
      }
    } else {
      final lines = const LineSplitter().convert(content);
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        final parts = line.split(',');
        if (parts.length < 2) continue;
        final first = parts[0].trim();
        final second = parts[1].trim();
        if (i == 0 &&
            first.toLowerCase() == 'name' &&
            second.toLowerCase() == 'date') {
          continue;
        }
        final date = AppDateUtils.parseIsoDate(second);
        final desc = parts.length > 2 ? parts.sublist(2).join(',').trim() : '';
        parsed.add(
          Holiday(
            name: first,
            date: date,
            description: desc,
            createdAt: now,
          ),
        );
      }
    }

    if (parsed.isEmpty) {
      throw const FormatException('No valid holiday rows found in file.');
    }

    await _repository.insertBatch(parsed);
    await loadHolidays();
    return parsed.length;
  }
}
