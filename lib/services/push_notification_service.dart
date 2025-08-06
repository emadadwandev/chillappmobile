import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../firebase_options.dart';
import '../models/announcement.dart';
import 'api_service.dart';
import 'local_notification_service.dart';
import 'navigation_service.dart';

class PushNotificationService {
  static FirebaseMessaging? _firebaseMessaging;
  static final FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _tokenKey = 'fcm_token';
  static bool _isInitialized = false;

  // Initialize Firebase messaging
  static Future<void> initialize() async {
    try {
      debugPrint('Attempting to initialize Firebase...');
      
      // Check if Firebase credentials are properly configured
      final options = DefaultFirebaseOptions.currentPlatform;
      if (options.apiKey.contains('EXAMPLE') || options.apiKey.isEmpty) {
        debugPrint('Firebase credentials not configured. Skipping Firebase initialization.');
        debugPrint('Push notifications will not work until Firebase is properly configured');
        _isInitialized = false;
        return;
      }

      // Initialize Firebase
      await Firebase.initializeApp(
        options: options,
      );

      _firebaseMessaging = FirebaseMessaging.instance;

      // Initialize local notifications
      await LocalNotificationService.initialize();

      // Request permission for notifications
      await _requestPermission();

      // Get initial token
      await _getAndStoreToken();

      // Listen for token refresh
      _firebaseMessaging!.onTokenRefresh.listen(_handleTokenRefresh);

      // Configure message handlers
      _configureMessageHandlers();

      // Subscribe to default topics
      await _subscribeToDefaultTopics();
      
      _isInitialized = true;
      debugPrint('Push notification service initialized successfully');
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      debugPrint('Push notifications will not work until Firebase is properly configured');
      _isInitialized = false;
      // Don't block app initialization if Firebase fails
      debugPrint('Push notification service initialized successfully');
    }
  }

  // Request notification permissions
  static Future<void> _requestPermission() async {
    if (_firebaseMessaging == null) {
      debugPrint('Firebase messaging not initialized - skipping permission request');
      return;
    }
    
    NotificationSettings settings = await _firebaseMessaging!.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('Notification permission status: ${settings.authorizationStatus}');
  }

  // Get and store FCM token
  static Future<String?> _getAndStoreToken() async {
    if (_firebaseMessaging == null) {
      debugPrint('Firebase messaging not initialized - skipping token request');
      return null;
    }
    
    try {
      final token = await _firebaseMessaging!.getToken();
      if (token != null) {
        await _storage.write(key: _tokenKey, value: token);
        debugPrint('FCM Token: $token');
        
        // Send token to backend
        await _sendTokenToBackend(token);
        return token;
      }
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      // This is expected in development with placeholder Firebase config
      debugPrint('Push notifications will not work until Firebase is properly configured');
    }
    return null;
  }

  // Handle token refresh
  static Future<void> _handleTokenRefresh(String token) async {
    await _storage.write(key: _tokenKey, value: token);
    await _sendTokenToBackend(token);
    debugPrint('FCM Token refreshed: $token');
  }

  // Send token to backend
  static Future<void> _sendTokenToBackend(String token) async {
    try {
      final response = await ApiService.updateFCMToken(token);
      if (response.isSuccess) {
        debugPrint('FCM token sent to backend successfully');
      } else {
        debugPrint('Failed to send FCM token to backend: ${response.error}');
      }
    } catch (e) {
      debugPrint('Error sending token to backend: $e');
    }
  }

  // Subscribe to default topics after initialization
  static Future<void> _subscribeToDefaultTopics() async {
    if (_firebaseMessaging == null) {
      debugPrint('Firebase messaging not initialized - cannot subscribe to default topics');
      return;
    }
    
    try {
      // Check if we're on web platform
      if (kIsWeb) {
        debugPrint('Web platform detected - topic subscriptions not supported');
        debugPrint('Using device token for push notifications instead of topics');
        // For web, we rely on direct device token messaging
        // The backend should send notifications to individual tokens
        return;
      }
      
      // Subscribe to all_users topic for general announcements (mobile platforms only)
      await subscribeToTopic('all_users');
      debugPrint('Subscribed to default topics successfully');
    } catch (e) {
      debugPrint('Error subscribing to default topics: $e');
    }
  }

