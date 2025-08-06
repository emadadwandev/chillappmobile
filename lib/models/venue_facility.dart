class VenueFacility {
  final String id;
  final String name;
  final String description;
  final String type; // 'stage', 'food', 'restroom', 'medical', 'merchandise', 'entrance', 'parking'
  final String typeName; // Human-readable type name from API
  final double latitude;
  final double longitude;
  final String? imageUrl;
  final Map<String, dynamic>? additionalInfo;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VenueFacility({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.typeName,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
    this.additionalInfo,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VenueFacility.fromJson(Map<String, dynamic> json) {
    return VenueFacility(
      id: json['id'].toString(),
      name: json['name'] as String,
      description: json['description'] as String,
      type: json['type'] as String,
      typeName: json['type_name'] as String? ?? json['type'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      additionalInfo: json['additional_info'] as Map<String, dynamic>?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'image_url': imageUrl,
      'additional_info': additionalInfo,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  VenueFacility copyWith({
    String? id,
    String? name,
    String? description,
    String? type,
    String? typeName,
    double? latitude,
    double? longitude,
    String? imageUrl,
    Map<String, dynamic>? additionalInfo,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VenueFacility(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      typeName: typeName ?? this.typeName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imageUrl: imageUrl ?? this.imageUrl,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
