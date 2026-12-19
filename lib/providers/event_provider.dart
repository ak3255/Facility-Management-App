import 'package:flutter/foundation.dart';

import '../core/utils/date_utils.dart';
import '../data/repositories/event_repository.dart';
import '../models/calendar_event.dart';

class EventProvider extends ChangeNotifier {
  EventProvider({required EventRepository repository})
      : _repository = repository;

  final EventRepository _repository;

  List<CalendarEvent> _events = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CalendarEvent> get events => List.unmodifiable(_events);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<CalendarEvent> get upcomingEvents =>
      _events.where((e) => e.isUpcoming).take(6).toList();

  List<CalendarEvent> eventsForDay(DateTime day) {
    final target = AppDateUtils.dateOnly(day);
    return _events
        .where((e) => AppDateUtils.dateOnly(e.date) == target)
        .toList();
  }

  Future<void> loadEvents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _events = await _repository.getAllEvents();
    } catch (_) {
      _errorMessage = 'Unable to load calendar events.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveEvent({
    CalendarEvent? existing,
    required String title,
    required DateTime date,
    required String time,
    required String description,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final now = DateTime.now();
      final record = CalendarEvent(
        id: existing?.id,
        title: title.trim(),
        date: AppDateUtils.dateOnly(date),
        time: time.trim(),
        description: description.trim(),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );
      if (existing?.id == null) {
        await _repository.insert(record);
      } else {
        await _repository.update(record);
      }
      _events = await _repository.getAllEvents();
      return true;
    } catch (_) {
      _errorMessage = 'Failed to save event.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteEvent(CalendarEvent event) async {
    if (event.id == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.delete(event.id!);
      _events = await _repository.getAllEvents();
      return true;
    } catch (_) {
      _errorMessage = 'Failed to delete event.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
