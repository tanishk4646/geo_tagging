

import 'dart:convert';
import 'dart:typed_data'; // ✅ REQUIRED for Uint8List
enum SyncStatus { pending, synced }

class TreeModel {
  int? id; // local db id
  String? serverId;
  String? userId;
  String species;
  String age;
  String condition;
  String notes;
  double latitude;
  double longitude;
  String photoPath;
  Uint8List? photoBlob;        // ✅ NEW: BLOB for images (fixes CursorWindow crash)
  String? photoUrl;            // ✅ NEW: Small filename only
  // Optional backend fields
  double? diameter;
  double? height;
  String? locationName;
  String? health;
  DateTime? createdAt;
  DateTime? updatedAt;
  SyncStatus status;

  TreeModel({
    this.id,
    this.serverId,
    this.userId,
    required this.species,
    this.age = '',
    this.condition = '',
    this.notes = '',
    required this.latitude,
    required this.longitude,
    required this.photoPath,
    this.photoBlob,              // ✅ NEW
    this.photoUrl,               // ✅ NEW
    this.diameter,
    this.height,
    this.locationName,
    this.health,
    this.createdAt,
    this.updatedAt,
    this.status = SyncStatus.pending,
  }) {
    createdAt ??= DateTime.now();
    updatedAt ??= DateTime.now();
  }

  // ✅ UPDATED: Include NEW BLOB fields
  Map<String, dynamic> toMapForDB() {
    return {
      'id': id,
      'serverId': serverId,
      'userId': userId,
      'species': species,
      'age': age,
      'condition': condition,
      'notes': notes,
      'latitude': latitude,
      'longitude': longitude,
      'photoPath': photoPath,
      'photoBlob': photoBlob,      // ✅ NEW: Store as BLOB
      'photoUrl': photoUrl,        // ✅ NEW: Small filename
      'diameter': diameter,
      'height': height,
      'locationName': locationName,
      'health': health,
      'status': status.toString().split('.').last,  // ✅ TEXT not index
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  // ✅ UPDATED: Handle NEW BLOB fields from DB
  factory TreeModel.fromMapDB(Map<String, dynamic> map) {
    return TreeModel(
      id: map['id'] as int?,
      serverId: map['serverId']?.toString(),
      userId: map['userId']?.toString(),
      species: map['species']?.toString() ?? '',
      age: map['age']?.toString() ?? '',
      condition: map['condition']?.toString() ?? '',
      notes: map['notes']?.toString() ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      photoPath: map['photoPath']?.toString() ?? '',
      photoBlob: map['photoBlob'] as Uint8List?,    // ✅ NEW: Load BLOB
      photoUrl: map['photoUrl']?.toString(),        // ✅ NEW: Load filename
      diameter: (map['diameter'] as num?)?.toDouble(),
      height: (map['height'] as num?)?.toDouble(),
      locationName: map['locationName']?.toString(),
      health: map['health']?.toString(),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt']) ?? DateTime.now()
          : DateTime.now(),
      status: _parseStatus(map['status']?.toString() ?? 'pending'),
    );
  }

  // ✅ Helper to parse status TEXT from DB
  static SyncStatus _parseStatus(String statusStr) {
    switch (statusStr.toLowerCase()) {
      case 'synced':
        return SyncStatus.synced;
      case 'pending':
      default:
        return SyncStatus.pending;
    }
  }

  // Deprecated / backward-compatible aliases
  Map<String, dynamic> toMap() => toMapForDB();
  factory TreeModel.fromMap(Map<String, dynamic> map) => TreeModel.fromMapDB(map);

  // JSON serialization for network (exclude internal BLOB fields)
  Map<String, dynamic> toJson() => {
    'serverId': serverId,
    'userId': userId,
    'species': species,
    'age': age,
    'condition': condition,
    'notes': notes,
    'latitude': latitude,
    'longitude': longitude,
    'photoPath': photoPath,
    'photoUrl': photoUrl ?? photoPath,  // ✅ Use photoUrl if available
    'diameter': diameter,
    'height': height,
    'locationName': locationName,
    'health': health,
  };


  // ✅ UPDATED: Handle server response with photoUrl base64 safely
  factory TreeModel.fromJson(Map<String, dynamic> json) {
    final rawUrl = json['photo_url']?.toString() ?? '';
    final isDataUrl = rawUrl.startsWith('data:image'); // base64 inline

    // For data URLs, do NOT store the full base64 in DB.
    // You can later decode and save to a file and update photoPath if needed.
    final safePhotoPath = isDataUrl ? '' : rawUrl;
    final safePhotoUrl  = isDataUrl ? 'inline_base64' : rawUrl;

    return TreeModel(
      serverId: json['id']?.toString() ?? json['serverId']?.toString(),
      userId: json['surveyor_id']?.toString() ?? json['userId']?.toString(),
      species: json['species']?.toString() ?? '',
      age: json['age']?.toString() ?? '',
      condition: json['condition']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? '') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '') ?? 0.0,
      photoPath: safePhotoPath,        // ❌ no base64 here
      photoBlob: null,                 // will be filled only if you decode & store
      photoUrl: safePhotoUrl,          // short marker or URL, never base64
      diameter: (json['diameter'] as num?)?.toDouble(),
      height: (json['height'] as num?)?.toDouble(),
      locationName: json['location_name']?.toString(),
      health: json['health']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'])
          : null,
      status: SyncStatus.synced,       // All from server are synced
    );
  }

  @override
  String toString() {
    return 'TreeModel(id: $id, serverId: $serverId, species: $species, status: $status)';
  }
}
