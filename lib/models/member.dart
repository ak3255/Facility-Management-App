class Member {
  const Member({
    this.id,
    required this.fullName,
    required this.mobile,
    required this.email,
    this.photoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String fullName;
  final String mobile;
  final String email;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Member copyWith({
    int? id,
    String? fullName,
    String? mobile,
    String? email,
    String? photoPath,
    bool clearPhoto = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Member(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'full_name': fullName,
      'mobile': mobile,
      'email': email,
      'photo_path': photoPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'] as int?,
      fullName: map['full_name'] as String,
      mobile: map['mobile'] as String,
      email: map['email'] as String,
      photoPath: map['photo_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
