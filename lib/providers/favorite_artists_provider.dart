import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../models/artist.dart';

class FavoriteArtistsProvider with ChangeNotifier {
  List<Artist> _favoriteArtists = [];
  bool _isLoading = false;
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _storageKey = 'favorite_artists';

  List<Artist> get favoriteArtists => _favoriteArtists;
  bool get isLoading => _isLoading;

  bool isFavorite(int artistId) {
    return _favoriteArtists.any((artist) => artist.id == artistId);
  }

  Future<void> loadFavoriteArtists() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load from local storage
      final storedData = await _storage.read(key: _storageKey);
      if (storedData != null) {
        final List<dynamic> jsonList = jsonDecode(storedData);
        _favoriteArtists = jsonList.map((json) => Artist.fromJson(json)).toList();
      } else {
        _favoriteArtists = [];
      }
      
    } catch (e) {
      debugPrint('Error loading favorite artists: $e');
      _favoriteArtists = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveFavoriteArtists() async {
    try {
      final jsonList = _favoriteArtists.map((artist) => artist.toJson()).toList();
      await _storage.write(key: _storageKey, value: jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Error saving favorite artists: $e');
    }
  }

  Future<bool> addToFavorites(Artist artist) async {
    try {
      // Check if already favorite
      if (isFavorite(artist.id)) {
        return false;
      }

      // Add to local list
      _favoriteArtists.add(artist.copyWith(isFavorite: true));
      notifyListeners();
      
      // Save to storage
      await _saveFavoriteArtists();
      
      return true;
    } catch (e) {
      debugPrint('Error adding artist to favorites: $e');
      return false;
    }
  }

  Future<bool> removeFromFavorites(int artistId) async {
    try {
      // Remove from local list
      _favoriteArtists.removeWhere((artist) => artist.id == artistId);
      notifyListeners();
      
      // Save to storage
      await _saveFavoriteArtists();
      
      return true;
    } catch (e) {
      debugPrint('Error removing artist from favorites: $e');
      return false;
    }
  }

  Future<void> toggleFavorite(Artist artist) async {
    if (isFavorite(artist.id)) {
      await removeFromFavorites(artist.id);
    } else {
      await addToFavorites(artist);
    }
  }

  // Clear all favorites (useful for logout or reset)
  Future<void> clearFavorites() async {
    try {
      _favoriteArtists.clear();
      await _storage.delete(key: _storageKey);
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing favorites: $e');
    }
  }
}
