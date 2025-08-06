import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class CompassNavigationScreen extends StatefulWidget {
  final double startLatitude;
  final double startLongitude;
  final double endLatitude;
  final double endLongitude;
  final String destinationName;

  const CompassNavigationScreen({
    super.key,
    required this.startLatitude,
    required this.startLongitude,
    required this.endLatitude,
    required this.endLongitude,
    required this.destinationName,
  });

  @override
  State<CompassNavigationScreen> createState() => _CompassNavigationScreenState();
}

class _CompassNavigationScreenState extends State<CompassNavigationScreen>
    with TickerProviderStateMixin {
  late AnimationController _compassController;
  late AnimationController _pulseController;
  double _bearing = 0.0;
  double _distance = 0.0;
  double _deviceHeading = 0.0; // Device orientation from gyroscope
  String _directions = 'Calculating route...';
  Timer? _updateTimer;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  StreamSubscription<MagnetometerEvent>? _magnetometerSubscription;
  StreamSubscription<Position>? _positionSubscription;
  
  // Current location tracking
  double _currentLatitude = 0.0;
  double _currentLongitude = 0.0;
  
  // For compass calculation
  double _magnetometerX = 0.0;
  double _magnetometerY = 0.0;
  
  // For compass stabilization
  List<double> _headingHistory = [];
  static const int _headingHistorySize = 5;

  @override
  void initState() {
    super.initState();
    _compassController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    // Initialize current location
    _currentLatitude = widget.startLatitude;
    _currentLongitude = widget.startLongitude;
    
    _calculateBearing();
    _startLocationUpdates();
    _initializeSensors();
  }

  @override
  void dispose() {
    _compassController.dispose();
    _pulseController.dispose();
    _updateTimer?.cancel();
    _gyroscopeSubscription?.cancel();
    _magnetometerSubscription?.cancel();
    _positionSubscription?.cancel();
    super.dispose();
  }

  void _initializeSensors() {
    try {
      // Listen to magnetometer for compass direction with higher frequency
      _magnetometerSubscription = magnetometerEventStream(
        samplingPeriod: const Duration(milliseconds: 100), // Higher frequency for smoother updates
      ).listen((MagnetometerEvent event) {
        _magnetometerX = event.x;
        _magnetometerY = event.y;
        _updateDeviceHeading();
      });

      if (kDebugMode) {
        print('CompassNavigation: Sensors initialized with high accuracy');
      }
    } catch (e) {
      if (kDebugMode) {
        print('CompassNavigation: Error initializing sensors: $e');
      }
    }
  }

  void _updateDeviceHeading() {
    // Calculate heading from magnetometer data
    double rawHeading = math.atan2(_magnetometerY, _magnetometerX) * (180 / math.pi);
    
    // Normalize to 0-360 degrees
    rawHeading = (rawHeading + 360) % 360;
    
    // Add to history for smoothing
    _headingHistory.add(rawHeading);
    if (_headingHistory.length > _headingHistorySize) {
      _headingHistory.removeAt(0);
    }
    
    // Calculate smoothed heading using moving average
    double smoothedHeading = _calculateSmoothedHeading();
    
    setState(() {
      _deviceHeading = smoothedHeading;
    });
    
    // Update compass animation with smooth transition
    _compassController.animateTo((_bearing - _deviceHeading) / 360);
  }
  
  double _calculateSmoothedHeading() {
    if (_headingHistory.isEmpty) return 0.0;
    
    // Handle the circular nature of angles (0° and 360° are the same)
    double sumSin = 0.0;
    double sumCos = 0.0;
    
    for (double heading in _headingHistory) {
      double radians = heading * (math.pi / 180);
      sumSin += math.sin(radians);
      sumCos += math.cos(radians);
    }
    
    double avgRadians = math.atan2(sumSin / _headingHistory.length, sumCos / _headingHistory.length);
    double avgHeading = (avgRadians * (180 / math.pi) + 360) % 360;
    
    return avgHeading;
  }

  Color _getDistanceColor(double distance) {
    if (distance <= 50) {
      return Colors.green; // Arriving - within 50 meters
    } else if (distance <= 200) {
      return Colors.blue; // In right direction - within 200 meters
    } else {
      return Colors.red; // Far away - more than 200 meters
    }
  }
  
  String _getDistanceStatus(double distance) {
    if (distance <= 50) {
      return 'Arriving';
    } else if (distance <= 200) {
      return 'Getting closer';
    } else {
      return 'Far away';
    }
  }

  IconData _getFacilityIcon(String destinationName) {
    final name = destinationName.toLowerCase();
    
    if (name.contains('stage') || name.contains('performance')) {
      return Icons.music_note;
    } else if (name.contains('food') || name.contains('restaurant') || name.contains('dining')) {
      return Icons.restaurant;
    } else if (name.contains('restroom') || name.contains('bathroom') || name.contains('toilet')) {
      return Icons.wc;
    } else if (name.contains('parking') || name.contains('car')) {
      return Icons.local_parking;
    } else if (name.contains('medical') || name.contains('first aid') || name.contains('health')) {
      return Icons.medical_services;
    } else if (name.contains('info') || name.contains('help') || name.contains('service')) {
      return Icons.info;
    } else if (name.contains('merchandise') || name.contains('shop') || name.contains('store')) {
      return Icons.shopping_bag;
    } else if (name.contains('entrance') || name.contains('gate') || name.contains('entry')) {
      return Icons.login;
    } else if (name.contains('exit')) {
      return Icons.logout;
    } else if (name.contains('security')) {
      return Icons.security;
    } else {
      return Icons.location_pin;
    }
  }

  void _calculateBearing() {
    // Use current location instead of start location
    final lat1Rad = _currentLatitude * (math.pi / 180);
    final lat2Rad = widget.endLatitude * (math.pi / 180);
    final deltaLngRad = (widget.endLongitude - _currentLongitude) * (math.pi / 180);

    final x = math.sin(deltaLngRad) * math.cos(lat2Rad);
    final y = math.cos(lat1Rad) * math.sin(lat2Rad) - 
              math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(deltaLngRad);

    final bearingRad = math.atan2(x, y);
    final bearing = (bearingRad * (180 / math.pi) + 360) % 360;

    // Calculate distance using Haversine formula with current location
    const earthRadius = 6371000; // meters
    final dLat = lat2Rad - lat1Rad;
    final dLng = deltaLngRad;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
              math.cos(lat1Rad) * math.cos(lat2Rad) *
              math.sin(dLng / 2) * math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    final distance = earthRadius * c;

    setState(() {
      _bearing = bearing;
      _distance = distance;
      _directions = _getDirectionText(bearing);
    });

    // Update compass animation with device heading compensation
    _compassController.animateTo((_bearing - _deviceHeading) / 360);
  }

  String _getDirectionText(double bearing) {
    if (bearing >= 337.5 || bearing < 22.5) return 'Head North';
    if (bearing >= 22.5 && bearing < 67.5) return 'Head Northeast';
    if (bearing >= 67.5 && bearing < 112.5) return 'Head East';
    if (bearing >= 112.5 && bearing < 157.5) return 'Head Southeast';
    if (bearing >= 157.5 && bearing < 202.5) return 'Head South';
    if (bearing >= 202.5 && bearing < 247.5) return 'Head Southwest';
    if (bearing >= 247.5 && bearing < 292.5) return 'Head West';
    if (bearing >= 292.5 && bearing < 337.5) return 'Head Northwest';
    return 'Calculating direction...';
  }

  void _startLocationUpdates() {
    // Start listening to location changes with highest accuracy
    try {
      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation, // Highest accuracy
          distanceFilter: 0, // Update with any movement
          timeLimit: Duration(seconds: 10), // Timeout for position requests
        ),
      ).listen((Position position) {
        setState(() {
          _currentLatitude = position.latitude;
          _currentLongitude = position.longitude;
        });
        
        // Recalculate bearing and distance with new position
        _calculateBearing();
        
        // Check if arrived at destination (within 10 meters)
        if (_distance <= 10) {
          _positionSubscription?.cancel();
          _showArrivalDialog();
        }
        
        if (kDebugMode) {
          print('CompassNavigation: Location updated - Lat: ${position.latitude}, Lng: ${position.longitude}, Distance: ${_formatDistance(_distance)}, Accuracy: ${position.accuracy}m');
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('CompassNavigation: Error starting location updates: $e');
      }
      
      // Fallback to timer-based updates
      _updateTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
        _calculateBearing();
        
        // Stop when very close to destination (within 5 meters)
        if (_distance <= 5) {
          timer.cancel();
          _showArrivalDialog();
        }
      });
    }
  }

  void _showArrivalDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🎉 You\'ve Arrived!'),
        content: Text('Welcome to ${widget.destinationName}!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to map
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _formatDistance(double distance) {
    if (distance < 1000) {
      return '${distance.round()}m';
    } else {
      return '${(distance / 1000).toStringAsFixed(1)}km';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'Navigate to ${widget.destinationName}',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Distance info with color coding
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getDistanceColor(_distance), width: 2),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Distance:',
                          style: TextStyle(
                            color: Colors.grey.shade300,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          _formatDistance(_distance),
                          style: TextStyle(
                            color: _getDistanceColor(_distance),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.circle,
                          color: _getDistanceColor(_distance),
                          size: 12,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getDistanceStatus(_distance),
                          style: TextStyle(
                            color: _getDistanceColor(_distance),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Compass
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Pulse animation with distance color
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Container(
                            width: 300 + (_pulseController.value * 50),
                            height: 300 + (_pulseController.value * 50),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _getDistanceColor(_distance).withOpacity(1 - _pulseController.value),
                                width: 3,
                              ),
                            ),
                          );
                        },
                      ),
                      
                      // Additional distance rings
                      Container(
                        width: 320,
                        height: 320,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _getDistanceColor(_distance).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                      ),
                      
                      Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _getDistanceColor(_distance).withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                      ),
                      
                      // Compass background
                      Container(
                        width: 300,
                        height: 300,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.grey.shade800,
                              Colors.grey.shade900,
                            ],
                          ),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                      
                      // Compass markers
                      ...List.generate(8, (index) {
                        final angle = (index * 45) * (math.pi / 180);
                        final directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
                        return Transform.translate(
                          offset: Offset(
                            math.sin(angle) * 120,
                            -math.cos(angle) * 120,
                          ),
                          child: Text(
                            directions[index],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }),
                      
                      // Facility target icon on compass edge (with color coding)
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final facilityColor = _getDistanceColor(_distance);
                          return Transform.translate(
                            offset: Offset(
                              math.sin(_bearing * (math.pi / 180)) * 140,
                              -math.cos(_bearing * (math.pi / 180)) * 140,
                            ),
                            child: Container(
                              width: 45 + (_pulseController.value * 10),
                              height: 45 + (_pulseController.value * 10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: facilityColor,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: facilityColor.withOpacity(0.6 - _pulseController.value * 0.4),
                                    blurRadius: 12 + (_pulseController.value * 8),
                                    spreadRadius: 3 + (_pulseController.value * 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _getFacilityIcon(widget.destinationName),
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                          );
                        },
                      ),
                      
                      // Direction arrow
                      AnimatedBuilder(
                        animation: _compassController,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: (_bearing - _deviceHeading) * (math.pi / 180),
                            child: const Icon(
                              Icons.navigation,
                              size: 80,
                              color: Colors.red,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Direction text with color coding
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _getDistanceColor(_distance),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: _getDistanceColor(_distance).withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      _directions,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'to ${widget.destinationName}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getDistanceStatus(_distance).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Stop navigation button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Stop Navigation',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
