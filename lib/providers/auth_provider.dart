import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/push_notification_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _isAuthenticated = false;

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _isAuthenticated;

  // Initialize authentication state
  Future<void> initAuth() async {
    _setLoading(true);
    try {
      _isAuthenticated = await ApiService.isAuthenticated();
      if (_isAuthenticated) {
        await loadUser();
        // Subscribe to topics if user is already authenticated
        await _subscribeToTopicsAfterAuth();
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  // Login
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;
    
    try {
      final response = await ApiService.login(
        email: email,
        password: password,
      );
      
      if (response.isSuccess) {
        _user = User.fromJson(response.data!['user']);
        _isAuthenticated = true;
        
        // Subscribe to push notification topics after successful login
        await _subscribeToTopicsAfterAuth();
        
        _setLoading(false);
        return true;
      } else {
        _error = response.error;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
  }) async {
    _setLoading(true);
    _error = null;
    
    try {
      final response = await ApiService.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        phone: phone,
      );
      
      if (response.isSuccess) {
        _user = User.fromJson(response.data!['user']);
        _isAuthenticated = true;
        
        // Subscribe to push notification topics after successful registration
        await _subscribeToTopicsAfterAuth();
        
        _setLoading(false);
        return true;
      } else {
        _error = response.error;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    _setLoading(true);
    
    try {
      await ApiService.logout();
    } catch (e) {
      _error = e.toString();
    }
    
    _user = null;
    _isAuthenticated = false;
    _error = null;
    _setLoading(false);
  }

  // Load user profile
  Future<void> loadUser() async {
    try {
      final response = await ApiService.getUser();
      if (response.isSuccess) {
        _user = response.data;
        _error = null;
      } else {
        _error = response.error;
      }
    } catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }

  // Refresh user profile (alias for loadUser for consistency)
  Future<void> refreshUser() async {
    await loadUser();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Subscribe to push notification topics after authentication
  Future<void> _subscribeToTopicsAfterAuth() async {
    try {
      // Always subscribe to all_users for general announcements
      await PushNotificationService.subscribeToTopic('all_users');
      
      debugPrint('Subscribed to push notification topics after auth');
    } catch (e) {
      debugPrint('Error subscribing to topics after auth: $e');
      // Don't throw error as this shouldn't block authentication flow
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
