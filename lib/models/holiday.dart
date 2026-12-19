import '../core/utils/date_utils.dart';

class Holiday {
  const Holiday({
    this.id,
    required this.name,
    required this.date,
    required this.description,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final DateTime date;
  final String description;
  final DateTime createdAt;

  int get year => date.year;
  int get month => date.month;

  bool get isUpcoming => AppDateUtils.isUpcomingOrToday(date);

  Holiday copyWith({
    int? id,
    String? name,
    DateTime? date,
    String? description,
    DateTime? createdAt,
  }) {
    return Holiday(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'date': AppDateUtils.toIsoDate(date),
      'year': date.year,
      'month': date.month,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Holiday.fromMap(Map<String, dynamic> map) {
    return Holiday(
      id: map['id'] as int?,
      name: map['name'] as String,
      date: AppDateUtils.parseIsoDate(map['date'] as String),
      description: (map['description'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
