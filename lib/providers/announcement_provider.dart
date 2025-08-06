import 'package:flutter/material.dart';
import '../models/announcement.dart';
import '../services/api_service.dart';

class AnnouncementProvider extends ChangeNotifier {
  List<Announcement> _announcements = [];
  bool _isLoading = false;
  String? _error;
  bool _hasMore = true;
  int _currentPage = 1;

  // Getters
  List<Announcement> get announcements => _announcements;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;

  List<Announcement> get urgentAnnouncements =>
      _announcements.where((announcement) => announcement.isUrgent).toList();

  List<Announcement> get recentAnnouncements =>
      _announcements.take(5).toList();

  // Load announcements
  Future<void> loadAnnouncements({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _announcements.clear();
    }

    if (_isLoading || !_hasMore) return;

    _setLoading(true);
    _error = null;

    try {
      final response = await ApiService.getAnnouncements(
        page: _currentPage,
      );

      if (response.isSuccess) {
        final List<dynamic> data = response.data!['data'];
        final List<Announcement> newAnnouncements = data
            .map((json) => Announcement.fromJson(json))
            .toList();

        if (refresh) {
          _announcements = newAnnouncements;
        } else {
          _announcements.addAll(newAnnouncements);
        }

        // Check if there are more pages
        final pagination = response.data!['pagination'];
        if (pagination != null) {
          _hasMore = pagination['current_page'] < pagination['total_pages'];
        } else {
          _hasMore = false;
        }
        _currentPage++;
      } else {
        _error = response.error;
      }
    } catch (e) {
      _error = e.toString();
    }

    _setLoading(false);
  }

  // Load more announcements (pagination)
  Future<void> loadMoreAnnouncements() async {
    if (!_hasMore || _isLoading) return;
    await loadAnnouncements();
  }

  // Refresh announcements
  Future<void> refreshAnnouncements() async {
    await loadAnnouncements(refresh: true);
  }

  // Get announcement by ID
  Announcement? getAnnouncementById(int id) {
    try {
      return _announcements.firstWhere((announcement) => announcement.id == id);
    } catch (e) {
      return null;
    }
  }

  // Filter announcements by type
  List<Announcement> getAnnouncementsByType(String type) {
    return _announcements
        .where((announcement) => announcement.type == type)
        .toList();
  }

  // Search announcements
  List<Announcement> searchAnnouncements(String query) {
    if (query.isEmpty) return _announcements;
    
    final lowercaseQuery = query.toLowerCase();
    return _announcements.where((announcement) =>
        announcement.title.toLowerCase().contains(lowercaseQuery) ||
        announcement.content.toLowerCase().contains(lowercaseQuery)
    ).toList();
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Clear data
  void clear() {
    _announcements.clear();
    _currentPage = 1;
    _hasMore = true;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
