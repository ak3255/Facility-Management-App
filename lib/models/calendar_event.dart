import '../core/utils/date_utils.dart';

class CalendarEvent {
  const CalendarEvent({
    this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String title;
  final DateTime date;
  final String time; // Stored as HH:mm (24h) or display format
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isUpcoming => AppDateUtils.isUpcomingOrToday(date);

  CalendarEvent copyWith({
    int? id,
    String? title,
    DateTime? date,
    String? time,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'date': AppDateUtils.toIsoDate(date),
      'time': time,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory CalendarEvent.fromMap(Map<String, dynamic> map) {
    return CalendarEvent(
      id: map['id'] as int?,
      title: map['title'] as String,
      date: AppDateUtils.parseIsoDate(map['date'] as String),
      time: map['time'] as String,
      description: (map['description'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
