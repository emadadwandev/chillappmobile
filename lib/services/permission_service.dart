import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class PermissionService {
  static final PermissionService _instance = PermissionService._internal();
  factory PermissionService() => _instance;
  PermissionService._internal();

  // Track permission status
  bool _locationPermissionGranted = false;
  bool _cameraPermissionGranted = false;
  bool _notificationPermissionGranted = false;
  bool _sensorsPermissionGranted = false;

  // Getters for permission status
  bool get locationPermissionGranted => _locationPermissionGranted;
  bool get cameraPermissionGranted => _cameraPermissionGranted;
  bool get notificationPermissionGranted => _notificationPermissionGranted;
  bool get sensorsPermissionGranted => _sensorsPermissionGranted;

  /// Request all necessary permissions on app startup
  Future<bool> requestAllPermissions() async {
    if (kDebugMode) {
      print('PermissionService: Requesting all permissions...');
    }

    try {
      // Location permission (for venue navigation)
      _locationPermissionGranted = await requestLocationPermission();
      
      // Camera permission (for QR code scanning)
      _cameraPermissionGranted = await requestCameraPermission();
      
      // Notification permission (for festival updates)
      _notificationPermissionGranted = await requestNotificationPermission();
      
      // Sensors permission (for compass navigation) - Android only
      _sensorsPermissionGranted = await requestSensorsPermission();

      final allGranted = _locationPermissionGranted && 
                        _cameraPermissionGranted && 
                        _notificationPermissionGranted &&
                        _sensorsPermissionGranted;

      if (kDebugMode) {
        print('PermissionService: All permissions granted: $allGranted');
        print('  - Location: $_locationPermissionGranted');
        print('  - Camera: $_cameraPermissionGranted');
        print('  - Notifications: $_notificationPermissionGranted');
        print('  - Sensors: $_sensorsPermissionGranted');
      }

      return allGranted;
    } catch (e) {
      if (kDebugMode) {
        print('PermissionService: Error requesting permissions: $e');
      }
      return false;
    }
  }

  /// Request location permission with detailed handling
  Future<bool> requestLocationPermission() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (kDebugMode) {
          print('PermissionService: Location services are disabled');
        }
        return false;
      }

      // Check current permission status
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        if (kDebugMode) {
          print('PermissionService: Location permission denied forever');
        }
        return false;
      }

      final granted = permission == LocationPermission.whileInUse || 
                      permission == LocationPermission.always;
      
      if (kDebugMode) {
        print('PermissionService: Location permission granted: $granted');
      }
      
      return granted;
    } catch (e) {
      if (kDebugMode) {
        print('PermissionService: Error requesting location permission: $e');
      }
      return false;
    }
  }

  /// Request camera permission
  Future<bool> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      final granted = status == PermissionStatus.granted;
      
      if (kDebugMode) {
        print('PermissionService: Camera permission granted: $granted');
      }
      
      return granted;
    } catch (e) {
      if (kDebugMode) {
        print('PermissionService: Error requesting camera permission: $e');
      }
      return false;
    }
  }

  /// Request notification permission
  Future<bool> requestNotificationPermission() async {
    try {
      final status = await Permission.notification.request();
      final granted = status == PermissionStatus.granted;
      
      if (kDebugMode) {
        print('PermissionService: Notification permission granted: $granted');
      }
      
      return granted;
    } catch (e) {
      if (kDebugMode) {
        print('PermissionService: Error requesting notification permission: $e');
      }
      return false;
    }
  }

  /// Request sensors permission (Android only, iOS doesn't require explicit permission)
  Future<bool> requestSensorsPermission() async {
    try {
      // On iOS, sensors don't require explicit permission
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        if (kDebugMode) {
          print('PermissionService: iOS - Sensors permission not required');
        }
        return true;
      }

      final status = await Permission.sensors.request();
      final granted = status == PermissionStatus.granted;
      
      if (kDebugMode) {
        print('PermissionService: Sensors permission granted: $granted');
      }
      
      return granted;
    } catch (e) {
      if (kDebugMode) {
        print('PermissionService: Error requesting sensors permission: $e');
      }
      // Return true as fallback since sensors might work without explicit permission
      return true;
    }
  }

  /// Check if a specific permission is granted
  Future<bool> checkPermission(Permission permission) async {
    try {
      final status = await permission.status;
      return status == PermissionStatus.granted;
    } catch (e) {
      if (kDebugMode) {
        print('PermissionService: Error checking permission: $e');
      }
      return false;
    }
  }

  /// Open device settings for permission management
  Future<bool> openSettings() async {
    try {
      return await openAppSettings();
    } catch (e) {
      if (kDebugMode) {
        print('PermissionService: Error opening app settings: $e');
      }
      return false;
    }
  }

  /// Get permission rationale for user education
  String getPermissionRationale(String permissionType) {
    switch (permissionType.toLowerCase()) {
      case 'location':
        return 'Location access is needed to show your position on venue maps and provide accurate navigation to festival facilities.';
      case 'camera':
        return 'Camera access is needed to scan QR codes for quick access to events, vendors, and exclusive content.';
      case 'notification':
        return 'Notification permission allows us to send you important festival updates, event reminders, and emergency alerts.';
      case 'sensors':
        return 'Sensor access is needed for compass navigation to help you find facilities and events around the festival grounds.';
      default:
        return 'This permission is needed for the app to function properly.';
    }
  }
}
