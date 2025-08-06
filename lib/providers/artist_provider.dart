import 'package:flutter/material.dart';
import '../models/artist.dart';
import '../services/api_service.dart';

class ArtistProvider extends ChangeNotifier {
  List<Artist> _artists = [];
  Artist? _currentArtist;
  bool _isLoading = false;
  String? _error;
  bool _hasMorePages = true;
  int _currentPage = 1;
  String? _searchQuery;
  String? _selectedGenre;

  // Getters
  List<Artist> get artists => _artists;
  Artist? get currentArtist => _currentArtist;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMorePages => _hasMorePages;
  String? get searchQuery => _searchQuery;
  String? get selectedGenre => _selectedGenre;

  // Load artists with pagination
  Future<void> loadArtists({
    bool refresh = false,
    String? search,
    String? genre,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _artists.clear();
      _hasMorePages = true;
    }

    if (!_hasMorePages || _isLoading) return;

    _setLoading(true);
    _searchQuery = search;
    _selectedGenre = genre;

    try {
      final response = await ApiService.getArtists(
        search: search,
        genre: genre,
        page: _currentPage,
      );

      if (response.isSuccess) {
        if (refresh) {
          _artists = response.data!;
        } else {
          _artists.addAll(response.data!);
        }

        // Check pagination
        if (response.pagination != null) {
          final currentPage = response.pagination!['current_page'];
          final lastPage = response.pagination!['last_page'];
          _hasMorePages = currentPage < lastPage;
          _currentPage = currentPage + 1;
        }

        _error = null;
      } else {
        _error = response.error;
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  // Load specific artist
  Future<void> loadArtist(int id) async {
    _setLoading(true);
    try {
      final response = await ApiService.getArtist(id);
      if (response.isSuccess) {
        _currentArtist = response.data;
        _error = null;
      } else {
        _error = response.error;
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  // Search artists
  Future<void> searchArtists(String query) async {
    await loadArtists(refresh: true, search: query, genre: _selectedGenre);
  }

  // Filter by genre
  Future<void> filterByGenre(String? genre) async {
    await loadArtists(refresh: true, search: _searchQuery, genre: genre);
  }

  // Load more artists (pagination)
  Future<void> loadMoreArtists() async {
    await loadArtists(search: _searchQuery, genre: _selectedGenre);
  }

  // Toggle favorite status
  void toggleFavorite(int artistId) {
    final index = _artists.indexWhere((artist) => artist.id == artistId);
    if (index != -1) {
      _artists[index] = _artists[index].copyWith(
        isFavorite: !_artists[index].isFavorite,
      );
      notifyListeners();
    }

    if (_currentArtist?.id == artistId) {
      _currentArtist = _currentArtist!.copyWith(
        isFavorite: !_currentArtist!.isFavorite,
      );
      notifyListeners();
    }
  }

  // Set current artist
  void setCurrentArtist(Artist artist) {
    _currentArtist = artist;
    notifyListeners();
  }

  // Clear current artist
  void clearCurrentArtist() {
    _currentArtist = null;
    notifyListeners();
  }

  // Refresh artists
  Future<void> refreshArtists() async {
    await loadArtists(refresh: true);
  }

  // Clear filters and search
  void clearFilters() {
    _searchQuery = null;
    _selectedGenre = null;
    loadArtists(refresh: true);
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
