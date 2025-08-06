import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../services/permission_service.dart';

class PermissionOnboardingScreen extends StatefulWidget {
  final VoidCallback onPermissionsGranted;

  const PermissionOnboardingScreen({
    super.key,
    required this.onPermissionsGranted,
  });

  @override
  State<PermissionOnboardingScreen> createState() => _PermissionOnboardingScreenState();
}

class _PermissionOnboardingScreenState extends State<PermissionOnboardingScreen> {
  final PermissionService _permissionService = PermissionService();
  bool _isRequesting = false;
  int _currentStep = 0;
  
  final List<PermissionStep> _permissionSteps = [
    PermissionStep(
      title: 'Welcome to FestTech!',
      description: 'Let\'s set up your app with the permissions needed for the best festival experience.',
      icon: Icons.celebration,
      color: Colors.purple,
      isIntro: true,
    ),
    PermissionStep(
      title: 'Location Access',
      description: 'Find your way around the festival grounds with interactive maps and precise navigation to stages, food courts, and facilities.',
      icon: Icons.location_on,
      color: Colors.blue,
      permissionType: 'location',
    ),
    PermissionStep(
      title: 'Camera Access',
      description: 'Scan QR codes instantly for event check-ins, exclusive content, and quick access to artist information.',
      icon: Icons.camera_alt,
      color: Colors.green,
      permissionType: 'camera',
    ),
    PermissionStep(
      title: 'Notifications',
      description: 'Get important festival updates, artist alerts, weather warnings, and personalized recommendations.',
      icon: Icons.notifications,
      color: Colors.orange,
      permissionType: 'notification',
    ),
    PermissionStep(
      title: 'Compass Navigation',
      description: 'Use your device\'s sensors for accurate compass navigation when GPS signal is weak in crowded areas.',
      icon: Icons.explore,
      color: Colors.teal,
      permissionType: 'sensors',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final currentStep = _permissionSteps[_currentStep];
    final isLastStep = _currentStep == _permissionSteps.length - 1;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Progress indicator
              if (_currentStep > 0) ...[
                LinearProgressIndicator(
                  value: _currentStep / (_permissionSteps.length - 1),
                  backgroundColor: Colors.grey.shade800,
                  valueColor: AlwaysStoppedAnimation<Color>(currentStep.color),
                ),
                const SizedBox(height: 40),
              ] else ...[
                const SizedBox(height: 80),
              ],

              // Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: currentStep.color.withOpacity(0.2),
                  border: Border.all(color: currentStep.color, width: 2),
                ),
                child: Icon(
                  currentStep.icon,
                  size: 60,
                  color: currentStep.color,
                ),
              ),

              const SizedBox(height: 40),

              // Title
              Text(
                currentStep.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              // Description
              Text(
                currentStep.description,
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(),

              // Permission status indicator
              if (!currentStep.isIntro) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade700),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.security,
                        size: 16,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'This permission is required for optimal app experience',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],

              // Action buttons
              Column(
                children: [
                  if (currentStep.isIntro) ...[
                    // Get Started button for intro
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isRequesting ? null : _nextStep,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: currentStep.color,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Get Started',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    // Grant Permission button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isRequesting ? null : _requestCurrentPermission,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: currentStep.color,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isRequesting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text(
                                'Grant Permission',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Skip button
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: _isRequesting ? null : (isLastStep ? _finishOnboarding : _nextStep),
                        child: Text(
                          isLastStep ? 'Continue to App' : 'Skip for Now',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _nextStep() {
    if (_currentStep < _permissionSteps.length - 1) {
      setState(() {
        _currentStep++;
      });
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _requestCurrentPermission() async {
    final currentStep = _permissionSteps[_currentStep];
    if (currentStep.isIntro) {
      _nextStep();
      return;
    }

    setState(() {
      _isRequesting = true;
    });

    try {
      bool granted = false;
      
      switch (currentStep.permissionType) {
        case 'location':
          granted = await _permissionService.requestLocationPermission();
          break;
        case 'camera':
          granted = await _permissionService.requestCameraPermission();
          break;
        case 'notification':
          granted = await _permissionService.requestNotificationPermission();
          break;
        case 'sensors':
          granted = await _permissionService.requestSensorsPermission();
          break;
      }

      if (granted) {
        if (kDebugMode) {
          print('PermissionOnboarding: ${currentStep.permissionType} permission granted');
        }
        _showSuccessMessage(currentStep.title);
      } else {
        if (kDebugMode) {
          print('PermissionOnboarding: ${currentStep.permissionType} permission denied');
        }
        _showDeniedMessage(currentStep.title);
      }
    } catch (e) {
      if (kDebugMode) {
        print('PermissionOnboarding: Error requesting permission: $e');
      }
      _showErrorMessage();
    } finally {
      setState(() {
        _isRequesting = false;
      });
    }
  }

  void _showSuccessMessage(String permissionName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$permissionName permission granted! 🎉'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
    
    // Automatically move to next step after success
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        _nextStep();
      }
    });
  }

  void _showDeniedMessage(String permissionName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$permissionName permission was denied. Some features may be limited.'),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Settings',
          onPressed: () => _permissionService.openSettings(),
        ),
      ),
    );
  }

  void _showErrorMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('An error occurred while requesting permission.'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _finishOnboarding() {
    widget.onPermissionsGranted();
  }
}

class PermissionStep {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String? permissionType;
  final bool isIntro;

  PermissionStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.permissionType,
    this.isIntro = false,
  });
}
