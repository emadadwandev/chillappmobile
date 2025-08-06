import 'package:flutter/material.dart';
import '../models/announcement.dart';
import '../screens/announcements/announcement_detail_screen.dart';
import '../screens/announcements/announcements_screen.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static NavigatorState? get navigator => navigatorKey.currentState;

  // Navigate to announcement details
  static Future<void> navigateToAnnouncementDetail(Announcement announcement) async {
    if (navigator != null) {
      await navigator!.push(
        MaterialPageRoute(
          builder: (context) => AnnouncementDetailScreen(announcement: announcement),
        ),
      );
    }
  }

  // Navigate to announcements list
  static Future<void> navigateToAnnouncements() async {
    if (navigator != null) {
      await navigator!.push(
        MaterialPageRoute(
          builder: (context) => const AnnouncementsScreen(),
        ),
      );
    }
  }

  // Navigate to announcement by ID (when we only have the ID from notification)
  static Future<void> navigateToAnnouncementById(int announcementId) async {
    if (navigator != null) {
      // Navigate to announcements screen
      await navigator!.push(
        MaterialPageRoute(
          builder: (context) => const AnnouncementsScreen(),
        ),
      );
    }
  }

  // Show announcement notification dialog
  static void showAnnouncementDialog(BuildContext context, Announcement announcement) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: announcement.typeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  announcement.typeDisplayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  announcement.title,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
          content: Text(
            announcement.message.length > 100 
                ? '${announcement.message.substring(0, 100)}...'
                : announcement.message,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Dismiss'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                navigateToAnnouncementDetail(announcement);
              },
              child: const Text('View Details'),
            ),
          ],
        );
      },
    );
  }
}
