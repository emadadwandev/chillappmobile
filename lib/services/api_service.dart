import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/api_response.dart';
import '../models/user.dart';
import '../models/festival.dart';
import '../models/artist.dart';
import '../models/performance.dart';
import '../models/stage.dart';
import '../models/user_schedule.dart';
import '../utils/app_config.dart';

class ApiService {
  static final FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';

  static Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: _tokenKey);
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

  // Authentication
  static Future<ApiResponse<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/login'),
        headers: await _getHeaders(),
        body: json.encode({
          'email': email,
          'password': password,
        }),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        // Store token
        await _storage.write(key: _tokenKey, value: data['data']['token']);
        return ApiResponse.success(data['data']);
      } else {
        return ApiResponse.error(data['message'] ?? 'Login failed');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/register'),
        headers: await _getHeaders(),
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'phone': phone,
        }),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 201 && data['success']) {
        // Store token
        await _storage.write(key: _tokenKey, value: data['data']['token']);
        return ApiResponse.success(data['data']);
      } else {
        return ApiResponse.error(data['message'] ?? 'Registration failed');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<bool>> logout() async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/logout'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      // Clear token regardless of response
      await _storage.delete(key: _tokenKey);

      if (response.statusCode == 200) {
        return ApiResponse.success(true);
      } else {
        return ApiResponse.error('Logout failed');
      }
    } catch (e) {
      await _storage.delete(key: _tokenKey);
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<User>> getUser() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/user'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(User.fromJson(data['data']));
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to get user');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<User>> updateProfile({
    required String name,
    required String email,
    String? phone,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/profile'),
        headers: await _getHeaders(),
        body: json.encode({
          'name': name,
          'email': email,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
        }),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(User.fromJson(data['data']));
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  // Festivals
  static Future<ApiResponse<List<Festival>>> getFestivals() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/festivals'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final festivals = (data['data'] as List)
            .map((json) => Festival.fromJson(json))
            .toList();
        return ApiResponse.success(festivals);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load festivals');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<Festival>> getFestival(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/festivals/$id'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(Festival.fromJson(data['data']));
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load festival');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  // Artists
  static Future<ApiResponse<List<Artist>>> getArtists({
    String? search,
    String? genre,
    int page = 1,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': AppConfig.itemsPerPage.toString(),
      };
      
      if (search != null) queryParams['search'] = search;
      if (genre != null) queryParams['genre'] = genre;

      final uri = Uri.parse('${AppConfig.apiBaseUrl}/artists')
          .replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final artists = (data['data'] as List)
            .map((json) => Artist.fromJson(json))
            .toList();
        return ApiResponse.success(artists, pagination: data['pagination']);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load artists');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<Artist>> getArtist(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/artists/$id'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(Artist.fromJson(data['data']));
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load artist');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  // FCM Token management
  static Future<ApiResponse<Map<String, dynamic>>> updateFCMToken(String token) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/fcm-token'),
        headers: await _getHeaders(),
        body: json.encode({
          'fcm_token': token,
          'device_type': kIsWeb ? 'web' : 'mobile'
        }),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to update FCM token');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  // Performances
  static Future<ApiResponse<List<Performance>>> getPerformances() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/performances'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final performances = (data['data'] as List)
            .map((json) => Performance.fromJson(json))
            .toList();
        return ApiResponse.success(performances);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load performances');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<List<Performance>>> getPerformancesByDate(DateTime date) async {
    try {
      final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/performances/date/$dateString');
      
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/performances/date/$dateString'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final performances = (data['data'] as List)
            .map((json) => Performance.fromJson(json))
            .toList();
        return ApiResponse.success(performances);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load performances for date');
      }
    } catch (e) {
      debugPrint('API error getting performances by date: $e');
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<List<Performance>>> getArtistPerformances(int artistId) async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/artists/$artistId/performances');
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/artists/$artistId/performances'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      debugPrint('API response body: ${response.body}');

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final performancesData = data['data'] as List;
        debugPrint('Parsing ${performancesData.length} performances...');
        
        final performances = performancesData
            .map((json) {
              debugPrint('Parsing performance: $json');
              return Performance.fromJson(json);
            })
            .toList();
        return ApiResponse.success(performances);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load artist performances');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  // Stages
  static Future<ApiResponse<List<Stage>>> getStages() async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/stages');
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/stages'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final stagesData = data['data'] as List;
        debugPrint('Parsing ${stagesData.length} stages...');
        
        final stages = stagesData
            .map((json) => Stage.fromJson(json))
            .toList();
        return ApiResponse.success(stages);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load stages');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<List<Stage>>> getFestivalStages(int festivalId) async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/festivals/$festivalId/stages');
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/festivals/$festivalId/stages'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final stagesData = data['data'] as List;
        debugPrint('Parsing ${stagesData.length} festival stages...');
        
        final stages = stagesData
            .map((json) => Stage.fromJson(json))
            .toList();
        return ApiResponse.success(stages);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load festival stages');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<List<Performance>>> getStagePerformances(int stageId) async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/stages/$stageId/performances');
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/stages/$stageId/performances'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final performancesData = data['data'] as List;
        debugPrint('Parsing ${performancesData.length} stage performances...');
        
        final performances = performancesData
            .map((json) => Performance.fromJson(json))
            .toList();
        return ApiResponse.success(performances);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load stage performances');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> getStageWithPerformances(int stageId) async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/stages/$stageId/with-performances');
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/stages/$stageId/with-performances'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(data['data']);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load stage with performances');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  // Announcements
  static Future<ApiResponse<Map<String, dynamic>>> getAnnouncements({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/announcements?page=$page&per_page=$perPage'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load announcements');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> getAnnouncement(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/announcements/$id'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(data['data']);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load announcement');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> sendTestNotification({
    required String fcmToken,
    required String type, // 'normal' or 'urgent'
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/announcements/test'),
        headers: await _getHeaders(),
        body: json.encode({
          'fcm_token': fcmToken,
          'type': type,
        }),
      ).timeout(AppConfig.apiTimeout);

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to send test notification');
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  // User Schedule
  static Future<ApiResponse<List<UserSchedule>>> getUserSchedule() async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/schedule');
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/schedule'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final schedulesData = data['data'] as List;
        debugPrint('Parsing ${schedulesData.length} user schedules...');
        
        final schedules = schedulesData
            .map((json) => UserSchedule.fromJson(json))
            .toList();
        return ApiResponse.success(schedules);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load user schedule');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<UserSchedule>> addToUserSchedule({
    required int performanceId,
    bool alarmEnabled = true,
    int alarmMinutesBefore = 30,
    String? notes,
  }) async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/schedule');
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/schedule'),
        headers: await _getHeaders(),
        body: json.encode({
          'performance_id': performanceId,
          'alarm_enabled': alarmEnabled,
          'alarm_minutes_before': alarmMinutesBefore,
          'notes': notes,
        }),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 201 && data['success']) {
        return ApiResponse.success(UserSchedule.fromJson(data['data']));
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to add to schedule');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<UserSchedule>> updateUserSchedule({
    required int scheduleId,
    bool? alarmEnabled,
    int? alarmMinutesBefore,
    String? notes,
  }) async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/schedule/$scheduleId');
      final body = <String, dynamic>{};
      if (alarmEnabled != null) body['alarm_enabled'] = alarmEnabled;
      if (alarmMinutesBefore != null) body['alarm_minutes_before'] = alarmMinutesBefore;
      if (notes != null) body['notes'] = notes;

      final response = await http.put(
        Uri.parse('${AppConfig.apiBaseUrl}/schedule/$scheduleId'),
        headers: await _getHeaders(),
        body: json.encode(body),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(UserSchedule.fromJson(data['data']));
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to update schedule');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> removeFromUserSchedule(int scheduleId) async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/schedule/$scheduleId');
      final response = await http.delete(
        Uri.parse('${AppConfig.apiBaseUrl}/schedule/$scheduleId'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to remove from schedule');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<List<UserSchedule>>> getUpcomingAlarms() async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/schedule/alarms');
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/schedule/alarms'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final alarmsData = data['data'] as List;
        debugPrint('Parsing ${alarmsData.length} upcoming alarms...');
        
        final alarms = alarmsData
            .map((json) => UserSchedule.fromJson(json))
            .toList();
        return ApiResponse.success(alarms);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to load upcoming alarms');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> markScheduleAsReminded(int scheduleId) async {
    try {
      debugPrint('Making API call to: ${AppConfig.apiBaseUrl}/schedule/$scheduleId/reminded');
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/schedule/$scheduleId/reminded'),
        headers: await _getHeaders(),
      ).timeout(AppConfig.apiTimeout);

      debugPrint('API response status: ${response.statusCode}');
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to mark as reminded');
      }
    } catch (e, stackTrace) {
      debugPrint('API error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse.error(e.toString());
    }
  }

  // Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    final token = await _storage.read(key: _tokenKey);
    return token != null;
  }

  // Clear all stored data
  static Future<void> clearStorage() async {
    await _storage.deleteAll();
  }
}
