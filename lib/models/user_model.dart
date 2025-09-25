class UserModel {
  final String? id;
  final String email;
  final String name;
  final String? lastName;
  final String? phone;
  final String? photoUrl;
  final String? bio;
  final DateTime? birthDate;
  final String? gender;
  final String status;
  final String role;
  final bool emailVerified;
  final bool phoneVerified;
  final DateTime? lastLogin;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  UserModel({
    this.id,
    required this.email,
    required this.name,
    this.lastName,
    this.phone,
    this.photoUrl,
    this.bio,
    this.birthDate,
    this.gender,
    this.status = 'active',
    this.role = 'user',
    this.emailVerified = false,
    this.phoneVerified = false,
    this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      lastName: json['last_name'],
      phone: json['phone'],
      photoUrl: json['photo_url'],
      bio: json['bio'],
      birthDate: json['birth_date'] != null 
          ? DateTime.parse(json['birth_date']) 
          : null,
      gender: json['gender'],
      status: json['status'] ?? 'active',
      role: json['role'] ?? 'user',
      emailVerified: json['email_verified'] ?? false,
      phoneVerified: json['phone_verified'] ?? false,
      lastLogin: json['last_login'] != null 
          ? DateTime.parse(json['last_login']) 
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null 
          ? DateTime.parse(json['deleted_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'last_name': lastName,
      'phone': phone,
      'photo_url': photoUrl,
      'bio': bio,
      'birth_date': birthDate?.toIso8601String().split('T')[0],
      'gender': gender,
      'status': status,
      'role': role,
      'email_verified': emailVerified,
      'phone_verified': phoneVerified,
      'last_login': lastLogin?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? lastName,
    String? phone,
    String? photoUrl,
    String? bio,
    DateTime? birthDate,
    String? gender,
    String? status,
    String? role,
    bool? emailVerified,
    bool? phoneVerified,
    DateTime? lastLogin,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      status: status ?? this.status,
      role: role ?? this.role,
      emailVerified: emailVerified ?? this.emailVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      lastLogin: lastLogin ?? this.lastLogin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  String get fullName => '$name ${lastName ?? ''}'.trim();
  
  String get displayName {
    if (lastName != null && lastName!.isNotEmpty) {
      return fullName;
    }
    return name;
  }

  bool get isActive => status == 'active';
  bool get isAdmin => role == 'admin';
  bool get isModerator => role == 'moderator';
  bool get isVerified => emailVerified && phoneVerified;
}
