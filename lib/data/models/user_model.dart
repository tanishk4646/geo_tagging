
class UserModel {
  final String? id;
  final String email;
  final String? role;
  final String? name;
  final String? phoneNumber;
  final String? profilePhoto;
  final String? bio;
  final String? organization;
  final String? location;
  final bool? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLogin;
  final int? totalTreesSurveyed;

  UserModel({
    this.id,
    required this.email,
    this.role,
    this.name,
    this.phoneNumber,
    this.profilePhoto,
    this.bio,
    this.organization,
    this.location,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.lastLogin,
    this.totalTreesSurveyed,
  });

  /// Create UserModel from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString(),
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString(),
      name: json['name']?.toString(),
      phoneNumber:
          json['phone_number']?.toString(), // Note: API uses snake_case
      profilePhoto: json['profile_photo'] as String?,
      bio: json['bio']?.toString(),
      organization: json['organization']?.toString(),
      location: json['location']?.toString(),
      isActive: json['is_active'] as bool?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      lastLogin: json['last_login'] != null
          ? DateTime.tryParse(json['last_login'].toString())
          : null,
      totalTreesSurveyed: json['total_trees_surveyed'] as int?,
    );
  }

  /// Convert UserModel to JSON
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'email': email,
      if (role != null) 'role': role,
      if (name != null) 'name': name,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (profilePhoto != null) 'profile_photo': profilePhoto,
      if (bio != null) 'bio': bio,
      if (organization != null) 'organization': organization,
      if (location != null) 'location': location,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (lastLogin != null) 'last_login': lastLogin!.toIso8601String(),
      if (totalTreesSurveyed != null)
        'total_trees_surveyed': totalTreesSurveyed,
    };
  }

  /// Create a copy with updated fields
  UserModel copyWith({
    String? id,
    String? email,
    String? role,
    String? name,
    String? phoneNumber,
    String? profilePhoto,
    String? bio,
    String? organization,
    String? location,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLogin,
    int? totalTreesSurveyed,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      role: role ?? this.role,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      bio: bio ?? this.bio,
      organization: organization ?? this.organization,
      location: location ?? this.location,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLogin: lastLogin ?? this.lastLogin,
      totalTreesSurveyed: totalTreesSurveyed ?? this.totalTreesSurveyed,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, name: $name, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.id == id &&
        other.email == email &&
        other.name == name;
  }

  @override
  int get hashCode => id.hashCode ^ email.hashCode ^ name.hashCode;
}
