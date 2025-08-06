import 'package:flutter/foundation.dart';
import '../models/performance.dart';
import '../models/artist.dart';
import '../models/stage.dart';
import '../models/festival.dart';
import '../services/api_service.dart';

class PerformanceProvider with ChangeNotifier {
  List<Performance> _performances = [];
  List<Performance> get performances => List.unmodifiable(_performances);
  
  List<Performance> _artistPerformances = [];
  List<Performance> get artistPerformances => List.unmodifiable(_artistPerformances);
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String? _error;
  String? get error => _error;

  Future<void> loadPerformances() async {
    _setLoading(true);
    _clearError();
    
    try {
      final response = await ApiService.getPerformances();
      
      if (response.isSuccess) {
        _performances = response.data ?? [];
      } else {
        _setError(response.error ?? 'Failed to load performances');
      }
    } catch (e) {
      _setError('Network error: ${e.toString()}');
      debugPrint('Error loading performances: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadPerformancesByDate(DateTime date) async {
    _setLoading(true);
    _clearError();
    
    try {
      // Use general performances endpoint and filter by date
      // This avoids the 404 error from the date-specific endpoint that doesn't exist yet
      debugPrint('Loading all performances and filtering by date: ${date.toString().split(' ')[0]}');
      final allResponse = await ApiService.getPerformances();
      
      if (allResponse.isSuccess) {
        final allPerformances = allResponse.data ?? [];
        debugPrint('Received ${allPerformances.length} total performances from backend');
        
        // Filter performances for the specific date
        final targetDate = DateTime(date.year, date.month, date.day);
        _performances = allPerformances.where((performance) {
          final performanceDate = DateTime(
            performance.startTime.year,
            performance.startTime.month,
            performance.startTime.day,
          );
          return performanceDate.isAtSameMomentAs(targetDate);
        }).toList();
        
        debugPrint('Filtered ${_performances.length} performances for ${date.toString().split(' ')[0]}');
        
        if (_performances.isEmpty) {
          debugPrint('No performances found for this date in backend, using sample data');
          _loadSampleDataForDate(date);
        }
      } else {
        _setError(allResponse.error ?? 'Failed to load performances');
        debugPrint('Backend error: ${allResponse.error}, using sample data');
        // Load sample data for testing when API fails
        _loadSampleDataForDate(date);
      }
    } catch (e) {
      _setError('Network error: ${e.toString()}');
      debugPrint('Network error loading performances: $e, using sample data');
      // Load sample data for testing when network error occurs
      _loadSampleDataForDate(date);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadArtistPerformances(int artistId) async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('Loading performances for artist ID: $artistId');
      final response = await ApiService.getArtistPerformances(artistId);
      
      if (response.isSuccess) {
        debugPrint('API response successful, data: ${response.data}');
        _artistPerformances = response.data ?? [];
        
        // Sort by start time
        _artistPerformances.sort((a, b) => a.startTime.compareTo(b.startTime));
        debugPrint('Loaded ${_artistPerformances.length} performances');
      } else {
        debugPrint('API response failed: ${response.error}');
        _setError(response.error ?? 'Failed to load artist performances');
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading artist performances: $e');
      debugPrint('Stack trace: $stackTrace');
      _setError('Network error: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshPerformances() async {
    await loadPerformances();
  }

  Future<void> refreshArtistPerformances(int artistId) async {
    await loadArtistPerformances(artistId);
  }

  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void _setError(String? error) {
    if (_error != error) {
      _error = error;
      notifyListeners();
    }
  }

  void _clearError() {
    _setError(null);
  }

  void clearArtistPerformances() {
    _artistPerformances = [];
    notifyListeners();
  }

  List<DateTime> getFestivalDays(Festival festival) {
    final days = <DateTime>[];
    final startDate = festival.startDate;
    final endDate = festival.endDate;
    
    var currentDate = DateTime(startDate.year, startDate.month, startDate.day);
    final finalDate = DateTime(endDate.year, endDate.month, endDate.day);
    
    while (currentDate.isBefore(finalDate) || currentDate.isAtSameMomentAs(finalDate)) {
      days.add(currentDate);
      currentDate = currentDate.add(const Duration(days: 1));
    }
    
    return days;
  }

  void _loadSampleDataForDate(DateTime date) {
    // Sample data for testing the schedule screen for specific date
    final targetDate = DateTime(date.year, date.month, date.day);
    
    // Sample stages
    final mainStage = Stage(
      id: 1,
      name: 'Main Stage',
      location: 'Center Field',
      festivalId: 1,
    );
    
    final secondStage = Stage(
      id: 2,
      name: 'Second Stage',
      location: 'East Field',
      festivalId: 1,
    );
    
    final tentStage = Stage(
      id: 3,
      name: 'Tent Stage',
      location: 'The Tent',
      festivalId: 1,
    );
    
    // Sample artists
    final artist1 = Artist(
      id: 1,
      name: 'Electric Dreams',
      bio: 'Electronic music collective',
      genre: 'Electronic',
    );
    
    final artist2 = Artist(
      id: 2,
      name: 'Rock Legends',
      bio: 'Classic rock band',
      genre: 'Rock',
    );
    
    final artist3 = Artist(
      id: 3,
      name: 'Indie Vibes',
      bio: 'Indie folk duo',
      genre: 'Indie Folk',
    );
    
    final artist4 = Artist(
      id: 4,
      name: 'Bass Masters',
      bio: 'Electronic bass music',
      genre: 'Electronic',
    );
    
    final artist5 = Artist(
      id: 5,
      name: 'Acoustic Soul',
      bio: 'Acoustic singer-songwriter',
      genre: 'Acoustic',
    );
    
    final artist6 = Artist(
      id: 6,
      name: 'Dance Floor',
      bio: 'Dance music collective',
      genre: 'Dance',
    );
    
    // Generate sample performances for the target date
    _performances = [
      Performance(
        id: 1,
        artist: artist1,
        stage: mainStage,
        startTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 14, 0),
        endTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 15, 0),
        isInPersonalSchedule: false,
      ),
      Performance(
        id: 2,
        artist: artist2,
        stage: mainStage,
        startTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 15, 30),
        endTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 16, 30),
        isInPersonalSchedule: false,
      ),
      Performance(
        id: 3,
        artist: artist3,
        stage: secondStage,
        startTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 14, 30),
        endTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 15, 30),
        isInPersonalSchedule: false,
      ),
      Performance(
        id: 4,
        artist: artist4,
        stage: tentStage,
        startTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 16, 0),
        endTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 17, 0),
        isInPersonalSchedule: false,
      ),
      Performance(
        id: 5,
        artist: artist5,
        stage: secondStage,
        startTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 17, 0),
        endTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 18, 0),
        isInPersonalSchedule: false,
      ),
      Performance(
        id: 6,
        artist: artist6,
        stage: tentStage,
        startTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 18, 30),
        endTime: DateTime(targetDate.year, targetDate.month, targetDate.day, 19, 30),
        isInPersonalSchedule: false,
      ),
    ];
    
    debugPrint('Loaded ${_performances.length} sample performances for ${targetDate.toString()}');
  }
}
