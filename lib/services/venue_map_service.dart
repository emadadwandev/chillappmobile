import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/venue_facility.dart';
import '../models/venue_map.dart';
import '../config/api_config.dart';
import '../models/api_response.dart';

class VenueMapService {
  static final VenueMapService _instance = VenueMapService._internal();
  factory VenueMapService() => _instance;
  VenueMapService._internal();

  Future<ApiResponse<VenueMap>> getVenueMap({String? festivalId}) async {
    try {
      String url = ApiConfig.getFullUrl('/venues/map');
      if (festivalId != null) {
        url += '?festival_id=$festivalId';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        // Check if response body is valid JSON
        if (response.body.isEmpty) {
          return ApiResponse.error('Empty response from server');
        }
        
        dynamic decodedResponse;
        try {
          decodedResponse = json.decode(response.body);
        } catch (e) {
          return ApiResponse.error('Invalid JSON response: ${e.toString()}');
        }
        
        if (decodedResponse is! Map<String, dynamic>) {
          return ApiResponse.error('Response is not a valid JSON object');
        }
        
        final Map<String, dynamic> jsonResponse = decodedResponse;
        
        if (jsonResponse['success'] == true) {
          if (jsonResponse['data'] is Map<String, dynamic>) {
            final VenueMap venueMap = VenueMap.fromJson(jsonResponse['data']);
            return ApiResponse.success(venueMap);
          } else {
            return ApiResponse.error('Invalid venue map data format');
          }
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'Failed to get venue map');
        }
      } else {
        return ApiResponse.error('Server error: ${response.statusCode}');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  Future<ApiResponse<List<VenueFacility>>> getFacilities({
    String? venueMapId,
    String? type,
    double? latitude,
    double? longitude,
    double? radius,
  }) async {
    try {
      String url = ApiConfig.getFullUrl('/venues/facilities');
      List<String> queryParams = [];
      
      if (venueMapId != null) queryParams.add('venue_map_id=$venueMapId');
      if (type != null) queryParams.add('type=$type');
      if (latitude != null) queryParams.add('latitude=$latitude');
      if (longitude != null) queryParams.add('longitude=$longitude');
      if (radius != null) queryParams.add('radius=$radius');
      
      if (queryParams.isNotEmpty) {
        url += '?' + queryParams.join('&');
      }

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        // Check if response body is valid JSON
        if (response.body.isEmpty) {
          return ApiResponse.error('Empty response from server');
        }
        
        dynamic decodedResponse;
        try {
          decodedResponse = json.decode(response.body);
        } catch (e) {
          return ApiResponse.error('Invalid JSON response: ${e.toString()}');
        }
        
        if (decodedResponse is! Map<String, dynamic>) {
          return ApiResponse.error('Response is not a valid JSON object');
        }
        
        final Map<String, dynamic> jsonResponse = decodedResponse;
        
        if (jsonResponse['success'] == true) {
          if (jsonResponse['data'] is List) {
            final List<dynamic> facilitiesData = jsonResponse['data'];
            final List<VenueFacility> facilities = facilitiesData
                .map((json) => VenueFacility.fromJson(json))
                .toList();
            return ApiResponse.success(facilities);
          } else {
            return ApiResponse.error('Invalid facilities data format');
          }
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'Failed to get facilities');
        }
      } else {
        return ApiResponse.error('Server error: ${response.statusCode}');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  Future<ApiResponse<VenueFacility>> getFacilityById(String facilityId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.getFullUrl('/venues/facilities/$facilityId')),
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        // Check if response body is valid JSON
        if (response.body.isEmpty) {
          return ApiResponse.error('Empty response from server');
        }
        
        dynamic decodedResponse;
        try {
          decodedResponse = json.decode(response.body);
        } catch (e) {
          return ApiResponse.error('Invalid JSON response: ${e.toString()}');
        }
        
        if (decodedResponse is! Map<String, dynamic>) {
          return ApiResponse.error('Response is not a valid JSON object');
        }
        
        final Map<String, dynamic> jsonResponse = decodedResponse;
        
        if (jsonResponse['success'] == true) {
          if (jsonResponse['data'] is Map<String, dynamic>) {
            final VenueFacility facility = VenueFacility.fromJson(jsonResponse['data']);
            return ApiResponse.success(facility);
          } else {
            return ApiResponse.error('Invalid facility data format');
          }
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'Facility not found');
        }
      } else {
        return ApiResponse.error('Server error: ${response.statusCode}');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  Future<ApiResponse<List<VenueFacility>>> getFacilitiesByType(String type) async {
    return await getFacilities(type: type);
  }

  Future<ApiResponse<List<VenueFacility>>> searchFacilities(String query) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.getFullUrl('/venues/facilities/search?q=${Uri.encodeComponent(query)}')),
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        // Check if response body is valid JSON
        if (response.body.isEmpty) {
          return ApiResponse.error('Empty response from server');
        }
        
        dynamic decodedResponse;
        try {
          decodedResponse = json.decode(response.body);
        } catch (e) {
          return ApiResponse.error('Invalid JSON response: ${e.toString()}');
        }
        
        if (decodedResponse is! Map<String, dynamic>) {
          return ApiResponse.error('Response is not a valid JSON object');
        }
        
        final Map<String, dynamic> jsonResponse = decodedResponse;
        
        if (jsonResponse['success'] == true) {
          if (jsonResponse['data'] is List) {
            final List<dynamic> facilitiesData = jsonResponse['data'];
            final List<VenueFacility> facilities = facilitiesData
                .map((json) => VenueFacility.fromJson(json))
                .toList();
            return ApiResponse.success(facilities);
          } else {
            return ApiResponse.error('Invalid search results format');
          }
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'Search failed');
        }
      } else {
        return ApiResponse.error('Server error: ${response.statusCode}');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  Future<ApiResponse<List<VenueFacility>>> getNearbyFacilities({
    required double latitude,
    required double longitude,
    double? radius,
  }) async {
    return await getFacilities(
      latitude: latitude,
      longitude: longitude,
      radius: radius ?? 500, // Default 500 meters
    );
  }
}
