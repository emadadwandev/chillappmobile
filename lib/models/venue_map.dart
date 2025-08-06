import 'dart:convert';

class VenueMap {
  final String id;
  final String name;
  final String description;
  final double centerLatitude;
  final double centerLongitude;
  final double defaultZoom;
  final String? imageUrl;
  final Map<String, dynamic>? additionalInfo;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VenueMap({
    required this.id,
    required this.name,
    required this.description,
    required this.centerLatitude,
    required this.centerLongitude,
    this.defaultZoom = 16.0,
    this.imageUrl,
    this.additionalInfo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VenueMap.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? additionalInfo;
    
    // Handle additional_info which can be a JSON string or null
    if (json['additional_info'] != null) {
      if (json['additional_info'] is String) {
        try {
          additionalInfo = jsonDecode(json['additional_info'] as String) as Map<String, dynamic>;
        } catch (e) {
          // If parsing fails, leave as null
          additionalInfo = null;
        }
      } else if (json['additional_info'] is Map<String, dynamic>) {
        additionalInfo = json['additional_info'] as Map<String, dynamic>;
      }
    }
    
    return VenueMap(
      id: json['id'].toString(),
      name: json['name'] as String,
      description: json['description'] as String,
      centerLatitude: (json['center_latitude'] as num).toDouble(),
      centerLongitude: (json['center_longitude'] as num).toDouble(),
      defaultZoom: json['default_zoom'] != null 
          ? (json['default_zoom'] as num).toDouble() 
          : 16.0,
      imageUrl: json['image_url'] as String?,
      additionalInfo: additionalInfo,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'center_latitude': centerLatitude,
      'center_longitude': centerLongitude,
      'default_zoom': defaultZoom,
      'image_url': imageUrl,
      'additional_info': additionalInfo,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  VenueMap copyWith({
    String? id,
    String? name,
    String? description,
    double? centerLatitude,
    double? centerLongitude,
    double? defaultZoom,
    String? imageUrl,
    Map<String, dynamic>? additionalInfo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VenueMap(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      centerLatitude: centerLatitude ?? this.centerLatitude,
      centerLongitude: centerLongitude ?? this.centerLongitude,
      defaultZoom: defaultZoom ?? this.defaultZoom,
      imageUrl: imageUrl ?? this.imageUrl,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VenueMap &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.centerLatitude == centerLatitude &&
        other.centerLongitude == centerLongitude &&
        other.defaultZoom == defaultZoom &&
        other.imageUrl == imageUrl &&
        other.additionalInfo == additionalInfo &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      description,
      centerLatitude,
      centerLongitude,
      defaultZoom,
      imageUrl,
      additionalInfo,
      createdAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'VenueMap(id: $id, name: $name, centerLatitude: $centerLatitude, centerLongitude: $centerLongitude)';
  }
}