  // Configure message handlers
  static void _configureMessageHandlers() {
    if (_firebaseMessaging == null) {
      debugPrint('Firebase messaging not initialized - skipping message handlers');
      return;
    }

    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Received message in foreground: ${message.messageId}');
      _handleForegroundMessage(message);
    });

    // Handle messages when app is opened from background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('App opened from background via message: ${message.messageId}');
      _handleMessageTap(message);
    });

    // Handle messages when app is opened from terminated state
    _firebaseMessaging!.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        debugPrint('App opened from terminated state via message: ${message.messageId}');
        _handleMessageTap(message);
      }
    });
  }

  // Handle foreground messages
  static void _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification != null) {
      debugPrint('Foreground notification: ${notification.title} - ${notification.body}');
      
      // If it's an announcement, create an Announcement object and show local notification
      if (data.containsKey('type') && data['type'] == 'announcement') {
        try {
          final announcement = Announcement(
            id: int.tryParse(data['announcement_id'] ?? '0') ?? 0,
            title: notification.title ?? 'New Announcement',
            message: notification.body ?? '',
            type: data['announcement_type'] ?? 'general',
            isUrgent: data['is_urgent'] == 'true' || data['announcement_type'] == 'urgent',
            festivalId: int.tryParse(data['festival_id'] ?? ''),
            scheduledAt: null,
            sentAt: DateTime.now(),
            isSent: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          // Show local notification based on urgency
          if (announcement.isUrgent) {
            await LocalNotificationService.showUrgentAnnouncementNotification(announcement);
          } else {
            await LocalNotificationService.showAnnouncementNotification(announcement);
          }
        } catch (e) {
          debugPrint('Error creating announcement from push notification: $e');
          // Fallback to simple in-app notification
          _showInAppNotification(
            title: notification.title ?? 'New Announcement',
            body: notification.body ?? '',
            data: data,
          );
        }
      } else {
        // For non-announcement notifications, show in-app notification
        _showInAppNotification(
          title: notification.title ?? 'Notification',
          body: notification.body ?? '',
          data: data,
        );
      }
    }
  }

  // Handle message tap (when user taps notification)
  static void _handleMessageTap(RemoteMessage message) {
    final data = message.data;
    
    // Navigate to specific screen based on message data
    if (data.containsKey('type')) {
      switch (data['type']) {
        case 'announcement':
          if (data.containsKey('announcement_id')) {
            final announcementId = int.tryParse(data['announcement_id']) ?? 0;
            if (announcementId > 0) {
              NavigationService.navigateToAnnouncementById(announcementId);
            } else {
              NavigationService.navigateToAnnouncements();
            }
          } else {
            NavigationService.navigateToAnnouncements();
          }
          break;
        case 'schedule_change':
          // Navigate to schedule screen - you can implement this later
          debugPrint('Navigate to schedule screen');
          break;
        default:
          // Navigate to announcements screen as fallback
          NavigationService.navigateToAnnouncements();
      }
    } else {
      // Fallback to announcements screen
      NavigationService.navigateToAnnouncements();
    }
  }

  // Show in-app notification
  static void _showInAppNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) {
    debugPrint('In-app notification: $title - $body');
    
    // For web platform, we need to show notifications differently
    // since web browsers don't show native notifications when app is in foreground
    try {
      final context = NavigationService.navigatorKey.currentContext;
      if (context != null) {
        // Show a snackbar for web notifications
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(body),
              ],
            ),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'View',
              onPressed: () {
                // Navigate based on notification type
                if (data != null && data.containsKey('type') && data['type'] == 'announcement') {
                  NavigationService.navigateToAnnouncements();
                }
              },
            ),
            backgroundColor: Theme.of(context).primaryColor,
          ),
        );
        debugPrint('Showed in-app notification via SnackBar');
      } else {
        debugPrint('No context available for showing in-app notification');
      }
    } catch (e) {
      debugPrint('Error showing in-app notification: $e');
    }
  }

  // Get stored FCM token
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Subscribe to topic
  static Future<void> subscribeToTopic(String topic) async {
    if (_firebaseMessaging == null) {
      debugPrint('Firebase messaging not initialized - cannot subscribe to topic');
      return;
    }
    
    if (kIsWeb) {
      debugPrint('Topic subscription not supported on web - using device token instead');
      return;
    }
    
    try {
      await _firebaseMessaging!.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic $topic: $e');
    }
  }

  // Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    if (_firebaseMessaging == null) {
      debugPrint('Firebase messaging not initialized - cannot unsubscribe from topic');
      return;
    }
    
    try {
      await _firebaseMessaging!.unsubscribeFromTopic(topic);
      debugPrint('Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Error unsubscribing from topic $topic: $e');
    }
  }

  // Subscribe to festival-specific topic
  static Future<void> subscribeToFestivalTopic(int festivalId) async {
    if (_firebaseMessaging == null) {
      debugPrint('Firebase messaging not initialized - cannot subscribe to festival topic');
      return;
    }
    
    if (kIsWeb) {
      debugPrint('Topic subscription not supported on web - using device token instead');
      return;
    }
    
    try {
      await _firebaseMessaging!.subscribeToTopic('festival_$festivalId');
      debugPrint('Subscribed to festival topic: festival_$festivalId');
    } catch (e) {
      debugPrint('Error subscribing to festival topic festival_$festivalId: $e');
    }
  }

  // Unsubscribe from festival-specific topic
  static Future<void> unsubscribeFromFestivalTopic(int festivalId) async {
    if (_firebaseMessaging == null) {
      debugPrint('Firebase messaging not initialized - cannot unsubscribe from festival topic');
      return;
    }
    
    try {
      await _firebaseMessaging!.unsubscribeFromTopic('festival_$festivalId');
      debugPrint('Unsubscribed from festival topic: festival_$festivalId');
    } catch (e) {
      debugPrint('Error unsubscribing from festival topic festival_$festivalId: $e');
    }
  }

  // Get debug information about push notification status
  static Future<Map<String, dynamic>> getDebugInfo() async {
    final info = <String, dynamic>{};
    
    info['isInitialized'] = _isInitialized;
    info['hasFirebaseMessaging'] = _firebaseMessaging != null;
    
    if (_firebaseMessaging != null) {
      try {
        final token = await _firebaseMessaging!.getToken();
        info['hasToken'] = token != null;
        info['tokenLength'] = token?.length ?? 0;
        
        final settings = await _firebaseMessaging!.getNotificationSettings();
        info['authorizationStatus'] = settings.authorizationStatus.toString();
        info['alert'] = settings.alert.toString();
        info['sound'] = settings.sound.toString();
        info['badge'] = settings.badge.toString();
      } catch (e) {
        info['error'] = e.toString();
      }
    }
    
    return info;
  }

  // Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    if (_firebaseMessaging == null || !_isInitialized) {
      debugPrint('Firebase messaging not initialized - returning false for notifications');
      return false;
    }
    
    try {
      final settings = await _firebaseMessaging!.getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.authorized;
    } catch (e) {
      debugPrint('Error checking notification settings: $e');
      return false;
    }
  }
}

// Background message handler (must be a top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Background message: ${message.messageId}');
    
    // Initialize local notifications if needed
    await LocalNotificationService.initialize();
    
    // Handle background message
    final notification = message.notification;
    final data = message.data;

    if (notification != null && data.containsKey('type') && data['type'] == 'announcement') {
      try {
        final announcement = Announcement(
          id: int.tryParse(data['announcement_id'] ?? '0') ?? 0,
          title: notification.title ?? 'New Announcement',
          message: notification.body ?? '',
          type: data['announcement_type'] ?? 'general',
          isUrgent: data['is_urgent'] == 'true' || data['announcement_type'] == 'urgent',
          festivalId: int.tryParse(data['festival_id'] ?? ''),
          scheduledAt: null,
          sentAt: DateTime.now(),
          isSent: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // Show local notification based on urgency
        if (announcement.isUrgent) {
          await LocalNotificationService.showUrgentAnnouncementNotification(announcement);
        } else {
          await LocalNotificationService.showAnnouncementNotification(announcement);
        }
      } catch (e) {
        debugPrint('Error handling background announcement: $e');
      }
    }
  } catch (e) {
    debugPrint('Error in background message handler: $e');
    // Don't crash the app if Firebase is not properly configured
  }
}
