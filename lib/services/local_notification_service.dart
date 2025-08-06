import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/announcement.dart';
import 'navigation_service.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  // Initialize local notifications
  static Future<void> initialize() async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/launcher_icon');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _isInitialized = true;
    debugPrint('Local notification service initialized');
  }

  // Handle notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    debugPrint('Notification tapped with payload: $payload');

    if (payload != null && payload.isNotEmpty) {
      try {
        // Parse payload to get announcement ID
        final parts = payload.split('|');
        if (parts.length >= 2 && parts[0] == 'announcement') {
          final announcementId = int.parse(parts[1]);
          NavigationService.navigateToAnnouncementById(announcementId);
        }
      } catch (e) {
        debugPrint('Error parsing notification payload: $e');
        // Fallback to announcements screen
        NavigationService.navigateToAnnouncements();
      }
    }
  }

  // Show announcement notification
  static Future<void> showAnnouncementNotification(Announcement announcement) async {
    if (!_isInitialized) {
      await initialize();
    }

    // Create channel for announcements
    const androidChannel = AndroidNotificationChannel(
      'announcements',
      'Announcements',
      description: 'Festival announcements and updates',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    // Create notification details
    final androidDetails = AndroidNotificationDetails(
      'announcements',
      'Announcements',
      channelDescription: 'Festival announcements and updates',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/launcher_icon',
      color: announcement.typeColor,
      colorized: true,
      styleInformation: BigTextStyleInformation(
        announcement.message,
        htmlFormatBigText: false,
        contentTitle: announcement.title,
        htmlFormatContentTitle: false,
        summaryText: announcement.typeDisplayName,
        htmlFormatSummaryText: false,
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Show notification
    await _notifications.show(
      announcement.id,
      announcement.title,
      announcement.message,
      notificationDetails,
      payload: 'announcement|${announcement.id}',
    );

    debugPrint('Local notification shown for announcement: ${announcement.title}');
  }

  // Show urgent announcement notification
  static Future<void> showUrgentAnnouncementNotification(Announcement announcement) async {
    if (!_isInitialized) {
      await initialize();
    }

    // Create urgent channel
    const androidChannel = AndroidNotificationChannel(
      'urgent_announcements',
      'Urgent Announcements',
      description: 'Urgent festival announcements',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    // Create urgent notification details
    final androidDetails = AndroidNotificationDetails(
      'urgent_announcements',
      'Urgent Announcements',
      channelDescription: 'Urgent festival announcements',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      icon: '@mipmap/launcher_icon',
      color: Colors.red,
      colorized: true,
      category: AndroidNotificationCategory.alarm,
      styleInformation: BigTextStyleInformation(
        announcement.message,
        htmlFormatBigText: false,
        contentTitle: '🚨 URGENT: ${announcement.title}',
        htmlFormatContentTitle: false,
        summaryText: 'Urgent Announcement',
        htmlFormatSummaryText: false,
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.critical,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Show urgent notification
    await _notifications.show(
      announcement.id + 10000, // Offset ID for urgent notifications
      '🚨 URGENT: ${announcement.title}',
      announcement.message,
      notificationDetails,
      payload: 'announcement|${announcement.id}',
    );

    debugPrint('Urgent notification shown for announcement: ${announcement.title}');
  }

  // Cancel notification
  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Get pending notifications
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}
