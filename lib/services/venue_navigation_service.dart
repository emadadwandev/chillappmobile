import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/venue_facility.dart';
import '../screens/navigation/compass_navigation_screen.dart';

class VenueNavigationService {
  static final VenueNavigationService _instance = VenueNavigationService._internal();
  factory VenueNavigationService() => _instance;
  VenueNavigationService._internal();

  // Default venue center coordinates (can be updated from venue map)
  static double _venueLatitude = 40.7739;
  static double _venueLongitude = -73.9587;

  static void updateVenueCenter(double latitude, double longitude) {
    _venueLatitude = latitude;
    _venueLongitude = longitude;
  }

  // Calculate distance between two points using Haversine formula
  static double calculateDistance(
    double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371000; // meters
    
    final lat1Rad = lat1 * (math.pi / 180);
    final lat2Rad = lat2 * (math.pi / 180);
    final deltaLat = (lat2 - lat1) * (math.pi / 180);
    final deltaLon = (lon2 - lon1) * (math.pi / 180);

    final a = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
              math.cos(lat1Rad) * math.cos(lat2Rad) *
              math.sin(deltaLon / 2) * math.sin(deltaLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return earthRadius * c;
  }

  // Calculate bearing from point A to point B
  static double calculateBearing(
    double lat1, double lon1, double lat2, double lon2) {
    final lat1Rad = lat1 * (math.pi / 180);
    final lat2Rad = lat2 * (math.pi / 180);
    final deltaLonRad = (lon2 - lon1) * (math.pi / 180);

    final x = math.sin(deltaLonRad) * math.cos(lat2Rad);
    final y = math.cos(lat1Rad) * math.sin(lat2Rad) - 
              math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(deltaLonRad);

    final bearingRad = math.atan2(x, y);
    return (bearingRad * (180 / math.pi) + 360) % 360;
  }

  // Format distance for display
  static String formatDistance(double distance) {
    if (distance < 1000) {
      return '${distance.round()}m';
    } else {
      return '${(distance / 1000).toStringAsFixed(1)}km';
    }
  }

  // Get walking time estimate (assuming 1.4 m/s walking speed)
  static String getWalkingTime(double distance) {
    final seconds = (distance / 1.4).round();
    if (seconds < 60) {
      return '${seconds}s';
    } else if (seconds < 3600) {
      final minutes = (seconds / 60).round();
      return '${minutes}min';
    } else {
      final hours = seconds ~/ 3600;
      final minutes = (seconds % 3600) ~/ 60;
      return '${hours}h ${minutes}min';
    }
  }

  // Show navigation options dialog
  static void showNavigationOptions(
    BuildContext context, 
    VenueFacility facility,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => NavigationOptionsSheet(facility: facility),
    );
  }

  // Navigate to compass screen
  static void navigateWithCompass(
    BuildContext context,
    double startLat,
    double startLng,
    VenueFacility facility,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompassNavigationScreen(
          startLatitude: startLat,
          startLongitude: startLng,
          endLatitude: facility.latitude,
          endLongitude: facility.longitude,
          destinationName: facility.name,
        ),
      ),
    );
  }

  // Get simple walking directions
  static List<String> getWalkingDirections(
    double startLat, double startLng, VenueFacility facility) {
    final distance = calculateDistance(startLat, startLng, facility.latitude, facility.longitude);
    final bearing = calculateBearing(startLat, startLng, facility.latitude, facility.longitude);
    
    List<String> directions = [];
    
    // Add initial direction
    directions.add("Head ${_getCompassDirection(bearing)} towards ${facility.name}");
    
    // Add distance info
    directions.add("Walk approximately ${formatDistance(distance)} (${getWalkingTime(distance)})");
    
    // Add landmark-based directions based on facility type
    switch (facility.type.toLowerCase()) {
      case 'stage':
        directions.add("Listen for music and follow the crowd");
        directions.add("Look for stage lighting and sound equipment");
        break;
      case 'food':
      case 'food_vendor':
        directions.add("Look for food trucks and dining areas");
        directions.add("Follow the aroma of food");
        break;
      case 'restroom':
        directions.add("Look for restroom signs and queues");
        directions.add("Follow other festival-goers heading in the same direction");
        break;
      case 'entrance':
        directions.add("Look for security checkpoints and entry gates");
        directions.add("Follow exit/entry signs");
        break;
      case 'information':
        directions.add("Look for information booths with staff");
        directions.add("Usually located near main pathways");
        break;
      case 'medical':
        directions.add("Look for red cross signs and medical tents");
        directions.add("Usually well-marked with clear signage");
        break;
    }
    
    directions.add("You'll arrive at ${facility.name}");
    
    return directions;
  }

  static String _getCompassDirection(double bearing) {
    if (bearing >= 337.5 || bearing < 22.5) return 'North';
    if (bearing >= 22.5 && bearing < 67.5) return 'Northeast';
    if (bearing >= 67.5 && bearing < 112.5) return 'East';
    if (bearing >= 112.5 && bearing < 157.5) return 'Southeast';
    if (bearing >= 157.5 && bearing < 202.5) return 'South';
    if (bearing >= 202.5 && bearing < 247.5) return 'Southwest';
    if (bearing >= 247.5 && bearing < 292.5) return 'West';
    if (bearing >= 292.5 && bearing < 337.5) return 'Northwest';
    return 'North';
  }
}

