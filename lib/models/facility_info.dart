class FacilityInfo {
  const FacilityInfo({
    this.id,
    required this.name,
    this.photoPath,
    required this.description,
    this.address,
    this.contactInfo,
    required this.updatedAt,
  });

  final int? id;
  final String name;
  final String? photoPath;
  final String description;
  final String? address;
  final String? contactInfo;
  final DateTime updatedAt;

  FacilityInfo copyWith({
    int? id,
    String? name,
    String? photoPath,
    bool clearPhoto = false,
    String? description,
    String? address,
    String? contactInfo,
    DateTime? updatedAt,
  }) {
    return FacilityInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      description: description ?? this.description,
      address: address ?? this.address,
      contactInfo: contactInfo ?? this.contactInfo,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'photo_path': photoPath,
      'description': description,
      'address': address,
      'contact_info': contactInfo,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory FacilityInfo.fromMap(Map<String, dynamic> map) {
    return FacilityInfo(
      id: map['id'] as int?,
      name: map['name'] as String,
      photoPath: map['photo_path'] as String?,
      description: map['description'] as String,
      address: map['address'] as String?,
      contactInfo: map['contact_info'] as String?,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
