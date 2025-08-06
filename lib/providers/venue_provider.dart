import 'package:flutter/foundation.dart';
import '../models/venue_map.dart';
import '../models/venue_facility.dart';
import '../services/venue_map_service.dart';
import '../services/venue_navigation_service.dart';

class VenueProvider with ChangeNotifier {
  final VenueMapService _venueMapService = VenueMapService();

  VenueMap? _venueMap;
  List<VenueFacility> _facilities = [];
  List<VenueFacility> _filteredFacilities = [];
  String _selectedFacilityType = 'all';
  bool _isLoading = false;
  String? _error;

  // Getters
  VenueMap? get venueMap => _venueMap;
  List<VenueFacility> get facilities => _facilities;
  List<VenueFacility> get filteredFacilities => _filteredFacilities;
  String get selectedFacilityType => _selectedFacilityType;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get unique facility types
  List<String> get facilityTypes {
    final types = _facilities.map((f) => f.type).toSet().toList();
    types.sort();
    return ['all', ...types];
  }

  // Load venue map and facilities
  Future<void> loadVenueData({String? festivalId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load venue map
      final venueMapResponse = await _venueMapService.getVenueMap(festivalId: festivalId);
      if (venueMapResponse.isSuccess) {
        _venueMap = venueMapResponse.data;
        // Update navigation service with venue center
        if (_venueMap != null) {
          VenueNavigationService.updateVenueCenter(
            _venueMap!.centerLatitude,
            _venueMap!.centerLongitude,
          );
        }
      } else {
        _error = venueMapResponse.error;
      }

      // Load facilities
      final facilitiesResponse = await _venueMapService.getFacilities();
      if (facilitiesResponse.isSuccess) {
        _facilities = facilitiesResponse.data ?? [];
        _filterFacilities();
      } else {
        _error = facilitiesResponse.error;
      }
    } catch (e) {
      _error = 'Failed to load venue data: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Filter facilities by type
  void setFacilityTypeFilter(String type) {
    _selectedFacilityType = type;
    _filterFacilities();
    notifyListeners();
  }

  void _filterFacilities() {
    if (_selectedFacilityType == 'all') {
      _filteredFacilities = List.from(_facilities);
    } else {
      _filteredFacilities = _facilities.where((f) => f.type == _selectedFacilityType).toList();
    }
  }

  // Search facilities
  Future<List<VenueFacility>> searchFacilities(String query) async {
    try {
      final response = await _venueMapService.searchFacilities(query);
      if (response.isSuccess) {
        return response.data ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Get nearby facilities
  Future<List<VenueFacility>> getNearbyFacilities({
    required double latitude,
    required double longitude,
    double? radius,
  }) async {
    try {
      final response = await _venueMapService.getNearbyFacilities(
        latitude: latitude,
        longitude: longitude,
        radius: radius,
      );
      if (response.isSuccess) {
        return response.data ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Get facility by ID
  Future<VenueFacility?> getFacilityById(String facilityId) async {
    try {
      final response = await _venueMapService.getFacilityById(facilityId);
      if (response.isSuccess) {
        return response.data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Clear data
  void clearData() {
    _venueMap = null;
    _facilities = [];
    _filteredFacilities = [];
    _selectedFacilityType = 'all';
    _error = null;
    notifyListeners();
  }

  // Refresh data
  Future<void> refresh({String? festivalId}) async {
    await loadVenueData(festivalId: festivalId);
  }
}
