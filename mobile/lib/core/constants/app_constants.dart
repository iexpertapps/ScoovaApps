/// Application-wide constants
class AppConstants {
  AppConstants._();

  // API Configuration
  // Production backend URL
  static const String baseUrl = 'https://scoovapro-production.up.railway.app/api/v1';
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Rate Limiting
  static const int maxReviewsPerHour = 5;
  static const int maxDeviceRegistrationsPerHour = 10;

  // Cache TTL
  static const Duration schoolProfileCacheTTL = Duration(hours: 1);
  static const Duration nearbySchoolsCacheTTL = Duration(minutes: 5);
  static const Duration reviewHighlightsCacheTTL = Duration(minutes: 30);

  // Review Types
  static const String reviewerTypeAlumni = 'alumni';
  static const String reviewerTypeParent = 'parent';
  static const String reviewerTypeEducator = 'educator';

  // Review Forms
  static const String reviewFormShort = 'short';
  static const String reviewFormLong = 'long';

  // Review Status
  static const String reviewStatusPending = 'pending';
  static const String reviewStatusApproved = 'approved';
  static const String reviewStatusRejected = 'rejected';

  // Subscription Status
  static const String subscriptionStatusActive = 'active';
  static const String subscriptionStatusInactive = 'inactive';
  static const String subscriptionStatusCancelled = 'cancelled';

  // User Roles
  static const String roleAdmin = 'admin';
  static const String roleSchoolAdmin = 'school_admin';
  static const String roleUser = 'user';

  // Deep Link Types
  static const String deepLinkTypeSurvey = 'survey';
  static const String deepLinkTypeReview = 'review';
  static const String deepLinkTypeSchool = 'school';
  static const String deepLinkTypePerson = 'person';
  static const String deepLinkTypeClaim = 'claim';
  static const String deepLinkTypeAuth = 'auth';

  // Platform
  static const String platformIOS = 'ios';
  static const String platformAndroid = 'android';

  // Storage Keys
  static const String storageKeyAccessToken = 'access_token';
  static const String storageKeyRefreshToken = 'refresh_token';
  static const String storageKeyUser = 'user';
  static const String storageKeyDeviceId = 'device_id';
  static const String storageKeyOnboardingCompleted = 'onboarding_completed';
}

