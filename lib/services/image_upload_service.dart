import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/app_config.dart';
import '../models/api_response.dart';

class ImageUploadService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';

  static Future<String?> _getToken() async {
    return await _storage.read(key: _tokenKey);
  }
  static Future<ApiResponse<Map<String, dynamic>>> uploadFestivalImage(File imageFile) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return ApiResponse.error('Authentication token not found');
      }

      debugPrint('Uploading festival image: ${imageFile.path}');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConfig.apiBaseUrl}/upload/festival-image'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
      ));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Upload response status: ${response.statusCode}');
      debugPrint('Upload response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return ApiResponse.success(data['data']);
        } else {
          return ApiResponse.error(data['message'] ?? 'Upload failed');
        }
      } else {
        final errorData = json.decode(response.body);
        return ApiResponse.error(errorData['message'] ?? 'Upload failed');
      }
    } catch (e) {
      debugPrint('Upload error: $e');
      return ApiResponse.error('Upload failed: $e');
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> uploadArtistImage(File imageFile) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return ApiResponse.error('Authentication token not found');
      }

      debugPrint('Uploading artist image: ${imageFile.path}');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConfig.apiBaseUrl}/upload/artist-image'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
      ));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Upload response status: ${response.statusCode}');
      debugPrint('Upload response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return ApiResponse.success(data['data']);
        } else {
          return ApiResponse.error(data['message'] ?? 'Upload failed');
        }
      } else {
        final errorData = json.decode(response.body);
        return ApiResponse.error(errorData['message'] ?? 'Upload failed');
      }
    } catch (e) {
      debugPrint('Upload error: $e');
      return ApiResponse.error('Upload failed: $e');
    }
  }

  static Future<ApiResponse<bool>> deleteImage(String imagePath) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return ApiResponse.error('Authentication token not found');
      }

      debugPrint('Deleting image: $imagePath');

      final response = await http.delete(
        Uri.parse('${AppConfig.apiBaseUrl}/upload/image'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'path': imagePath}),
      );

      debugPrint('Delete response status: ${response.statusCode}');
      debugPrint('Delete response body: ${response.body}');

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return ApiResponse.success(true);
        } else {
          return ApiResponse.error(data['message'] ?? 'Delete failed');
        }
      } else {
        return ApiResponse.error(data['message'] ?? 'Delete failed');
      }
    } catch (e) {
      debugPrint('Delete error: $e');
      return ApiResponse.error('Delete failed: $e');
    }
  }
}
