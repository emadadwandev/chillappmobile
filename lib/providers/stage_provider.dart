import 'package:flutter/foundation.dart';
import '../models/stage.dart';
import '../models/performance.dart';
import '../services/api_service.dart';

class StageProvider with ChangeNotifier {
  List<Stage> _stages = [];
  List<Stage> get stages => List.unmodifiable(_stages);
  
  List<Stage> _festivalStages = [];
  List<Stage> get festivalStages => List.unmodifiable(_festivalStages);
  
  Map<int, List<Performance>> _stagePerformances = {};
  Map<int, List<Performance>> get stagePerformances => Map.unmodifiable(_stagePerformances);
  
  Stage? _selectedStage;
  Stage? get selectedStage => _selectedStage;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String? _error;
  String? get error => _error;

  Future<void> loadStages() async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('Loading all stages');
      final response = await ApiService.getStages();
      
      if (response.isSuccess) {
        debugPrint('API response successful, data: ${response.data}');
        _stages = response.data ?? [];
        debugPrint('Loaded ${_stages.length} stages');
      } else {
        debugPrint('API response failed: ${response.error}');
        _setError(response.error ?? 'Failed to load stages');
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading stages: $e');
      debugPrint('Stack trace: $stackTrace');
      _setError('Network error: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadFestivalStages(int festivalId) async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('Loading stages for festival ID: $festivalId');
      final response = await ApiService.getFestivalStages(festivalId);
      
      if (response.isSuccess) {
        debugPrint('API response successful, data: ${response.data}');
        _festivalStages = response.data ?? [];
        debugPrint('Loaded ${_festivalStages.length} festival stages');
      } else {
        debugPrint('API response failed: ${response.error}');
        _setError(response.error ?? 'Failed to load festival stages');
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading festival stages: $e');
      debugPrint('Stack trace: $stackTrace');
      _setError('Network error: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadStagePerformances(int stageId) async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('Loading performances for stage ID: $stageId');
      final response = await ApiService.getStagePerformances(stageId);
      
      if (response.isSuccess) {
        debugPrint('API response successful, data: ${response.data}');
        final performances = response.data ?? [];
        _stagePerformances[stageId] = performances;
        debugPrint('Loaded ${performances.length} stage performances');
      } else {
        debugPrint('API response failed: ${response.error}');
        _setError(response.error ?? 'Failed to load stage performances');
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading stage performances: $e');
      debugPrint('Stack trace: $stackTrace');
      _setError('Network error: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadStageWithPerformances(int stageId) async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('Loading stage with performances for stage ID: $stageId');
      final response = await ApiService.getStageWithPerformances(stageId);
      
      if (response.isSuccess) {
        debugPrint('API response successful');
        final stageData = response.data;
        if (stageData != null) {
          _selectedStage = Stage.fromJson(stageData);
          // Extract performances if they exist in the response
          if (stageData['performances'] != null) {
            final performances = (stageData['performances'] as List)
                .map((json) => Performance.fromJson(json))
                .toList();
            _stagePerformances[stageId] = performances;
            debugPrint('Loaded stage with ${performances.length} performances');
          }
        }
      } else {
        debugPrint('API response failed: ${response.error}');
        _setError(response.error ?? 'Failed to load stage with performances');
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading stage with performances: $e');
      debugPrint('Stack trace: $stackTrace');
      _setError('Network error: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  List<Performance> getPerformancesForStage(int stageId) {
    return _stagePerformances[stageId] ?? [];
  }

  void clearStagePerformances() {
    _stagePerformances.clear();
    notifyListeners();
  }

  void clearSelectedStage() {
    _selectedStage = null;
    notifyListeners();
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
}
