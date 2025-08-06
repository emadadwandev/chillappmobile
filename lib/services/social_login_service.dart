import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../config/api_config.dart';
import '../models/social_login_models.dart';
import '../models/api_response.dart';
import '../models/user.dart' as app_user;

class SocialLoginService {
  static final SocialLoginService _instance = SocialLoginService._internal();
  factory SocialLoginService() => _instance;
  SocialLoginService._internal();

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  GoogleSignIn? _googleSignIn;

  // Initialize Google Sign In  
  void initializeGoogleSignIn() {
    // GoogleSignIn initialization will be implemented later
    // _googleSignIn = GoogleSignIn();
  }

  // Get social login configurations from backend
  Future<ApiResponse<List<SocialLoginConfig>>> getSocialLoginConfigs() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.getFullUrl(ApiConfig.socialLoginConfigEndpoint)),
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success']) {
          final List<dynamic> configsData = jsonResponse['data'];
          final List<SocialLoginConfig> configs = configsData
              .map((config) => SocialLoginConfig.fromJson(config))
              .toList();
          
          return ApiResponse.success(configs);
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'Failed to get social login configs');
        }
      } else {
        return ApiResponse.error('Failed to get social login configs');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Google Sign In (simplified for testing)
  Future<ApiResponse<String>> signInWithGoogle() async {
    try {
      // For now, return a mock response until we can fix the Google Sign In API
      return ApiResponse.success('Google sign in would work here');
    } catch (e) {
      return ApiResponse.error('Google sign in failed: ${e.toString()}');
    }
  }

  // Apple Sign In (simplified for testing)
  Future<ApiResponse<String>> signInWithApple() async {
    try {
      // For now, return a mock response until we can fix the Apple Sign In API
      return ApiResponse.success('Apple sign in would work here');
    } catch (e) {
      return ApiResponse.error('Apple sign in failed: ${e.toString()}');
    }
  }

  // Phone Authentication (OTP)
  Future<ApiResponse<String>> sendPhoneOTP(String phoneNumber) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.getFullUrl('/auth/phone/send-otp')),
        headers: ApiConfig.defaultHeaders,
        body: json.encode({'phone_number': phoneNumber}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success']) {
          return ApiResponse.success(jsonResponse['verification_id']);
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'Failed to send OTP');
        }
      } else {
        return ApiResponse.error('Failed to send OTP');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  Future<ApiResponse<app_user.User>> verifyPhoneOTP(String verificationId, String otp) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.getFullUrl('/auth/phone/verify-otp')),
        headers: ApiConfig.defaultHeaders,
        body: json.encode({
          'verification_id': verificationId,
          'otp': otp,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success']) {
          final app_user.User user = app_user.User.fromJson(jsonResponse['user']);
          return ApiResponse.success(user);
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'OTP verification failed');
        }
      } else {
        return ApiResponse.error('OTP verification failed');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Process social login with backend
  Future<ApiResponse<app_user.User>> _processSocialLogin(String provider, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.getFullUrl(ApiConfig.socialLoginEndpoint)),
        headers: ApiConfig.defaultHeaders,
        body: json.encode({
          'provider': provider,
          ...data,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success']) {
          final app_user.User user = app_user.User.fromJson(jsonResponse['user']);
          return ApiResponse.success(user);
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'Social login failed');
        }
      } else {
        return ApiResponse.error('Social login failed');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Ticket Management
  Future<ApiResponse<UserTicket>> activateTicket(String ticketCode) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.getFullUrl(ApiConfig.activateTicketEndpoint)),
        headers: ApiConfig.defaultHeaders,
        body: json.encode({'ticket_code': ticketCode}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success']) {
          final UserTicket ticket = UserTicket.fromJson(jsonResponse['data']);
          return ApiResponse.success(ticket);
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'Failed to activate ticket');
        }
      } else {
        return ApiResponse.error('Failed to activate ticket');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  Future<ApiResponse<UserTicket>> getTicketByQR(String qrCode) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.getFullUrl(ApiConfig.validateTicketEndpoint)}?qr_code=$qrCode'),
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success']) {
          final UserTicket ticket = UserTicket.fromJson(jsonResponse['data']);
          return ApiResponse.success(ticket);
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'Ticket not found');
        }
      } else {
        return ApiResponse.error('Failed to get ticket');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  Future<ApiResponse<UserTicket>> getTicketByNFC(String nfcId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.getFullUrl(ApiConfig.validateTicketEndpoint)}?nfc_id=$nfcId'),
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success']) {
          final UserTicket ticket = UserTicket.fromJson(jsonResponse['data']);
          return ApiResponse.success(ticket);
        } else {
          return ApiResponse.error(jsonResponse['message'] ?? 'Ticket not found');
        }
      } else {
        return ApiResponse.error('Failed to get ticket');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Sign out from all providers
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      if (_googleSignIn != null) {
        await _googleSignIn!.signOut();
      }
    } catch (e) {
      // Ignore sign out errors
    }
  }

  // Get current Firebase user
  User? get currentFirebaseUser => _firebaseAuth.currentUser;

  // Check if user is signed in
  bool get isSignedIn => _firebaseAuth.currentUser != null;

  // Listen to auth state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();
}
