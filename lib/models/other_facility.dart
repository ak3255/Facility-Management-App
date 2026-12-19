class OtherFacility {
  const OtherFacility({
    this.id,
    required this.categoryId,
    this.categoryName,
    required this.name,
    this.photoPath,
    required this.description,
    this.location,
    this.contactPerson,
    this.contactNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int categoryId;
  final String? categoryName;
  final String name;
  final String? photoPath;
  final String description;
  final String? location;
  final String? contactPerson;
  final String? contactNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  OtherFacility copyWith({
    int? id,
    int? categoryId,
    String? categoryName,
    String? name,
    String? photoPath,
    bool clearPhoto = false,
    String? description,
    String? location,
    String? contactPerson,
    String? contactNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OtherFacility(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      name: name ?? this.name,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      description: description ?? this.description,
      location: location ?? this.location,
      contactPerson: contactPerson ?? this.contactPerson,
      contactNumber: contactNumber ?? this.contactNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'category_id': categoryId,
      'name': name,
      'photo_path': photoPath,
      'description': description,
      'location': location,
      'contact_person': contactPerson,
      'contact_number': contactNumber,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory OtherFacility.fromMap(Map<String, dynamic> map) {
    return OtherFacility(
      id: map['id'] as int?,
      categoryId: map['category_id'] as int,
      categoryName: map['category_name'] as String?,
      name: map['name'] as String,
      photoPath: map['photo_path'] as String?,
      description: map['description'] as String,
      location: map['location'] as String?,
      contactPerson: map['contact_person'] as String?,
      contactNumber: map['contact_number'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