class NavigationOptionsSheet extends StatelessWidget {
  final VenueFacility facility;

  const NavigationOptionsSheet({super.key, required this.facility});

  @override
  Widget build(BuildContext context) {
    // Use venue center as default start point
    final startLat = VenueNavigationService._venueLatitude;
    final startLng = VenueNavigationService._venueLongitude;
    
    final distance = VenueNavigationService.calculateDistance(
      startLat, startLng, facility.latitude, facility.longitude);
    final walkingTime = VenueNavigationService.getWalkingTime(distance);

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                _getFacilityIcon(facility.type),
                color: _getFacilityColor(facility.type),
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      facility.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${VenueNavigationService.formatDistance(distance)} away • $walkingTime walk',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Navigation options
          _buildNavigationOption(
            context,
            icon: Icons.navigation,
            title: 'Compass Navigation',
            subtitle: 'Live compass pointing to destination',
            onTap: () {
              Navigator.pop(context);
              VenueNavigationService.navigateWithCompass(
                context, startLat, startLng, facility);
            },
          ),
          
          const SizedBox(height: 12),
          
          _buildNavigationOption(
            context,
            icon: Icons.directions_walk,
            title: 'Walking Directions',
            subtitle: 'Step-by-step directions',
            onTap: () {
              Navigator.pop(context);
              _showWalkingDirections(context, startLat, startLng);
            },
          ),
          
          const SizedBox(height: 12),
          
          _buildNavigationOption(
            context,
            icon: Icons.info_outline,
            title: 'Location Info',
            subtitle: 'View facility details',
            onTap: () {
              Navigator.pop(context);
              _showLocationInfo(context);
            },
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildNavigationOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade800,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade700),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey.shade400, size: 16),
          ],
        ),
      ),
    );
  }

  void _showWalkingDirections(BuildContext context, double startLat, double startLng) {
    final directions = VenueNavigationService.getWalkingDirections(
      startLat, startLng, facility);
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WalkingDirectionsScreen(
          facility: facility,
          directions: directions,
        ),
      ),
    );
  }

  void _showLocationInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: Text(
          facility.name,
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              facility.description.isNotEmpty ? facility.description : 'No description available',
              style: TextStyle(color: Colors.grey.shade300),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.category, color: Colors.grey.shade400),
                const SizedBox(width: 8),
                Text(
                  facility.typeName,
                  style: TextStyle(color: Colors.grey.shade300),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on, color: Colors.grey.shade400),
                const SizedBox(width: 8),
                Text(
                  '${facility.latitude.toStringAsFixed(4)}, ${facility.longitude.toStringAsFixed(4)}',
                  style: TextStyle(color: Colors.grey.shade300),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  IconData _getFacilityIcon(String type) {
    switch (type.toLowerCase()) {
      case 'stage': return Icons.music_note;
      case 'food':
      case 'food_vendor': return Icons.restaurant;
      case 'restroom': return Icons.wc;
      case 'entrance': return Icons.login;
      case 'information': return Icons.info;
      case 'medical': return Icons.medical_services;
      case 'merchandise': return Icons.shopping_bag;
      case 'parking': return Icons.local_parking;
      case 'bar': return Icons.local_bar;
      default: return Icons.place;
    }
  }

  Color _getFacilityColor(String type) {
    switch (type.toLowerCase()) {
      case 'stage': return const Color(0xFF9C27B0);
      case 'food':
      case 'food_vendor': return const Color(0xFFFF9800);
      case 'restroom': return const Color(0xFF2196F3);
      case 'entrance': return const Color(0xFF795548);
      case 'information': return const Color(0xFF00BCD4);
      case 'medical': return const Color(0xFFF44336);
      case 'merchandise': return const Color(0xFF4CAF50);
      case 'parking': return const Color(0xFF607D8B);
      case 'bar': return const Color(0xFF9E9E9E);
      default: return const Color(0xFF9E9E9E);
    }
  }
}

class WalkingDirectionsScreen extends StatelessWidget {
  final VenueFacility facility;
  final List<String> directions;

  const WalkingDirectionsScreen({
    super.key,
    required this.facility,
    required this.directions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'Walking to ${facility.name}',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Header info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.directions_walk, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          facility.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          facility.typeName,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Directions list
            Expanded(
              child: ListView.builder(
                itemCount: directions.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade900,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade700),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            directions[index],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      VenueNavigationService.navigateWithCompass(
                        context, 
                        VenueNavigationService._venueLatitude,
                        VenueNavigationService._venueLongitude,
                        facility,
                      );
                    },
                    icon: const Icon(Icons.navigation),
                    label: const Text('Use Compass'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
