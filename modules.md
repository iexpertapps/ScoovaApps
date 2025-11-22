# Scoova Mobile App - Module Breakdown

**Version:** 1.0  
**Date:** 2025-01-XX  
**Architecture:** Clean Architecture + MVVM  
**Platform:** Flutter (iOS/Android)

---

## Table of Contents

1. [Module Hierarchy](#1-module-hierarchy)
2. [Module Definitions](#2-module-definitions)
3. [Domain Entities](#3-domain-entities)
4. [Data Flow Diagrams](#4-data-flow-diagrams)
5. [Cross-Module Dependencies](#5-cross-module-dependencies)
6. [Automation Notes](#6-automation-notes)

---

## 1. Module Hierarchy

```
scoova_mobile/
├── core/                          # Platform-level modules
│   ├── networking/
│   ├── storage/
│   ├── theme/
│   ├── tokens/
│   ├── error_handling/
│   ├── logging/
│   ├── monitoring/
│   ├── permissions/
│   └── validation/
│
├── shared/                        # Shared domain modules
│   ├── ui/
│   ├── kit/
│   └── utils/
│
├── domain/                        # Domain modules (business logic)
│   ├── auth/
│   ├── profiles/
│   ├── reviews/
│   ├── schools/
│   ├── people/
│   ├── subscriptions/
│   ├── search/
│   ├── notifications/
│   ├── location/
│   ├── deep_linking/
│   ├── analytics/
│   ├── settings/
│   └── surveys/
│
└── features/                      # Feature modules (UI + ViewModel)
    ├── auth/
    ├── profiles/
    ├── reviews/
    ├── schools/
    ├── people/
    ├── subscriptions/
    ├── search/
    ├── notifications/
    ├── location/
    ├── deep_linking/
    ├── analytics/
    ├── settings/
    └── surveys/
```

---

## 2. Module Definitions

### 2.1 Core Modules

#### core/networking

**Purpose:**  
HTTP client abstraction, request/response handling, interceptors, retry logic, connection management.

**Boundaries:**  
- No business logic
- No UI dependencies
- Platform-agnostic HTTP operations
- Token injection via dependency injection

**Public Interfaces:**
```dart
// API Client
abstract class ApiClient {
  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? queryParams});
  Future<Response<T>> post<T>(String path, {dynamic body});
  Future<Response<T>> patch<T>(String path, {dynamic body});
  Future<Response<T>> delete<T>(String path);
}

// Request Interceptor
abstract class RequestInterceptor {
  Future<Request> intercept(Request request);
}

// Response Interceptor
abstract class ResponseInterceptor {
  Future<Response> intercept(Response response);
}
```

**Submodules:**
- `client/` - HTTP client implementation (Dio/HTTP)
- `interceptors/` - Auth, logging, error handling interceptors
- `models/` - Request/Response wrappers
- `exceptions/` - Network exceptions

**API Dependencies:**
- All endpoints via base URL: `https://api.scoovapro.com/api/v1`
- Health check: `GET /health/`

**Navigation Responsibilities:**  
None (platform-level)

**Event/State Flow:**
```
Request → Interceptors → HTTP Client → Response → Interceptors → Caller
```

---

#### core/storage

**Purpose:**  
Local data persistence (secure storage, preferences, cache).

**Boundaries:**  
- No business logic
- No network dependencies
- Platform-specific implementations (iOS Keychain, Android SharedPreferences)

**Public Interfaces:**
```dart
abstract class SecureStorage {
  Future<void> write(String key, String value);
  Future<String?> read(String key);
  Future<void> delete(String key);
  Future<void> clear();
}

abstract class PreferencesStorage {
  Future<void> setString(String key, String value);
  Future<String?> getString(String key);
  Future<void> setBool(String key, bool value);
  Future<bool?> getBool(String key);
}
```

**Submodules:**
- `secure/` - Token storage (JWT, refresh tokens)
- `preferences/` - App preferences, user settings
- `cache/` - Temporary data cache

**API Dependencies:**  
None

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Write → Platform Storage → Read → Caller
```

---

#### core/theme

**Purpose:**  
App-wide theming system (colors, typography, spacing, components).

**Boundaries:**  
- No business logic
- No data dependencies
- Design system implementation

**Public Interfaces:**
```dart
abstract class AppTheme {
  AppColors get colors;
  AppTypography get typography;
  AppSpacing get spacing;
  AppShadows get shadows;
}
```

**Submodules:**
- `colors/` - Color palette, semantic colors
- `typography/` - Font families, text styles
- `spacing/` - Spacing scale
- `shadows/` - Elevation shadows

**API Dependencies:**  
None

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Theme Change → Theme Provider → UI Rebuild
```

---

#### core/tokens

**Purpose:**  
JWT token management, refresh logic, token storage.

**Boundaries:**  
- No UI dependencies
- Depends on `core/storage`
- Token lifecycle management

**Public Interfaces:**
```dart
abstract class TokenManager {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveTokens(String access, String refresh);
  Future<void> clearTokens();
  Future<bool> refreshAccessToken();
  bool isTokenExpired(String token);
}
```

**Submodules:**
- `manager/` - Token manager implementation
- `parser/` - JWT parsing, expiration check
- `refresh/` - Token refresh logic

**API Dependencies:**
- `POST /auth/token/refresh/`

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Token Request → Token Manager → Storage → Token Return
Token Expired → Refresh Logic → API Call → New Token → Storage
```

---

#### core/error_handling

**Purpose:**  
Centralized error handling, error mapping, user-friendly messages.

**Boundaries:**  
- No UI dependencies
- Error classification and transformation

**Public Interfaces:**
```dart
abstract class ErrorHandler {
  AppError handle(dynamic error);
  String getUserMessage(AppError error);
}

enum AppErrorType {
  network,
  authentication,
  authorization,
  validation,
  server,
  unknown
}
```

**Submodules:**
- `handler/` - Error handler implementation
- `models/` - Error models
- `mappers/` - API error to app error mapping

**API Dependencies:**  
None (consumes error responses)

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Error → Error Handler → Error Classification → User Message
```

---

#### core/logging

**Purpose:**  
Structured logging, log levels, crash reporting.

**Boundaries:**  
- No business logic
- Platform-agnostic logging interface

**Public Interfaces:**
```dart
abstract class Logger {
  void debug(String message, {Map<String, dynamic>? data});
  void info(String message, {Map<String, dynamic>? data});
  void warning(String message, {Map<String, dynamic>? data});
  void error(String message, {dynamic error, StackTrace? stackTrace});
}
```

**Submodules:**
- `logger/` - Logger implementation
- `crash_reporting/` - Crash reporting integration

**API Dependencies:**  
None (may send crash reports to backend)

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Log Call → Logger → Platform Logging System
```

---

#### core/monitoring

**Purpose:**  
Analytics tracking, performance monitoring, user behavior tracking.

**Boundaries:**  
- No UI dependencies
- Event tracking abstraction

**Public Interfaces:**
```dart
abstract class Analytics {
  void trackEvent(String eventName, {Map<String, dynamic>? properties});
  void trackScreen(String screenName);
  void setUserProperties(Map<String, dynamic> properties);
}
```

**Submodules:**
- `analytics/` - Analytics implementation
- `performance/` - Performance monitoring

**API Dependencies:**
- `POST /analytics/events/` (optional)

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Event → Analytics → Backend/Third-party Service
```

---

#### core/permissions

**Purpose:**  
Platform permission handling (location, camera, storage).

**Boundaries:**  
- No business logic
- Platform-specific permission APIs

**Public Interfaces:**
```dart
abstract class PermissionHandler {
  Future<PermissionStatus> requestLocation();
  Future<PermissionStatus> requestCamera();
  Future<PermissionStatus> requestStorage();
  Future<bool> isLocationGranted();
}
```

**Submodules:**
- `location/` - Location permissions
- `camera/` - Camera permissions
- `storage/` - Storage permissions

**API Dependencies:**  
None

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Permission Request → Platform API → Permission Status
```

---

#### core/validation

**Purpose:**  
Input validation, form validation, business rule validation.

**Boundaries:**  
- No UI dependencies
- Pure validation logic

**Public Interfaces:**
```dart
abstract class Validator {
  ValidationResult validate(String value, List<ValidationRule> rules);
}

class ValidationRule {
  final String type; // email, required, minLength, etc.
  final dynamic value;
}
```

**Submodules:**
- `validators/` - Validator implementations
- `rules/` - Validation rules
- `models/` - Validation result models

**API Dependencies:**  
None

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Input → Validator → Validation Rules → Result
```

---

### 2.2 Shared Modules

#### shared/ui

**Purpose:**  
Reusable UI components, widgets, layouts.

**Boundaries:**
- No business logic
- Presentation-only components
- Depends on `core/theme`

**Public Interfaces:**
```dart
// Common widgets exported
export 'button.dart';
export 'text_field.dart';
export 'card.dart';
export 'loading_indicator.dart';
export 'error_widget.dart';
```

**Submodules:**
- `components/` - Reusable widgets
- `layouts/` - Layout templates
- `animations/` - Animation utilities

**API Dependencies:**  
None

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Props → Widget → UI Rendering
```

---

#### shared/kit

**Purpose:**  
Design system components, standardized UI kit.

**Boundaries:**
- No business logic
- Design system implementation
- Depends on `core/theme` and `shared/ui`

**Public Interfaces:**
```dart
// Design system components
export 'primary_button.dart';
export 'secondary_button.dart';
export 'text_input.dart';
export 'review_card.dart';
export 'school_card.dart';
```

**Submodules:**
- `buttons/` - Button variants
- `inputs/` - Input field variants
- `cards/` - Card components
- `badges/` - Badge components

**API Dependencies:**  
None

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Props → Design System Component → Themed UI
```

---

#### shared/utils

**Purpose:**  
Utility functions, helpers, extensions.

**Boundaries:**
- No business logic
- Pure utility functions

**Public Interfaces:**
```dart
// Utility exports
export 'date_formatter.dart';
export 'string_extensions.dart';
export 'distance_calculator.dart';
export 'rating_formatter.dart';
```

**Submodules:**
- `formatters/` - Data formatters
- `extensions/` - Dart extensions
- `calculators/` - Calculation utilities

**API Dependencies:**  
None

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Input → Utility Function → Output
```

---

### 2.3 Domain Modules

#### domain/auth

**Purpose:**  
Authentication business logic, user session management, OAuth flows.

**Boundaries:**
- No UI dependencies
- Authentication use cases only
- Depends on `core/networking`, `core/tokens`, `core/storage`

**Public Interfaces:**
```dart
abstract class AuthRepository {
  Future<AuthResult> login(String email, String password, DeviceInfo device);
  Future<AuthResult> register(RegisterRequest request, DeviceInfo device);
  Future<AuthResult> loginWithGoogle(String accessToken, DeviceInfo device);
  Future<AuthResult> loginWithApple(String identityToken, DeviceInfo device);
  Future<void> logout();
  Future<User?> getCurrentUser();
  Future<bool> refreshToken();
}

abstract class AuthUseCase {
  Future<AuthResult> executeLogin(String email, String password);
  Future<AuthResult> executeRegister(RegisterRequest request);
  Future<AuthResult> executeOAuthLogin(OAuthProvider provider, String token);
}
```

**Submodules:**
- `repository/` - Auth repository implementation
- `usecases/` - Login, register, OAuth use cases
- `models/` - Auth models (User, AuthResult, DeviceInfo)
- `datasource/` - Remote auth data source

**API Dependencies:**
- `POST /auth/register/`
- `POST /auth/login/`
- `POST /auth/logout/`
- `POST /auth/token/refresh/`
- `GET /auth/me/`
- `POST /auth/oauth/google/`
- `POST /auth/oauth/apple/`
- `POST /auth/oauth/callback/`
- `GET /auth/oauth/providers/`
- `POST /auth/forgot-password/`
- `POST /auth/reset-password/`
- `POST /auth/change-password/`
- `PUT /auth/update-profile/`

**Navigation Responsibilities:**  
None (domain layer)

**Event/State Flow:**
```
UseCase → Repository → DataSource → API → Response → Domain Model → UseCase Result
```

**Domain Entities:**
- `User` - User entity
- `AuthResult` - Authentication result
- `DeviceInfo` - Device registration info
- `OAuthProvider` - OAuth provider enum

---

#### domain/profiles

**Purpose:**  
User profile management, profile updates, profile data.

**Boundaries:**
- No UI dependencies
- Profile business logic only
- Depends on `core/networking`

**Public Interfaces:**
```dart
abstract class ProfileRepository {
  Future<UserProfile> getProfile(String userId);
  Future<UserProfile> updateProfile(String userId, ProfileUpdateRequest request);
  Future<void> uploadProfileImage(String userId, File image);
}

abstract class ProfileUseCase {
  Future<UserProfile> executeGetProfile(String userId);
  Future<UserProfile> executeUpdateProfile(String userId, ProfileUpdateRequest request);
}
```

**Submodules:**
- `repository/` - Profile repository
- `usecases/` - Profile use cases
- `models/` - Profile models
- `datasource/` - Remote profile data source

**API Dependencies:**
- `GET /users/{id}/`
- `PUT /users/{id}/`
- `PATCH /users/{id}/`
- `POST /files/upload/` (profile image)

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
UseCase → Repository → DataSource → API → Domain Model
```

**Domain Entities:**
- `UserProfile` - User profile entity
- `ProfileUpdateRequest` - Profile update request model

---

#### domain/reviews

**Purpose:**  
Review submission, review retrieval, review moderation, review highlights.

**Boundaries:**
- No UI dependencies
- Review business logic only
- Depends on `core/networking`

**Public Interfaces:**
```dart
abstract class ReviewRepository {
  Future<Review> submitAnonymousReview(AnonymousReviewRequest request);
  Future<List<Review>> getReviews(String entityId, ReviewEntityType type);
  Future<Review> getReview(String reviewId);
  Future<List<ReviewHighlight>> getReviewHighlights(String entityId, ReviewEntityType type);
  Future<Review> unlockReview(String reviewId);
}

abstract class ReviewUseCase {
  Future<Review> executeSubmitReview(AnonymousReviewRequest request);
  Future<List<Review>> executeGetReviews(String entityId, ReviewEntityType type);
  Future<List<ReviewHighlight>> executeGetHighlights(String entityId, ReviewEntityType type);
}
```

**Submodules:**
- `repository/` - Review repository
- `usecases/` - Review use cases (submit, get, unlock)
- `models/` - Review models (Review, ReviewHighlight, AnonymousReviewRequest)
- `datasource/` - Remote review data source

**API Dependencies:**
- `POST /reviews/anonymous/`
- `GET /reviews/`
- `GET /reviews/{id}/`
- `GET /reviews/highlights/`
- `POST /reviews/unlock/`
- `GET /schools/{id}/reviews/`
- `GET /people/{id}/reviews/`

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
UseCase → Repository → DataSource → API → Domain Model → UseCase Result
```

**Domain Entities:**
- `Review` - Review entity
- `ReviewHighlight` - Review highlight (for non-subscribers)
- `AnonymousReviewRequest` - Anonymous review submission request
- `ReviewEntityType` - Enum (school, person)
- `ReviewerType` - Enum (alumni, educator, parent)
- `ReviewFormType` - Enum (short, long)
- `ReviewStatus` - Enum (pending, approved, rejected)

---

#### domain/schools

**Purpose:**  
School profile management, school search, school following, school claims.

**Boundaries:**
- No UI dependencies
- School business logic only
- Depends on `core/networking`, `domain/location`

**Public Interfaces:**
```dart
abstract class SchoolRepository {
  Future<School> getSchool(String schoolId);
  Future<List<School>> searchSchools(SearchFilters filters);
  Future<List<School>> getNearbySchools(double latitude, double longitude, {int radiusKm});
  Future<School> createSchool(CreateSchoolRequest request);
  Future<School> updateSchool(String schoolId, UpdateSchoolRequest request);
  Future<void> followSchool(String schoolId);
  Future<void> unfollowSchool(String schoolId);
  Future<bool> isFollowingSchool(String schoolId);
  Future<ClaimResult> claimSchool(String schoolId, ClaimRequest request);
}

abstract class SchoolUseCase {
  Future<School> executeGetSchool(String schoolId);
  Future<List<School>> executeSearchSchools(SearchFilters filters);
  Future<List<School>> executeGetNearbySchools(double lat, double lon);
  Future<School> executeUpdateSchool(String schoolId, UpdateSchoolRequest request);
}
```

**Submodules:**
- `repository/` - School repository
- `usecases/` - School use cases
- `models/` - School models
- `datasource/` - Remote school data source

**API Dependencies:**
- `GET /schools/`
- `GET /schools/{id}/`
- `GET /schools/nearby/`
- `POST /schools/`
- `PUT /schools/{id}/`
- `PATCH /schools/{id}/`
- `POST /schools/{id}/follows/`
- `DELETE /schools/{id}/follows/{follow_id}/`
- `GET /schools/{id}/follows/`
- `POST /schools/{id}/claim/`
- `GET /schools/{id}/analytics/`

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
UseCase → Repository → DataSource → API → Domain Model
```

**Domain Entities:**
- `School` - School entity
- `SearchFilters` - Search filter model
- `ClaimRequest` - School claim request
- `ClaimResult` - Claim result

---

#### domain/people

**Purpose:**  
People profile management, people search, people following.

**Boundaries:**
- No UI dependencies
- People business logic only
- Depends on `core/networking`, `domain/location`

**Public Interfaces:**
```dart
abstract class PeopleRepository {
  Future<Person> getPerson(String personId);
  Future<List<Person>> searchPeople(SearchFilters filters);
  Future<List<Person>> getNearbyPeople(double latitude, double longitude, {int radiusKm});
  Future<void> followPerson(String personId);
  Future<void> unfollowPerson(String personId);
  Future<bool> isFollowingPerson(String personId);
}

abstract class PeopleUseCase {
  Future<Person> executeGetPerson(String personId);
  Future<List<Person>> executeSearchPeople(SearchFilters filters);
  Future<List<Person>> executeGetNearbyPeople(double lat, double lon);
}
```

**Submodules:**
- `repository/` - People repository
- `usecases/` - People use cases
- `models/` - People models
- `datasource/` - Remote people data source

**API Dependencies:**
- `GET /people/`
- `GET /people/{id}/`
- `GET /people/nearby/`
- `POST /people/{id}/follows/`
- `DELETE /people/{id}/follows/{follow_id}/`
- `GET /people/{id}/follows/`
- `GET /people/{id}/reviews/`

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
UseCase → Repository → DataSource → API → Domain Model
```

**Domain Entities:**
- `Person` - Person entity
- `SearchFilters` - Search filter model (shared with schools)

---

#### domain/subscriptions

**Purpose:**  
Subscription management, payment processing, subscription status.

**Boundaries:**
- No UI dependencies
- Subscription business logic only
- Depends on `core/networking`, Stripe SDK

**Public Interfaces:**
```dart
abstract class SubscriptionRepository {
  Future<List<SubscriptionPlan>> getPlans();
  Future<Subscription> getCurrentSubscription();
  Future<PaymentResult> purchaseSubscription(String planId, PaymentMethod paymentMethod);
  Future<void> cancelSubscription();
  Future<SubscriptionStatus> getSubscriptionStatus();
}

abstract class SubscriptionUseCase {
  Future<List<SubscriptionPlan>> executeGetPlans();
  Future<PaymentResult> executePurchaseSubscription(String planId, PaymentMethod paymentMethod);
  Future<SubscriptionStatus> executeGetStatus();
}
```

**Submodules:**
- `repository/` - Subscription repository
- `usecases/` - Subscription use cases
- `models/` - Subscription models
- `datasource/` - Remote subscription data source
- `payment/` - Stripe payment integration

**API Dependencies:**
- `GET /subscriptions/plans/`
- `GET /subscriptions/current/`
- `POST /subscriptions/purchase/`
- `POST /subscriptions/cancel/`
- `GET /subscriptions/status/`
- `POST /subscriptions/webhook/` (handled by backend)

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
UseCase → Repository → Payment SDK → Stripe API → Backend API → Domain Model
```

**Domain Entities:**
- `SubscriptionPlan` - Subscription plan entity
- `Subscription` - User subscription entity
- `PaymentMethod` - Payment method (card, Google Pay, Apple Pay)
- `PaymentResult` - Payment result
- `SubscriptionStatus` - Subscription status enum

---

#### domain/search

**Purpose:**  
Unified search functionality for schools and people.

**Boundaries:**
- No UI dependencies
- Search business logic only
- Depends on `domain/schools`, `domain/people`, `domain/location`

**Public Interfaces:**
```dart
abstract class SearchRepository {
  Future<SearchResults> search(SearchQuery query);
  Future<List<School>> searchSchools(SearchQuery query);
  Future<List<Person>> searchPeople(SearchQuery query);
}

abstract class SearchUseCase {
  Future<SearchResults> executeSearch(SearchQuery query);
}
```

**Submodules:**
- `repository/` - Search repository
- `usecases/` - Search use cases
- `models/` - Search models

**API Dependencies:**
- Uses `domain/schools` and `domain/people` APIs

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
UseCase → Repository → Schools/People Repositories → Results Aggregation
```

**Domain Entities:**
- `SearchQuery` - Search query model
- `SearchResults` - Combined search results
- `SearchFilters` - Search filters

---

#### domain/notifications

**Purpose:**  
Push notification management, notification preferences, device registration.

**Boundaries:**
- No UI dependencies
- Notification business logic only
- Depends on `core/networking`, FCM/APNS

**Public Interfaces:**
```dart
abstract class NotificationRepository {
  Future<void> registerDevice(DeviceRegistrationRequest request);
  Future<void> updateDevice(String deviceId, DeviceUpdateRequest request);
  Future<void> unregisterDevice(String deviceId);
  Future<List<Device>> getDevices();
  Future<List<Notification>> getNotifications();
  Future<void> markAsRead(String notificationId);
  Future<NotificationPreferences> getPreferences();
  Future<void> updatePreferences(NotificationPreferences preferences);
}

abstract class NotificationUseCase {
  Future<void> executeRegisterDevice(DeviceRegistrationRequest request);
  Future<List<Notification>> executeGetNotifications();
  Future<void> executeUpdatePreferences(NotificationPreferences preferences);
}
```

**Submodules:**
- `repository/` - Notification repository
- `usecases/` - Notification use cases
- `models/` - Notification models
- `datasource/` - Remote notification data source
- `push/` - Push notification service (FCM/APNS)

**API Dependencies:**
- `POST /notifications/devices/register/`
- `GET /notifications/devices/`
- `PATCH /notifications/devices/{device_id}/`
- `DELETE /notifications/devices/{device_id}/unregister/`
- `GET /notifications/`
- `PATCH /notifications/{id}/read/`
- `GET /notifications/preferences/`
- `PUT /notifications/preferences/`

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Push Notification → Push Service → Notification Repository → Domain Model → UseCase
Device Registration → UseCase → Repository → API → Device Model
```

**Domain Entities:**
- `Notification` - Notification entity
- `Device` - Device registration entity
- `DeviceRegistrationRequest` - Device registration request
- `NotificationPreferences` - Notification preferences

---

#### domain/location

**Purpose:**  
Location services, geolocation, distance calculations.

**Boundaries:**
- No UI dependencies
- Location business logic only
- Depends on `core/permissions`, platform location services

**Public Interfaces:**
```dart
abstract class LocationRepository {
  Future<Location> getCurrentLocation();
  Future<Location?> getLastKnownLocation();
  Future<double> calculateDistance(Location from, Location to);
  Stream<Location> watchLocation();
}

abstract class LocationUseCase {
  Future<Location> executeGetCurrentLocation();
  Future<double> executeCalculateDistance(Location from, Location to);
}
```

**Submodules:**
- `repository/` - Location repository
- `usecases/` - Location use cases
- `models/` - Location models
- `datasource/` - Platform location service

**API Dependencies:**  
None (uses platform location services)

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
UseCase → Repository → Platform Location Service → Location Model
```

**Domain Entities:**
- `Location` - Location entity (latitude, longitude)
- `Distance` - Distance calculation result

---

#### domain/deep_linking

**Purpose:**  
Deep link validation, processing, routing.

**Boundaries:**
- No UI dependencies
- Deep link business logic only
- Depends on `core/networking`

**Public Interfaces:**
```dart
abstract class DeepLinkRepository {
  Future<DeepLinkValidation> validateDeepLink(String link);
  Future<DeepLinkResult> processDeepLink(String link);
}

abstract class DeepLinkUseCase {
  Future<DeepLinkResult> executeProcessDeepLink(String link);
}
```

**Submodules:**
- `repository/` - Deep link repository
- `usecases/` - Deep link use cases
- `models/` - Deep link models
- `datasource/` - Remote deep link data source

**API Dependencies:**
- `GET /app/deep-link/validate/`
- `POST /app/deep-link/process/`

**Navigation Responsibilities:**  
None (returns navigation target)

**Event/State Flow:**
```
Deep Link → UseCase → Repository → API → Validation → Navigation Target
```

**Domain Entities:**
- `DeepLink` - Deep link entity
- `DeepLinkValidation` - Deep link validation result
- `DeepLinkResult` - Deep link processing result
- `DeepLinkType` - Enum (survey, review, school, person, claim, auth)

---

#### domain/analytics

**Purpose:**  
Analytics event tracking, user behavior tracking.

**Boundaries:**
- No UI dependencies
- Analytics business logic only
- Depends on `core/monitoring`, `core/networking`

**Public Interfaces:**
```dart
abstract class AnalyticsRepository {
  Future<void> trackEvent(String eventName, Map<String, dynamic> properties);
  Future<void> trackScreen(String screenName);
  Future<void> setUserProperties(Map<String, dynamic> properties);
}

abstract class AnalyticsUseCase {
  Future<void> executeTrackEvent(String eventName, Map<String, dynamic> properties);
}
```

**Submodules:**
- `repository/` - Analytics repository
- `usecases/` - Analytics use cases
- `models/` - Analytics models

**API Dependencies:**
- `POST /analytics/events/` (optional)

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
Event → UseCase → Repository → Monitoring Service / Backend API
```

**Domain Entities:**
- `AnalyticsEvent` - Analytics event entity
- `AnalyticsProperties` - Event properties

---

#### domain/settings

**Purpose:**  
App settings management, user preferences.

**Boundaries:**
- No UI dependencies
- Settings business logic only
- Depends on `core/storage`

**Public Interfaces:**
```dart
abstract class SettingsRepository {
  Future<AppSettings> getSettings();
  Future<void> updateSettings(AppSettings settings);
  Future<void> clearCache();
  Future<void> clearData();
}

abstract class SettingsUseCase {
  Future<AppSettings> executeGetSettings();
  Future<void> executeUpdateSettings(AppSettings settings);
}
```

**Submodules:**
- `repository/` - Settings repository
- `usecases/` - Settings use cases
- `models/` - Settings models
- `datasource/` - Local storage data source

**API Dependencies:**  
None (local storage only)

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
UseCase → Repository → Storage → Settings Model
```

**Domain Entities:**
- `AppSettings` - App settings entity

---

#### domain/surveys

**Purpose:**  
Survey completion, survey management (for school admins).

**Boundaries:**
- No UI dependencies
- Survey business logic only
- Depends on `core/networking`

**Public Interfaces:**
```dart
abstract class SurveyRepository {
  Future<Survey> getSurvey(String surveyId);
  Future<Survey> getSurveyByToken(String token);
  Future<SurveyResponse> submitSurvey(String surveyId, SurveySubmission submission);
  Future<List<Survey>> getSchoolSurveys(String schoolId);
  Future<Survey> createSurvey(CreateSurveyRequest request);
  Future<void> uploadSurveyEmails(String surveyId, File csvFile);
}

abstract class SurveyUseCase {
  Future<Survey> executeGetSurvey(String surveyId);
  Future<SurveyResponse> executeSubmitSurvey(String surveyId, SurveySubmission submission);
}
```

**Submodules:**
- `repository/` - Survey repository
- `usecases/` - Survey use cases
- `models/` - Survey models
- `datasource/` - Remote survey data source

**API Dependencies:**
- `GET /surveys/{id}/`
- `GET /surveys/token/{token}/`
- `POST /surveys/{id}/submit/`
- `GET /schools/{id}/surveys/`
- `POST /surveys/`
- `POST /surveys/{id}/upload-emails/`

**Navigation Responsibilities:**  
None

**Event/State Flow:**
```
UseCase → Repository → DataSource → API → Domain Model
```

**Domain Entities:**
- `Survey` - Survey entity
- `SurveyResponse` - Survey submission response
- `SurveySubmission` - Survey submission data
- `CreateSurveyRequest` - Survey creation request

---

### 2.4 Feature Modules

Each feature module follows MVVM pattern and contains:

#### features/auth

**Purpose:**  
Authentication UI, login/register screens, OAuth flows.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/auth`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
// Screens exported for navigation
export 'login_screen.dart';
export 'register_screen.dart';
export 'forgot_password_screen.dart';
export 'reset_password_screen.dart';
```

**Submodules:**
- `ui/` - Login, register, OAuth screens
- `viewmodel/` - Auth ViewModels (LoginViewModel, RegisterViewModel)
- `widgets/` - Auth-specific widgets

**API Dependencies:**  
Uses `domain/auth` module

**Navigation Responsibilities:**
- Navigate to home after successful login
- Navigate to register screen
- Navigate to forgot password screen
- Handle OAuth redirects

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Repository → API → State Update → UI Rebuild
```

---

#### features/profiles

**Purpose:**  
User profile UI, profile editing screens.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/profiles`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'profile_screen.dart';
export 'edit_profile_screen.dart';
```

**Submodules:**
- `ui/` - Profile screens
- `viewmodel/` - Profile ViewModels
- `widgets/` - Profile-specific widgets

**API Dependencies:**  
Uses `domain/profiles` module

**Navigation Responsibilities:**
- Navigate to edit profile screen
- Navigate back after save

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Repository → State Update → UI
```

---

#### features/reviews

**Purpose:**  
Review submission UI, review list screens, review detail screens.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/reviews`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'submit_review_screen.dart';
export 'review_list_screen.dart';
export 'review_detail_screen.dart';
export 'review_highlights_screen.dart';
```

**Submodules:**
- `ui/` - Review screens
- `viewmodel/` - Review ViewModels (SubmitReviewViewModel, ReviewListViewModel)
- `widgets/` - Review-specific widgets (ReviewCard, RatingWidget)

**API Dependencies:**  
Uses `domain/reviews` module

**Navigation Responsibilities:**
- Navigate to review submission
- Navigate to review detail
- Navigate to subscription screen if non-subscriber tries to view full review

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Repository → State Update → UI
```

---

#### features/schools

**Purpose:**  
School profile UI, school list screens, school search screens.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/schools`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'school_list_screen.dart';
export 'school_detail_screen.dart';
export 'school_search_screen.dart';
export 'claim_school_screen.dart';
```

**Submodules:**
- `ui/` - School screens
- `viewmodel/` - School ViewModels (SchoolListViewModel, SchoolDetailViewModel)
- `widgets/` - School-specific widgets (SchoolCard, SchoolProfileHeader)

**API Dependencies:**  
Uses `domain/schools` module

**Navigation Responsibilities:**
- Navigate to school detail
- Navigate to claim school screen
- Navigate to reviews from school profile

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Repository → State Update → UI
```

---

#### features/people

**Purpose:**  
People profile UI, people list screens, people search screens.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/people`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'people_list_screen.dart';
export 'person_detail_screen.dart';
export 'people_search_screen.dart';
```

**Submodules:**
- `ui/` - People screens
- `viewmodel/` - People ViewModels (PeopleListViewModel, PersonDetailViewModel)
- `widgets/` - People-specific widgets (PersonCard)

**API Dependencies:**  
Uses `domain/people` module

**Navigation Responsibilities:**
- Navigate to person detail
- Navigate to reviews from person profile

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Repository → State Update → UI
```

---

#### features/subscriptions

**Purpose:**  
Subscription plans UI, payment screens, subscription management.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/subscriptions`, `shared/ui`, `shared/kit`, Stripe SDK

**Public Interfaces:**
```dart
export 'subscription_plans_screen.dart';
export 'payment_screen.dart';
export 'subscription_status_screen.dart';
```

**Submodules:**
- `ui/` - Subscription screens
- `viewmodel/` - Subscription ViewModels (SubscriptionPlansViewModel, PaymentViewModel)
- `widgets/` - Subscription-specific widgets

**API Dependencies:**  
Uses `domain/subscriptions` module

**Navigation Responsibilities:**
- Navigate to payment screen
- Navigate back to previous screen after successful payment
- Navigate to subscription status screen

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Payment SDK → Repository → State Update → UI
```

---

#### features/search

**Purpose:**  
Unified search UI, search results screens.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/search`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'search_screen.dart';
export 'search_results_screen.dart';
```

**Submodules:**
- `ui/` - Search screens
- `viewmodel/` - Search ViewModels (SearchViewModel)
- `widgets/` - Search-specific widgets (SearchBar, FilterChip)

**API Dependencies:**  
Uses `domain/search` module

**Navigation Responsibilities:**
- Navigate to school/person detail from results
- Navigate to filter screen

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Repository → State Update → UI
```

---

#### features/notifications

**Purpose:**  
Notification list UI, notification preferences screen.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/notifications`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'notifications_screen.dart';
export 'notification_preferences_screen.dart';
```

**Submodules:**
- `ui/` - Notification screens
- `viewmodel/` - Notification ViewModels (NotificationsViewModel)
- `widgets/` - Notification-specific widgets (NotificationCard)

**API Dependencies:**  
Uses `domain/notifications` module

**Navigation Responsibilities:**
- Navigate to notification target (school, review, etc.)
- Navigate to preferences screen

**Event/State Flow:**
```
Push Notification → Notification Handler → ViewModel → State Update → UI
UI Event → ViewModel → UseCase → Repository → State Update → UI
```

---

#### features/location

**Purpose:**  
Location permission UI, location-based search UI.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/location`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'location_permission_screen.dart';
```

**Submodules:**
- `ui/` - Location screens
- `viewmodel/` - Location ViewModels (LocationViewModel)
- `widgets/` - Location-specific widgets

**API Dependencies:**  
Uses `domain/location` module

**Navigation Responsibilities:**
- Request location permission
- Navigate back after permission granted

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Permission Handler → Location Service → State Update → UI
```

---

#### features/deep_linking

**Purpose:**  
Deep link handling UI, deep link processing screens.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/deep_linking`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'deep_link_handler.dart';
```

**Submodules:**
- `ui/` - Deep link screens (if needed)
- `viewmodel/` - Deep link ViewModels
- `handler/` - Deep link routing handler

**API Dependencies:**  
Uses `domain/deep_linking` module

**Navigation Responsibilities:**
- Route to appropriate screen based on deep link type
- Handle deep link validation errors

**Event/State Flow:**
```
Deep Link → Handler → ViewModel → UseCase → Repository → Navigation Target → Route
```

---

#### features/analytics

**Purpose:**  
Analytics dashboard UI (for admins), analytics event tracking integration.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/analytics`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'analytics_dashboard_screen.dart';
```

**Submodules:**
- `ui/` - Analytics screens
- `viewmodel/` - Analytics ViewModels
- `widgets/` - Analytics-specific widgets

**API Dependencies:**  
Uses `domain/analytics` module

**Navigation Responsibilities:**
- Navigate to analytics dashboard (admin only)

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Repository → Monitoring Service
```

---

#### features/settings

**Purpose:**  
Settings UI, preferences screens.

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/settings`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'settings_screen.dart';
```

**Submodules:**
- `ui/` - Settings screens
- `viewmodel/` - Settings ViewModels (SettingsViewModel)
- `widgets/` - Settings-specific widgets

**API Dependencies:**  
Uses `domain/settings` module

**Navigation Responsibilities:**
- Navigate to various settings sections

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Repository → Storage → State Update → UI
```

---

#### features/surveys

**Purpose:**  
Survey completion UI, survey management UI (for school admins).

**Boundaries:**
- UI and ViewModel only
- Depends on `domain/surveys`, `shared/ui`, `shared/kit`

**Public Interfaces:**
```dart
export 'survey_screen.dart';
export 'survey_list_screen.dart';
export 'create_survey_screen.dart';
```

**Submodules:**
- `ui/` - Survey screens
- `viewmodel/` - Survey ViewModels (SurveyViewModel, CreateSurveyViewModel)
- `widgets/` - Survey-specific widgets (SurveyForm, SurveyField)

**API Dependencies:**  
Uses `domain/surveys` module

**Navigation Responsibilities:**
- Navigate to survey completion screen
- Navigate to survey list (admin)
- Navigate to create survey screen (admin)

**Event/State Flow:**
```
UI Event → ViewModel → UseCase → Repository → State Update → UI
```

---

## 3. Domain Entities

### 3.1 Auth Domain Entities

```dart
class User {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? fullName;
  final UserRole role;
  final bool isActive;
  final Subscription? subscription;
  final UserProfile? profile;
}

enum UserRole {
  reviewer,
  subscriber,
  schoolAdmin,
  platformAdmin
}

class AuthResult {
  final User user;
  final String accessToken;
  final String refreshToken;
  final Device? device;
  final bool isNewUser;
}

class DeviceInfo {
  final String deviceToken;
  final String platform; // "ios" | "android"
  final String deviceId;
  final String appVersion;
  final String osVersion;
  final String deviceModel;
  final bool pushEnabled;
}
```

### 3.2 Review Domain Entities

```dart
class Review {
  final String id;
  final String entityId;
  final ReviewEntityType entityType;
  final String? title;
  final String content;
  final int overallRating;
  final ReviewerType reviewerType;
  final ReviewFormType formType;
  final ReviewStatus status;
  final Map<String, int> categoryRatings;
  final String? pros;
  final String? cons;
  final bool? wouldRecommend;
  final String? attendanceYears;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final ReviewReply? reply;
}

class ReviewHighlight {
  final String reviewId;
  final String preview;
  final bool isBlurred;
  final String subscriptionCta;
  final int overallRating;
  final ReviewerType reviewerType;
}

enum ReviewEntityType {
  school,
  person
}

enum ReviewerType {
  alumni,
  educator,
  parent
}

enum ReviewFormType {
  short,
  long
}

enum ReviewStatus {
  pending,
  approved,
  rejected
}
```

### 3.3 School Domain Entities

```dart
class School {
  final String id;
  final String name;
  final String? description;
  final Location? location;
  final String? country;
  final String? city;
  final String? address;
  final String? website;
  final String? email;
  final String? phone;
  final List<String> programs;
  final List<String> facilities;
  final List<Person>? managementStaff;
  final List<String>? imageUrls;
  final int followerCount;
  final int reviewCount;
  final double? averageRating;
  final bool isFollowing;
  final bool isClaimed;
  final DateTime createdAt;
  final DateTime? updatedAt;
}

class SearchFilters {
  final String? query;
  final String? country;
  final String? city;
  final Location? userLocation;
  final bool closestToMe;
  final int? limit;
  final int? offset;
}
```

### 3.4 People Domain Entities

```dart
class Person {
  final String id;
  final String firstName;
  final String lastName;
  final String? fullName;
  final String? title;
  final String? bio;
  final String? schoolId;
  final School? school;
  final String? imageUrl;
  final int followerCount;
  final int reviewCount;
  final double? averageRating;
  final bool isFollowing;
  final DateTime createdAt;
  final DateTime? updatedAt;
}
```

### 3.5 Subscription Domain Entities

```dart
class SubscriptionPlan {
  final String id;
  final String name;
  final String displayName;
  final double price;
  final SubscriptionBillingCycle billingCycle;
  final List<String> features;
}

enum SubscriptionBillingCycle {
  monthly,
  yearly
}

class Subscription {
  final String id;
  final SubscriptionPlan plan;
  final SubscriptionStatus status;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? renewalDate;
}

enum SubscriptionStatus {
  active,
  cancelled,
  expired,
  pending
}

class PaymentResult {
  final bool success;
  final String? transactionId;
  final String? errorMessage;
}
```

### 3.6 Notification Domain Entities

```dart
class Notification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;
  final String? targetId;
  final NotificationTargetType? targetType;
}

enum NotificationType {
  newReview,
  reviewApproved,
  reviewRejected,
  newFollower,
  profileUpdate,
  surveyInvitation,
  subscriptionExpiring
}

enum NotificationTargetType {
  school,
  person,
  review,
  survey
}

class Device {
  final String id;
  final String deviceToken;
  final String platform;
  final String deviceId;
  final DateTime registeredAt;
  final DateTime? lastActive;
  final bool pushEnabled;
}
```

### 3.7 Location Domain Entities

```dart
class Location {
  final double latitude;
  final double longitude;
  final double? accuracy;
  final DateTime? timestamp;
}

class Distance {
  final double kilometers;
  final String formatted; // "5.2 km"
}
```

### 3.8 Deep Link Domain Entities

```dart
class DeepLink {
  final String url;
  final DeepLinkType type;
  final Map<String, dynamic>? parameters;
}

enum DeepLinkType {
  survey,
  review,
  school,
  person,
  claim,
  auth
}

class DeepLinkResult {
  final DeepLinkType type;
  final String? targetId;
  final Map<String, dynamic>? parameters;
  final bool isValid;
  final String? errorMessage;
}
```

### 3.9 Survey Domain Entities

```dart
class Survey {
  final String id;
  final String title;
  final String? description;
  final String schoolId;
  final List<SurveyField> fields;
  final SurveyStatus status;
  final DateTime createdAt;
  final DateTime? expiresAt;
}

class SurveyField {
  final String id;
  final String label;
  final SurveyFieldType type;
  final bool required;
  final List<String>? options; // For select/radio fields
  final Map<String, dynamic>? validation;
}

enum SurveyFieldType {
  text,
  textarea,
  number,
  email,
  select,
  radio,
  checkbox,
  rating
}

enum SurveyStatus {
  draft,
  active,
  completed,
  expired
}

class SurveySubmission {
  final Map<String, dynamic> responses; // fieldId -> value
}
```

---

## 4. Data Flow Diagrams

### 4.1 Authentication Flow

```
[Login Screen]
    ↓
[LoginViewModel]
    ↓
[LoginUseCase]
    ↓
[AuthRepository]
    ↓
[AuthDataSource] → [API: POST /auth/login/]
    ↓
[AuthResult] → [TokenManager] → [SecureStorage]
    ↓
[User Model] → [ViewModel State] → [UI Update]
    ↓
[Navigation: Home Screen]
```

### 4.2 Anonymous Review Submission Flow

```
[Submit Review Screen]
    ↓
[SubmitReviewViewModel]
    ↓
[SubmitReviewUseCase]
    ↓
[ReviewRepository]
    ↓
[ReviewDataSource] → [API: POST /reviews/anonymous/]
    ↓
[Rate Limiting Check] (5 reviews/hour)
    ↓
[Review Model] → [ViewModel State] → [UI: Success/Error]
    ↓
[If unlock_eligible: Show Unlock Option]
```

### 4.3 School Search with Location Flow

```
[Search Screen]
    ↓
[SearchViewModel] → [Request Location Permission]
    ↓
[LocationUseCase] → [LocationRepository] → [Platform Location Service]
    ↓
[Location Model] → [SearchViewModel]
    ↓
[SchoolSearchUseCase] → [SchoolRepository]
    ↓
[SchoolDataSource] → [API: GET /schools/nearby/?lat=X&lon=Y]
    ↓
[School List] → [ViewModel State] → [UI: Display Results with Distance]
```

### 4.4 Push Notification Flow

```
[Push Notification Received]
    ↓
[Push Service (FCM/APNS)] → [NotificationHandler]
    ↓
[NotificationRepository] → [API: GET /notifications/{id}/]
    ↓
[Notification Model] → [NotificationViewModel]
    ↓
[UI: Show Notification] → [User Taps]
    ↓
[Deep Link Handler] → [Navigate to Target Screen]
```

### 4.5 Subscription Purchase Flow

```
[Subscription Plans Screen]
    ↓
[SubscriptionPlansViewModel] → [GetPlansUseCase] → [API: GET /subscriptions/plans/]
    ↓
[User Selects Plan] → [PaymentViewModel]
    ↓
[PurchaseSubscriptionUseCase] → [Stripe SDK]
    ↓
[Payment Processing] → [API: POST /subscriptions/purchase/]
    ↓
[PaymentResult] → [ViewModel State] → [UI: Success/Error]
    ↓
[If Success: Navigate to Home with Full Access]
```

### 4.6 Deep Link Processing Flow

```
[Deep Link Received]
    ↓
[DeepLinkHandler] → [DeepLinkViewModel]
    ↓
[ProcessDeepLinkUseCase] → [DeepLinkRepository]
    ↓
[API: GET /app/deep-link/validate/] → [API: POST /app/deep-link/process/]
    ↓
[DeepLinkResult] → [Navigation Router]
    ↓
[Route to Target Screen] (survey, school, person, etc.)
```

---

## 5. Cross-Module Dependencies

### 5.1 Dependency Graph

```
features/* → domain/* → core/*
features/* → shared/*
domain/auth → core/networking, core/tokens, core/storage
domain/reviews → core/networking
domain/schools → domain/location, core/networking
domain/people → domain/location, core/networking
domain/search → domain/schools, domain/people, domain/location
domain/subscriptions → core/networking, Stripe SDK
domain/notifications → core/networking, FCM/APNS
domain/location → core/permissions
domain/deep_linking → core/networking
domain/analytics → core/monitoring, core/networking
domain/settings → core/storage
```

### 5.2 Module Communication Rules

1. **Features → Domain**: Features can only call domain use cases, never repositories directly
2. **Domain → Core**: Domain can use core modules for infrastructure concerns
3. **No Feature → Feature**: Features cannot directly depend on other features
4. **Shared Modules**: Can be used by any feature, but contain no business logic
5. **Domain → Domain**: Domain modules can depend on other domain modules (e.g., search depends on schools/people)

### 5.3 Dependency Injection

All dependencies should be injected via:
- Constructor injection
- Dependency injection container (GetIt, Provider, etc.)
- No global singletons (except infrastructure like logging)

---

## 6. Automation Notes

### 6.1 Module Generation

**For Cursor AI Automation:**

1. **Generate Module Structure:**
   - Create folder structure for each module
   - Generate `pubspec.yaml` dependencies
   - Create module `export` files

2. **Generate Domain Layer:**
   - Create repository interfaces
   - Create use case classes
   - Create domain models
   - Create data source interfaces

3. **Generate Feature Layer:**
   - Create ViewModel classes
   - Create UI screens
   - Create feature-specific widgets
   - Wire up navigation

4. **Generate API Integration:**
   - Create data source implementations
   - Map API responses to domain models
   - Implement error handling
   - Add retry logic

### 6.2 Code Generation Templates

**Repository Template:**
```dart
// domain/{module}/repository/{module}_repository.dart
abstract class {Module}Repository {
  // Define methods based on API endpoints
}
```

**UseCase Template:**
```dart
// domain/{module}/usecases/{action}_{module}_usecase.dart
class {Action}{Module}UseCase {
  final {Module}Repository repository;
  
  Future<{Result}> execute({Params} params) async {
    // Implementation
  }
}
```

**ViewModel Template:**
```dart
// features/{module}/viewmodel/{module}_viewmodel.dart
class {Module}ViewModel extends ChangeNotifier {
  final {Action}{Module}UseCase useCase;
  
  // State management
  // Event handlers
}
```

### 6.3 API Endpoint Mapping

**Automation Rule:**
- Each API endpoint in `API_COLLECTION.md` maps to:
  1. Domain repository method
  2. Domain use case (if needed)
  3. Data source method
  4. Feature ViewModel method (if user-facing)

**Example Mapping:**
```
POST /reviews/anonymous/
  → ReviewRepository.submitAnonymousReview()
  → SubmitReviewUseCase.execute()
  → ReviewDataSource.submitAnonymousReview()
  → SubmitReviewViewModel.submitReview()
```

### 6.4 Navigation Generation

**Automation Rule:**
- Each feature module should export its screens
- Navigation routes should be defined in a central router
- Deep links should map to navigation routes

**Route Naming Convention:**
```
/{feature}/{action}
  /auth/login
  /auth/register
  /reviews/submit
  /schools/{id}
  /people/{id}
```

### 6.5 State Management

**Recommended Approach:**
- Use `ChangeNotifier` or `Riverpod` for state management
- Each ViewModel manages its own state
- Use sealed classes or enums for state types

**State Pattern:**
```dart
sealed class {Module}State {}
class {Module}Loading extends {Module}State {}
class {Module}Loaded extends {Module}State { final Data data; }
class {Module}Error extends {Module}State { final String message; }
```

### 6.6 Testing Structure

**Automation Rule:**
- Each module should have corresponding test files
- Test structure mirrors module structure:
  - `domain/{module}/test/`
  - `features/{module}/test/`

**Test Categories:**
- Unit tests for use cases
- Repository tests (with mocked data sources)
- ViewModel tests (with mocked use cases)
- Widget tests for UI components

---

## 7. Implementation Priority

### Phase 1: Core Infrastructure
1. `core/networking`
2. `core/storage`
3. `core/tokens`
4. `core/error_handling`
5. `core/theme`
6. `shared/ui`
7. `shared/kit`

### Phase 2: Authentication
1. `domain/auth`
2. `features/auth`

### Phase 3: Core Features
1. `domain/reviews`
2. `features/reviews`
3. `domain/schools`
4. `features/schools`
5. `domain/people`
6. `features/people`

### Phase 4: Search & Location
1. `domain/location`
2. `domain/search`
3. `features/search`
4. `features/location`

### Phase 5: Subscriptions
1. `domain/subscriptions`
2. `features/subscriptions`

### Phase 6: Notifications
1. `domain/notifications`
2. `features/notifications`

### Phase 7: Advanced Features
1. `domain/deep_linking`
2. `features/deep_linking`
3. `domain/surveys`
4. `features/surveys`
5. `domain/analytics`
6. `features/analytics`
7. `domain/settings`
8. `features/settings`

---

## 8. Module Boundaries Enforcement

### 8.1 Import Rules

**Allowed Imports:**
- Features can import: `domain/*`, `shared/*`, `core/*`
- Domain can import: `core/*`, other `domain/*` (explicit dependencies)
- Core can import: nothing (platform dependencies only)
- Shared can import: `core/theme`

**Forbidden Imports:**
- Features cannot import other `features/*`
- Domain cannot import `features/*`
- Core cannot import `domain/*` or `features/*`

### 8.2 Dependency Validation

**Automation Rule:**
- Use `dependency_validator` package or custom script
- Validate module boundaries in CI/CD
- Fail build if forbidden dependencies detected

---

## 9. Notes for Future Automation

### 9.1 Code Generation

1. **Generate from API Spec:**
   - Parse `API_COLLECTION.md`
   - Generate repository interfaces
   - Generate data source methods
   - Generate domain models

2. **Generate from SRS:**
   - Parse user roles and permissions
   - Generate feature access control
   - Generate navigation guards

3. **Generate from Feature Spec:**
   - Parse acceptance criteria
   - Generate test cases
   - Generate ViewModel methods

### 9.2 Module Templates

Create templates for:
- New domain module
- New feature module
- New use case
- New ViewModel
- New screen

### 9.3 API Client Generation

- Generate API client from OpenAPI/Swagger spec (if available)
- Generate request/response models
- Generate error handling

### 9.4 Navigation Generation

- Generate routes from feature modules
- Generate deep link mappings
- Generate navigation guards

---

**End of Document**

