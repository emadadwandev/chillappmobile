import 'performance.dart';

class UserSchedule {
  final int id;
  final int userId;
  final int performanceId;
  final bool alarmEnabled;
  final int alarmMinutesBefore;
  final String? notes;
  final bool isReminded;
  final Performance? performance; // Will be populated when loaded with relationships
  final DateTime createdAt;

  UserSchedule({
    required this.id,
    required this.userId,
    required this.performanceId,
    required this.alarmEnabled,
    required this.alarmMinutesBefore,
    this.notes,
    required this.isReminded,
    this.performance,
    required this.createdAt,
  });

  factory UserSchedule.fromJson(Map<String, dynamic> json) {
    try {
      return UserSchedule(
        id: json['id'] ?? 0,
        userId: json['user_id'] ?? 0,
        performanceId: json['performance_id'] ?? 0,
        alarmEnabled: json['alarm_enabled'] ?? true,
        alarmMinutesBefore: json['alarm_minutes_before'] ?? 30,
        notes: json['notes'],
        isReminded: json['is_reminded'] ?? false,
        performance: json['performance'] != null ? Performance.fromJson(json['performance']) : null,
        createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      );
    } catch (e) {
      throw FormatException('Failed to parse UserSchedule from JSON: $e\nJSON: $json');
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'performance_id': performanceId,
        'alarm_enabled': alarmEnabled,
        'alarm_minutes_before': alarmMinutesBefore,
        'notes': notes,
        'is_reminded': isReminded,
        'performance': performance?.toJson(),
        'created_at': createdAt.toIso8601String(),
      };

  UserSchedule copyWith({
    int? id,
    int? userId,
    int? performanceId,
    bool? alarmEnabled,
    int? alarmMinutesBefore,
    String? notes,
    bool? isReminded,
    Performance? performance,
    DateTime? createdAt,
  }) =>
      UserSchedule(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        performanceId: performanceId ?? this.performanceId,
        alarmEnabled: alarmEnabled ?? this.alarmEnabled,
        alarmMinutesBefore: alarmMinutesBefore ?? this.alarmMinutesBefore,
        notes: notes ?? this.notes,
        isReminded: isReminded ?? this.isReminded,
        performance: performance ?? this.performance,
        createdAt: createdAt ?? this.createdAt,
      );
}
