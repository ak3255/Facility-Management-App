enum OfficeBearerRole {
  president('President'),
  secretary('Secretary'),
  jcmMember('JCM Member');

  const OfficeBearerRole(this.label);
  final String label;

  static OfficeBearerRole fromLabel(String value) {
    return OfficeBearerRole.values.firstWhere(
      (role) => role.label.toLowerCase() == value.trim().toLowerCase(),
      orElse: () => OfficeBearerRole.jcmMember,
    );
  }
}

class OfficeBearer {
  const OfficeBearer({
    this.id,
    required this.role,
    required this.name,
    required this.mobile,
    required this.email,
    this.photoPath,
    required this.updatedAt,
  });

  final int? id;
  final OfficeBearerRole role;
  final String name;
  final String mobile;
  final String email;
  final String? photoPath;
  final DateTime updatedAt;

  OfficeBearer copyWith({
    int? id,
    OfficeBearerRole? role,
    String? name,
    String? mobile,
    String? email,
    String? photoPath,
    bool clearPhoto = false,
    DateTime? updatedAt,
  }) {
    return OfficeBearer(
      id: id ?? this.id,
      role: role ?? this.role,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'role': role.label,
      'name': name,
      'mobile': mobile,
      'email': email,
      'photo_path': photoPath,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory OfficeBearer.fromMap(Map<String, dynamic> map) {
    return OfficeBearer(
      id: map['id'] as int?,
      role: OfficeBearerRole.fromLabel(map['role'] as String),
      name: map['name'] as String,
      mobile: map['mobile'] as String,
      email: map['email'] as String,
      photoPath: map['photo_path'] as String?,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
