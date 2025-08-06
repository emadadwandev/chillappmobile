import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../models/venue_facility.dart';
import '../../providers/venue_provider.dart';
import '../navigation/compass_navigation_screen.dart';
import '../../widgets/facility_info_card.dart';

class VenueMapScreen extends StatefulWidget {
  const VenueMapScreen({super.key});

  @override
  State<VenueMapScreen> createState() => _VenueMapScreenState();
}

class _VenueMapScreenState extends State<VenueMapScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Position? _currentPosition;
  VenueFacility? _selectedFacility;

  // Facility type colors
  final Map<String, Color> _facilityColors = {
    'stage': Colors.purple,
    'food': Colors.orange,
    'restroom': Colors.blue,
    'medical': Colors.red,
    'merchandise': Colors.green,
    'entrance': Colors.brown,
    'parking': Colors.grey,
  };

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    await _requestLocationPermission();
    await _getCurrentLocation();
    
    // Load venue data using provider
    final venueProvider = context.read<VenueProvider>();
    await venueProvider.loadVenueData();
  }

  Future<void> _requestLocationPermission() async {
    final permission = await Permission.location.request();
    if (permission.isDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location permission is required for navigation features'),
        ),
      );
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  void _createMarkers(List<VenueFacility> facilities) {
    _markers = facilities.map((facility) {
      return Marker(
        markerId: MarkerId(facility.id),
        position: LatLng(facility.latitude, facility.longitude),
        infoWindow: InfoWindow(
          title: facility.name,
          snippet: facility.description,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          _getMarkerHue(facility.type),
        ),
        onTap: () => _showFacilityDetails(facility),
      );
    }).toSet();

    // Add current location marker if available
    if (_currentPosition != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          infoWindow: const InfoWindow(title: 'Your Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      );
    }
  }

  double _getMarkerHue(String facilityType) {
    switch (facilityType) {
      case 'stage':
        return BitmapDescriptor.hueViolet;
      case 'food':
        return BitmapDescriptor.hueOrange;
      case 'restroom':
        return BitmapDescriptor.hueBlue;
      case 'medical':
        return BitmapDescriptor.hueRed;
      case 'merchandise':
        return BitmapDescriptor.hueGreen;
      case 'entrance':
        return BitmapDescriptor.hueRose;
      case 'parking':
        return BitmapDescriptor.hueYellow;
      default:
        return BitmapDescriptor.hueRed;
    }
  }

  void _showFacilityDetails(VenueFacility facility) {
    setState(() {
      _selectedFacility = facility;
    });
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FacilityInfoCard(
        facility: facility,
        onNavigate: () => _navigateToFacility(facility),
        onClose: () {
          Navigator.pop(context);
          setState(() {
            _selectedFacility = null;
          });
        },
      ),
    );
  }

  void _navigateToFacility(VenueFacility facility) {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Current location not available'),
        ),
      );
      return;
    }

    Navigator.pop(context); // Close bottom sheet
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompassNavigationScreen(
          startLatitude: _currentPosition!.latitude,
          startLongitude: _currentPosition!.longitude,
          endLatitude: facility.latitude,
          endLongitude: facility.longitude,
          destinationName: facility.name,
        ),
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  Widget _buildFacilityTypeFilter() {
    return Consumer<VenueProvider>(
      builder: (context, venueProvider, child) {
        final facilityTypes = venueProvider.facilityTypes;
        
        return Container(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: facilityTypes.length,
            itemBuilder: (context, index) {
              final type = facilityTypes[index];
              final isSelected = type == venueProvider.selectedFacilityType;
              
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(
                    type == 'all' ? 'All' : type.toUpperCase(),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    venueProvider.setFacilityTypeFilter(type);
                  },
                  backgroundColor: Colors.grey.shade200,
                  selectedColor: _facilityColors[type] ?? Colors.blue,
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Venue Map',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () async {
              await _getCurrentLocation();
              if (_currentPosition != null && _mapController != null) {
                _mapController!.animateCamera(
                  CameraUpdate.newCameraPosition(
                    CameraPosition(
                      target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                      zoom: 18,
                    ),
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<VenueProvider>().refresh();
            },
          ),
        ],
      ),
      body: Consumer<VenueProvider>(
        builder: (context, venueProvider, child) {
          if (venueProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (venueProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${venueProvider.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => venueProvider.refresh(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Update markers when facilities change
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _createMarkers(venueProvider.filteredFacilities);
            setState(() {});
          });

          return Column(
            children: [
              _buildFacilityTypeFilter(),
              Expanded(
                child: GoogleMap(
                  onMapCreated: _onMapCreated,
                  initialCameraPosition: CameraPosition(
                    target: venueProvider.venueMap != null
                        ? LatLng(venueProvider.venueMap!.centerLatitude, venueProvider.venueMap!.centerLongitude)
                        : const LatLng(0, 0),
                    zoom: venueProvider.venueMap?.defaultZoom ?? 16,
                  ),
                  markers: _markers,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomGesturesEnabled: true,
                  scrollGesturesEnabled: true,
                  tiltGesturesEnabled: true,
                  rotateGesturesEnabled: true,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
