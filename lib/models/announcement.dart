import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class Announcement extends Equatable {
  final int id;
  final String title;
  final String message;
  final String type;
  final bool isUrgent;
  final int? festivalId;
  final DateTime? scheduledAt;
  final DateTime? sentAt;
  final bool isSent;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isUrgent,
    this.festivalId,
    this.scheduledAt,
    this.sentAt,
    required this.isSent,
    required this.createdAt,
    required this.updatedAt,
  });

  // Helper getter for backward compatibility
  String get content => message;

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'],
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'general',
      isUrgent: json['type'] == 'emergency', // Determine urgency from type
      festivalId: json['festival_id'],
      scheduledAt: json['scheduled_at'] != null ? DateTime.parse(json['scheduled_at']) : null,
      sentAt: json['sent_at'] != null ? DateTime.parse(json['sent_at']) : null,
      isSent: json['is_sent'] == 1 || json['is_sent'] == true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type,
      'festival_id': festivalId,
      'scheduled_at': scheduledAt?.toIso8601String(),
      'sent_at': sentAt?.toIso8601String(),
      'is_sent': isSent,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        message,
        type,
        isUrgent,
        festivalId,
        scheduledAt,
        sentAt,
        isSent,
        createdAt,
        updatedAt,
      ];

  String get typeDisplayName {
    switch (type) {
      case 'general':
        return 'General';
      case 'emergency':
        return 'Emergency';
      case 'schedule_change':
        return 'Schedule Change';
      case 'weather':
        return 'Weather Alert';
      default:
        return 'Announcement';
    }
  }

  Color get typeColor {
    switch (type) {
      case 'emergency':
        return const Color(0xFFDC2626); // Red
      case 'schedule_change':
        return const Color(0xFFF59E0B); // Orange
      case 'weather':
        return const Color(0xFF3B82F6); // Blue
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }
}
