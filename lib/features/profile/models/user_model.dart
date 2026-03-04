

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

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String?,
      email: json['email'] as String,
      role: json['role'] as String?,
      name: json['name'] as String?,
      phoneNumber: json['phone_number'] as String?,
      profilePhoto: (json['profile_photo'] ?? json['photo_url']) as String?,
      bio: json['bio'] as String?,
      organization: json['organization'] as String?,
      location: json['location'] as String?,
      isActive: json['is_active'] as bool?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      lastLogin: json['last_login'] != null ? DateTime.parse(json['last_login']) : null,
      totalTreesSurveyed: json['total_trees_surveyed'] != null
          ? int.tryParse(json['total_trees_surveyed'].toString())
          : null,
    );
  }
}