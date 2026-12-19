class FacilityCategory {
  const FacilityCategory({
    this.id,
    required this.name,
    required this.isDefault,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final bool isDefault;
  final DateTime createdAt;

  FacilityCategory copyWith({
    int? id,
    String? name,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return FacilityCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'is_default': isDefault ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FacilityCategory.fromMap(Map<String, dynamic> map) {
    return FacilityCategory(
      id: map['id'] as int?,
      name: map['name'] as String,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
