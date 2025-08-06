class ApiConfig {
  // Base URLs for different environments
  static const String developmentBaseUrl = 'http://192.168.1.35:8000/api';
  static const String productionBaseUrl = 'https://your-api-domain.com/api';
  
  // Current environment
  static const bool isProduction = false; // Change to true for production
  
  // Base URL based on environment
  static String get baseUrl => isProduction ? productionBaseUrl : developmentBaseUrl;
  
  // Service URLs
  static String get venueBaseUrl => '$baseUrl/venue';
  static String get authBaseUrl => '$baseUrl/auth';
  static String get socialLoginBaseUrl => '$baseUrl/social-login';
  
  // API Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String logoutEndpoint = '/auth/logout';
  static const String refreshTokenEndpoint = '/auth/refresh';
  
  // Social Login Endpoints
  static const String socialLoginEndpoint = '/auth/social';
  static const String socialLoginConfigEndpoint = '/auth/social/config';
  
  // Venue Endpoints
  static const String venueMapEndpoint = '/venues/map';
  static const String venueFacilitiesEndpoint = '/venues/facilities';
  static const String venueFacilitySearchEndpoint = '/venues/facilities/search';
  static const String venueNearbyFacilitiesEndpoint = '/venues/facilities/nearby';
  
  // Ticket Endpoints
  static const String userTicketsEndpoint = '/tickets/user';
  static const String activateTicketEndpoint = '/tickets/activate';
  static const String validateTicketEndpoint = '/tickets/validate';
  
  // User Endpoints
  static const String userProfileEndpoint = '/user/profile';
  static const String userScheduleEndpoint = '/user/schedule';
  
  // Festival Endpoints
  static const String festivalsEndpoint = '/festivals';
  static const String artistsEndpoint = '/artists';
  static const String performancesEndpoint = '/performances';
  static const String stagesEndpoint = '/stages';
  static const String announcementsEndpoint = '/announcements';
  
  // Admin Endpoints
  static const String adminVenueFacilitiesEndpoint = '/admin/venue/facilities';
  static const String adminSocialLoginEndpoint = '/admin/social-login';
  static const String adminUsersEndpoint = '/admin/users';
  static const String adminTicketsEndpoint = '/admin/tickets';
  
  // Google Maps API
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  
  // Social Login Config Keys
  static const String googleClientId = 'YOUR_GOOGLE_CLIENT_ID_HERE';
  static const String facebookAppId = 'YOUR_FACEBOOK_APP_ID_HERE';
  static const String appleClientId = 'YOUR_APPLE_CLIENT_ID_HERE';
  
  // Request Configuration
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  
  // Headers
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  static Map<String, String> getAuthHeaders(String token) => {
    ...defaultHeaders,
    'Authorization': 'Bearer $token',
  };
  
  static Map<String, String> getMultipartHeaders(String token) {
    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      // Don't set Content-Type for multipart, let dio handle it
    };
  }
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Cache Configuration
  static const Duration cacheExpiration = Duration(minutes: 30);
  static const Duration userDataCacheExpiration = Duration(hours: 1);
  
  // Error Messages
  static const String networkErrorMessage = 'Network connection error. Please check your internet connection.';
  static const String serverErrorMessage = 'Server error occurred. Please try again later.';
  static const String authErrorMessage = 'Authentication failed. Please login again.';
  static const String validationErrorMessage = 'Please check your input and try again.';
  
  // Helper methods
  static String getFullUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }
  
  // Validation helpers
  static bool isValidApiResponse(Map<String, dynamic> response) {
    return response.containsKey('success') || response.containsKey('data');
  }
  
  static String getErrorMessage(dynamic error) {
    if (error is Map<String, dynamic>) {
      if (error.containsKey('message')) {
        return error['message'] as String;
      }
      if (error.containsKey('error')) {
        return error['error'] as String;
      }
    }
    return 'An unexpected error occurred';
  }
}
