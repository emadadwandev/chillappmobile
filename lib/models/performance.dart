import 'artist.dart';
import 'stage.dart';

class Performance {
  final int id;
  final Artist artist;
  final Stage? stage;  // Made optional
  final DateTime startTime;
  final DateTime endTime;
  final String? description;
  final bool isInPersonalSchedule;

  Performance({
    required this.id,
    required this.artist,
    this.stage,  // Now optional
    required this.startTime,
    required this.endTime,
    this.description,
    this.isInPersonalSchedule = false,
  });

  factory Performance.fromJson(Map<String, dynamic> json) {
    try {
      return Performance(
        id: json['id'] ?? 0,
        artist: json['artist'] != null ? Artist.fromJson(json['artist']) : throw ArgumentError('Artist data is required'),
        stage: json['stage'] != null ? Stage.fromJson(json['stage']) : null,  // Allow null
        startTime: json['start_time'] != null ? DateTime.parse(json['start_time']) : DateTime.now(),
        endTime: json['end_time'] != null ? DateTime.parse(json['end_time']) : DateTime.now(),
        description: json['description'],
        isInPersonalSchedule: json['is_in_personal_schedule'] ?? false,
      );
    } catch (e) {
      throw FormatException('Failed to parse Performance from JSON: $e\nJSON: $json');
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'artist': artist.toJson(),
        'stage': stage?.toJson(),  // Use null-aware operator
        'start_time': startTime.toIso8601String(),
        'end_time': endTime.toIso8601String(),
        'description': description,
        'is_in_personal_schedule': isInPersonalSchedule,
      };

  Performance copyWith({
    int? id,
    Artist? artist,
    Stage? stage,
    DateTime? startTime,
    DateTime? endTime,
    String? description,
    bool? isInPersonalSchedule,
  }) =>
      Performance(
        id: id ?? this.id,
        artist: artist ?? this.artist,
        stage: stage ?? this.stage,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        description: description ?? this.description,
        isInPersonalSchedule: isInPersonalSchedule ?? this.isInPersonalSchedule,
      );
}
