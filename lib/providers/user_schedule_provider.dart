import 'package:flutter/foundation.dart';
import '../models/user_schedule.dart';
import '../services/api_service.dart';

class UserScheduleProvider with ChangeNotifier {
  List<UserSchedule> _schedules = [];
  List<UserSchedule> get schedules => List.unmodifiable(_schedules);
  
  List<UserSchedule> _upcomingAlarms = [];
  List<UserSchedule> get upcomingAlarms => List.unmodifiable(_upcomingAlarms);
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String? _error;
  String? get error => _error;

  Future<void> loadUserSchedule() async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('Loading user schedule');
      final response = await ApiService.getUserSchedule();
      
      if (response.isSuccess) {
        debugPrint('API response successful, data: ${response.data}');
        _schedules = response.data ?? [];
        debugPrint('Loaded ${_schedules.length} scheduled performances');
      } else {
        debugPrint('API response failed: ${response.error}');
        _setError(response.error ?? 'Failed to load user schedule');
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading user schedule: $e');
      debugPrint('Stack trace: $stackTrace');
      _setError('Network error: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addToSchedule(int performanceId, {
    bool alarmEnabled = true,
    int alarmMinutesBefore = 30,
    String? notes,
  }) async {
    try {
      debugPrint('Adding performance $performanceId to schedule');
      final response = await ApiService.addToUserSchedule(
        performanceId: performanceId,
        alarmEnabled: alarmEnabled,
        alarmMinutesBefore: alarmMinutesBefore,
        notes: notes,
      );
      
      if (response.isSuccess && response.data != null) {
        _schedules.add(response.data!);
        notifyListeners();
        debugPrint('Performance added to schedule successfully');
        return true;
      } else {
        debugPrint('Failed to add to schedule: ${response.error}');
        _setError(response.error ?? 'Failed to add performance to schedule');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error adding to schedule: $e');
      debugPrint('Stack trace: $stackTrace');
      _setError('Network error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> updateScheduleItem(int scheduleId, {
    bool? alarmEnabled,
    int? alarmMinutesBefore,
    String? notes,
  }) async {
    try {
      debugPrint('Updating schedule item $scheduleId');
      final response = await ApiService.updateUserSchedule(
        scheduleId: scheduleId,
        alarmEnabled: alarmEnabled,
        alarmMinutesBefore: alarmMinutesBefore,
        notes: notes,
      );
      
      if (response.isSuccess && response.data != null) {
        final index = _schedules.indexWhere((s) => s.id == scheduleId);
        if (index != -1) {
          _schedules[index] = response.data!;
          notifyListeners();
        }
        debugPrint('Schedule item updated successfully');
        return true;
      } else {
        debugPrint('Failed to update schedule: ${response.error}');
        _setError(response.error ?? 'Failed to update schedule');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error updating schedule: $e');
      debugPrint('Stack trace: $stackTrace');
      _setError('Network error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> removeFromSchedule(int scheduleId) async {
    try {
      debugPrint('Removing schedule item $scheduleId');
      final response = await ApiService.removeFromUserSchedule(scheduleId);
      
      if (response.isSuccess) {
        _schedules.removeWhere((s) => s.id == scheduleId);
        notifyListeners();
        debugPrint('Performance removed from schedule successfully');
        return true;
      } else {
        debugPrint('Failed to remove from schedule: ${response.error}');
        _setError(response.error ?? 'Failed to remove performance from schedule');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error removing from schedule: $e');
      debugPrint('Stack trace: $stackTrace');
      _setError('Network error: ${e.toString()}');
      return false;
    }
  }

  Future<void> checkUpcomingAlarms() async {
    try {
      debugPrint('Checking upcoming alarms');
      final response = await ApiService.getUpcomingAlarms();
      
      if (response.isSuccess) {
        _upcomingAlarms = response.data ?? [];
        debugPrint('Found ${_upcomingAlarms.length} upcoming alarms');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error checking upcoming alarms: $e');
    }
  }

  Future<void> markAsReminded(int scheduleId) async {
    try {
      debugPrint('Marking schedule item $scheduleId as reminded');
      final response = await ApiService.markScheduleAsReminded(scheduleId);
      
      if (response.isSuccess) {
        _upcomingAlarms.removeWhere((s) => s.id == scheduleId);
        final index = _schedules.indexWhere((s) => s.id == scheduleId);
        if (index != -1) {
          _schedules[index] = _schedules[index].copyWith(isReminded: true);
        }
        notifyListeners();
        debugPrint('Schedule item marked as reminded');
      }
    } catch (e) {
      debugPrint('Error marking as reminded: $e');
    }
  }

  bool isPerformanceInSchedule(int performanceId) {
    return _schedules.any((s) => s.performanceId == performanceId);
  }

  UserSchedule? getScheduleForPerformance(int performanceId) {
    try {
      return _schedules.firstWhere((s) => s.performanceId == performanceId);
    } catch (e) {
      return null;
    }
  }

  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void _setError(String? error) {
    if (_error != error) {
      _error = error;
      notifyListeners();
    }
  }

  void _clearError() {
    _setError(null);
  }
}
