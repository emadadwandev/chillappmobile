import 'package:flutter/material.dart';
import '../models/festival.dart';
import '../services/api_service.dart';

class FestivalProvider extends ChangeNotifier {
  List<Festival> _festivals = [];
  Festival? _currentFestival;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Festival> get festivals => _festivals;
  Festival? get currentFestival => _currentFestival;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load all festivals
  Future<void> loadFestivals() async {
    _setLoading(true);
    try {
      final response = await ApiService.getFestivals();
      if (response.isSuccess) {
        _festivals = response.data!;
        _error = null;
      } else {
        _error = response.error;
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  // Load specific festival
  Future<void> loadFestival(int id) async {
    _setLoading(true);
    try {
      final response = await ApiService.getFestival(id);
      if (response.isSuccess) {
        _currentFestival = response.data;
        _error = null;
      } else {
        _error = response.error;
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  // Set current festival
  void setCurrentFestival(Festival festival) {
    _currentFestival = festival;
    notifyListeners();
  }

  // Clear current festival
  void clearCurrentFestival() {
    _currentFestival = null;
    notifyListeners();
  }

  // Refresh festivals
  Future<void> refreshFestivals() async {
    _festivals.clear();
    await loadFestivals();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
