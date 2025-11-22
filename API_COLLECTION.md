# Scoova Pro API Collection

**Version:** 1.9  
**Base URL:** `https://api.scoovapro.com/api/v1` (Production)  
**Base URL:** `http://localhost:8000/api/v1` (Development)  
**Last Updated:** 2025-01-02  
**Revision:** Complete API collection with all endpoints including: push notification device registration (4 endpoints), anonymous review submission with rate limiting, location-based search (nearby schools with distance calculation), deep linking support (validate/process), enhanced review highlights with subscription gating fields, authentication endpoints (register/login) with automatic device registration, OAuth endpoints (Google/Apple/Callback) with device registration, image upload optimization (upload guidelines endpoint and enhanced upload response with compression metadata and thumbnails), mobile analytics events tracking (POST/GET endpoints for event tracking and querying with batch support), app configuration API with Stripe publishable key and price IDs for all subscription tiers, and all standard CRUD operations across all modules.

## Table of Contents

1. [Authentication](#authentication)
2. [Health Checks](#health-checks)
3. [App Configuration](#app-configuration)
4. [App Deep Linking](#app-deep-linking)
5. [Users](#users)
6. [Schools](#schools)
7. [Reviews](#reviews)
8. [Subscriptions](#subscriptions)
9. [People](#people)
10. [Analytics](#analytics)
11. [Notifications](#notifications)
12. [Surveys](#surveys)
13. [Admin](#admin)
14. [Files](#files)

---

## Authentication

All authenticated endpoints require a JWT token in the Authorization header:
```
Authorization: Bearer <access_token>
```

### Register User (Enhanced with Device Registration)

**POST** `/auth/register/`

**Authentication:** Not Required (AllowAny)

**Request Body (Enhanced):**
```json
{
  "email": "user@example.com",
  "password": "SecurePassword123!",
  "password2": "SecurePassword123!",
  "first_name": "John",
  "last_name": "Doe",
  "device_token": "fcm_token_or_apns_token",
  "platform": "ios" | "android",
  "device_id": "unique_device_identifier",
  "app_version": "1.0.0",
  "os_version": "iOS 17.0" | "Android 14",
  "device_model": "iPhone 15 Pro" | "Samsung Galaxy S24",
  "push_enabled": true
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "first_name": "John",
      "last_name": "Doe",
      ...
    },
    "access": "jwt_access_token",
    "refresh": "jwt_refresh_token",
    "device": {
      "id": "uuid",
      "device_token": "fcm_token",
      "platform": "ios",
      "device_id": "unique_device_identifier",
      "registered_at": "2024-01-01T00:00:00Z"
    }
  }
}
```

**Validation Rules:**
- If any device field is provided, `device_token`, `platform`, and `device_id` become required

### Login (Enhanced with Device Registration)

**POST** `/auth/login/`

**Authentication:** Not Required (AllowAny)

**Request Body (Enhanced):**
```json
{
  "email": "user@example.com",
  "password": "SecurePassword123!",
  "device_token": "fcm_token_or_apns_token",
  "platform": "ios" | "android",
  "device_id": "unique_device_identifier",
  "app_version": "1.0.0",
  "os_version": "iOS 17.0" | "Android 14",
  "device_model": "iPhone 15 Pro" | "Samsung Galaxy S24",
  "push_enabled": true
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "first_name": "John",
      "last_name": "Doe",
      ...
    },
    "access": "jwt_access_token",
    "refresh": "jwt_refresh_token",
    "device": {
      "id": "uuid",
      "device_token": "fcm_token",
      "platform": "ios",
      "device_id": "unique_device_identifier",
      "registered_at": "2024-01-01T00:00:00Z"
    }
  }
}
```

**Validation Rules:**
- If any device field is provided, `device_token`, `platform`, and `device_id` become required

### Logout

**POST** `/auth/logout/`

**Authentication:** Required

**Request Body:**
```json
{
  "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc..."
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Logout successful"
}
```

### Refresh Token

**POST** `/auth/token/refresh/` or `/auth/refresh/`

**Authentication:** Not required

**Request Body:**
```json
{
  "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc..."
}
```

**Response:** `200 OK`
```json
{
  "access": "eyJ0eXAiOiJKV1QiLCJhbGc..."
}
```

### Get Current User

**GET** `/auth/me/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "username": "username",
  "first_name": "John",
  "last_name": "Doe",
  "full_name": "John Doe",
  "role": "reviewer",
  "is_active": true,
  "subscription": {
    "id": "uuid",
    "tier": {
      "name": "premium",
      "display_name": "Premium",
      "price": 29.99
    },
    "status": "active"
  },
  "profile": {
    "bio": "User bio",
    "company": "Company Name"
  }
}
```

### Update Profile

**PUT/PATCH** `/auth/update-profile/`

**Authentication:** Required

**Request Body:**
```json
{
  "first_name": "John",
  "last_name": "Doe",
  "phone": "+1234567890",
  "bio": "Updated bio"
}
```

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "first_name": "John",
  "last_name": "Doe",
  ...
}
```

### Change Password

**POST** `/auth/change-password/`

**Authentication:** Required

**Request Body:**
```json
{
  "old_password": "OldPassword123!",
  "new_password": "NewPassword123!",
  "new_password2": "NewPassword123!"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Password changed successfully"
}
```

### Forgot Password

**POST** `/auth/forgot-password/`

**Authentication:** Not required

**Request Body:**
```json
{
  "email": "user@example.com"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Password reset email sent"
}
```

### Reset Password

**POST** `/auth/reset-password/`

**Authentication:** Not required

**Request Body:**
```json
{
  "token": "reset_token",
  "new_password": "NewPassword123!",
  "new_password2": "NewPassword123!"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Password reset successfully"
}
```

### OAuth Providers

**GET** `/auth/oauth/providers/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "providers": [
    {
      "name": "google",
      "display_name": "Google",
      "auth_url": "/api/v1/auth/oauth/google/"
    },
    {
      "name": "apple",
      "display_name": "Apple",
      "auth_url": "/api/v1/auth/oauth/apple/"
    }
  ]
}
```

### Google OAuth Login (Enhanced with Device Registration)

**GET** `/auth/oauth/google/` (Web - Redirect)

**Authentication:** Not Required (AllowAny)

**Response:** `302 Redirect` to Google OAuth consent screen

**POST** `/auth/oauth/google/` (Mobile - Direct)

**Authentication:** Not Required (AllowAny)

**Request Body (Enhanced):**
```json
{
  "access_token": "google_access_token",
  "device_token": "fcm_token_or_apns_token",
  "platform": "ios" | "android",
  "device_id": "unique_device_identifier",
  "app_version": "1.0.0",
  "os_version": "iOS 17.0" | "Android 14",
  "device_model": "iPhone 15 Pro" | "Samsung Galaxy S24",
  "push_enabled": true
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Google authentication successful",
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      ...
    },
    "access": "jwt_access_token",
    "refresh": "jwt_refresh_token",
    "is_new_user": false,
    "redirect_url": "scoova://auth/success",
    "device": {
      "id": "uuid",
      "device_token": "fcm_token",
      "platform": "ios",
      "device_id": "unique_device_identifier",
      "registered_at": "2024-01-01T00:00:00Z"
    }
  }
}
```

### Apple OAuth Login (Enhanced with Device Registration)

**GET** `/auth/oauth/apple/` (Web - Redirect)

**Authentication:** Not Required (AllowAny)

**Response:** `302 Redirect` to Apple Sign-In

**POST** `/auth/oauth/apple/` (Mobile - Direct)

**Authentication:** Not Required (AllowAny)

**Request Body (Enhanced):**
```json
{
  "identity_token": "apple_identity_token",
  "authorization_code": "apple_authorization_code",
  "device_token": "fcm_token_or_apns_token",
  "platform": "ios" | "android",
  "device_id": "unique_device_identifier",
  "app_version": "1.0.0",
  "os_version": "iOS 17.0" | "Android 14",
  "device_model": "iPhone 15 Pro" | "Samsung Galaxy S24",
  "push_enabled": true
}
```

**Response:** `200 OK` (same structure as Google OAuth)

### OAuth Callback (Enhanced with Device Registration)

**POST** `/auth/oauth/callback/`

**Authentication:** Not Required (AllowAny)

**Request Body (Enhanced):**
```json
{
  "provider": "google" | "apple",
  "code": "oauth_code",
  "redirect_uri": "scoova://auth/success",
  "platform": "ios" | "android",
  "device_token": "fcm_token_or_apns_token",
  "device_id": "unique_device_identifier",
  "app_version": "1.0.0",
  "os_version": "iOS 17.0" | "Android 14",
  "device_model": "iPhone 15 Pro" | "Samsung Galaxy S24",
  "push_enabled": true
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "OAuth authentication successful",
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      ...
    },
    "access": "jwt_access_token",
    "refresh": "jwt_refresh_token",
    "is_new_user": false,
    "redirect_url": "scoova://auth/success",
    "device": {
      "id": "uuid",
      "device_token": "fcm_token",
      "platform": "ios",
      "device_id": "unique_device_identifier",
      "registered_at": "2024-01-01T00:00:00Z"
    }
  }
}
```

---

## Health Checks

### Health Check

**GET** `/health/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "status": "ok",
  "service": "scoova-pro-api",
  "version": "1.0.0"
}
```

### Detailed Health Check

**GET** `/health/detailed/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "status": "healthy",
  "database": "connected",
  "redis": "connected",
  "service": "scoova-pro-api"
}
```

### Readiness Check

**GET** `/health/ready/`

**Authentication:** Not required

**Response:** `200 OK` or `503 Service Unavailable`

### Liveness Check

**GET** `/health/live/`

**Authentication:** Not required

**Response:** `200 OK`

### Health Metrics

**GET** `/health/metrics/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "uptime": 12345,
  "requests": 1000,
  "errors": 5
}
```

---

## App Configuration

The app configuration endpoint provides dynamic configuration for Flutter mobile apps, including brand colors from the SCOOVA Design System, feature flags, third-party service configurations, app versioning, and extensible key/value pairs.

### Get App Configuration

**GET** `/app-config/`

**Authentication:** Not required

**Query Parameters:**
- `platform` (optional) - Platform type: `ios`, `android`, `web`, or `all` (default: `all`)

**Request Headers (Optional):**
- `If-None-Match` - ETag value for conditional requests (returns 304 if unchanged)
- `If-Modified-Since` - Date for conditional requests (returns 304 if unchanged)

**Response Headers:**
- `ETag` - MD5 hash of configuration content
- `Last-Modified` - Timestamp of last configuration update
- `Cache-Control` - `public, max-age=3600` (1 hour cache)
- `Access-Control-Expose-Headers` - `ETag, Last-Modified, Cache-Control`

**Rate Limiting:** 100 requests/hour per IP

**Example Request:**
```bash
GET /api/v1/app-config/?platform=ios
```

**Response:** `200 OK`
```json
{
  "brand_colors": {
    "light": {
      "primary": "#FF385C",
      "secondary": "#FF5A76",
      "background": "#FFFFFF",
      "surface": "#FAFAFA",
      "text_primary": "#111111",
      "text_secondary": "#6B6B6B",
      "success": "#00A884",
      "warning": "#FFB100",
      "error": "#E03153"
    },
    "dark": {
      "primary": "#FF647A",
      "secondary": "#FF7B8E",
      "background": "#111111",
      "surface": "#1A1A1A",
      "text_primary": "#FAFAFA",
      "text_secondary": "#A1A1A1",
      "success": "#4ADEB8",
      "warning": "#FFD666",
      "error": "#FF647A"
    }
  },
  "gradients": null,
  "typography": {
    "display_xl": {
      "font": "Inter",
      "weight": "700",
      "size": "clamp(2.2rem, 4vw + 1rem, 3.5rem)",
      "line_height": "1.3"
    },
    "title_l": {
      "font": "Inter",
      "weight": "600",
      "size": "clamp(1.5rem, 2vw + 0.6rem, 2rem)",
      "line_height": "1.4"
    },
    "body_m": {
      "font": "Inter",
      "weight": "400",
      "size": "clamp(1rem, 1vw + 0.3rem, 1.1rem)",
      "line_height": "1.6"
    },
    "caption": {
      "font": "Inter",
      "weight": "500",
      "size": "0.875rem",
      "line_height": "1.4"
    }
  },
  "feature_flags": {
    "enable_reviews": true,
    "enable_subscriptions": true,
    "enable_analytics": true,
    "enable_push_notifications": true
  },
  "stripe": {
    "publishable_key": "pk_test_51234567890abcdefghijklmnopqrstuvwxyz",
    "price_ids": {
      "premium_monthly": "price_1ABC123DEF456GHI789",
      "premium_yearly": "price_1ABC123DEF456GHI790",
      "institution_monthly": "price_1ABC123DEF456GHI791",
      "institution_yearly": "price_1ABC123DEF456GHI792"
    }
  },
  "apple": {
    "merchant_id": "merchant.com.scoovapro"
  },
  "google": {
    "maps_api_key": "AIzaSyB1234567890abcdefghijklmnopqrstuv",
    "oauth_client_id": "1234567890-abcdefghijklmnopqrstuvwxyz.apps.googleusercontent.com"
  },
  "firebase": {
    "api_key": "AIzaSyB1234567890abcdefghijklmnopqrstuv",
    "auth_domain": "scoovapro.firebaseapp.com",
    "project_id": "scoovapro",
    "storage_bucket": "scoovapro.appspot.com",
    "messaging_sender_id": "123456789012",
    "app_id": "1:123456789012:ios:abcdef1234567890"
  },
  "app_versioning": {
    "current_version": "1.2.0",
    "min_supported_version": "1.0.0",
    "force_update": false
  },
  "urls": {
    "privacy_policy_url": "https://scoovapro.com/privacy",
    "terms_url": "https://scoovapro.com/terms",
    "help_center_url": "https://help.scoovapro.com"
  },
  "config": {
    "api_base_url": "https://api.scoovapro.com",
    "cdn_url": "https://cdn.scoovapro.com",
    "max_upload_size_mb": 10,
    "enable_debug_logging": false
  }
}
```

**304 Not Modified Response:**

If the configuration hasn't changed since the last request (using `If-None-Match` or `If-Modified-Since` headers):

**Response:** `304 Not Modified`
```
HTTP/1.1 304 Not Modified
ETag: "a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6"
Last-Modified: Wed, 19 Nov 2025 12:00:00 GMT
Cache-Control: public, max-age=3600
```

**Error Response (Invalid Platform):**

**Request:**
```bash
GET /api/v1/app-config/?platform=invalid
```

**Response:** `400 Bad Request`
```json
{
  "error": "Invalid platform parameter",
  "valid_platforms": ["ios", "android", "web", "all"]
}
```

### Response Structure

The app configuration response includes:

1. **Brand Colors** - Light and dark theme colors extracted from SCOOVA Design System
2. **Typography** - Font scales, weights, sizes, and line heights
3. **Feature Flags** - Enable/disable app modules dynamically
4. **Stripe Config** - Publishable key and price IDs for all subscription tiers (never exposes secret keys)
   - `publishable_key`: Stripe publishable key for client-side payment initialization
   - `price_ids`: Object containing all subscription price IDs:
     - `premium_monthly`: Premium tier monthly subscription price ID
     - `premium_yearly`: Premium tier yearly subscription price ID
     - `institution_monthly`: Institution tier monthly subscription price ID
     - `institution_yearly`: Institution tier yearly subscription price ID
   - **Note**: All Stripe configuration is loaded from environment variables and is safe for client-side use
5. **Apple Config** - Merchant ID for Apple Pay
6. **Google Config** - Maps API key and OAuth client ID
7. **Firebase Config** - Complete Firebase configuration for push notifications
8. **App Versioning** - Current version, minimum supported version, force update flag
9. **URLs** - Privacy policy, terms of service, help center URLs
10. **Generic Config** - Extensible key/value pairs for custom settings

### Caching

The endpoint supports HTTP caching with:
- **ETag** - MD5 hash of configuration content for conditional requests
- **Last-Modified** - Timestamp-based caching
- **Cache-Control** - 1 hour public cache (`max-age=3600`)

**Best Practice:** Mobile apps should cache the configuration locally and use `If-None-Match` header to check for updates, reducing bandwidth and improving performance.

### Platform-Specific Configuration

Different platforms can have different configurations:
- **iOS** (`?platform=ios`) - iOS-specific Firebase app ID and Apple Pay merchant ID
- **Android** (`?platform=android`) - Android-specific Firebase app ID and Google Maps API key
- **Web** (`?platform=web`) - Web-specific OAuth client IDs
- **All** (`?platform=all` or default) - Returns configuration for all platforms

### Security

- ✅ **Rate Limited**: 100 requests/hour per IP address
- ✅ **No Secrets**: Only client-safe keys exposed (Stripe publishable key, not secret key)
- ✅ **Public Access**: No authentication required (configurable)
- ✅ **Platform Validation**: Validates platform parameter

### Stripe Configuration Usage

The Stripe configuration in the app config response provides everything needed for mobile apps to initialize Stripe payments:

**Frontend/Mobile App Usage:**
```javascript
// Fetch app config
const config = await fetch('/api/v1/app-config/').then(r => r.json());

// Initialize Stripe with publishable key
const stripe = Stripe(config.stripe.publishable_key);

// Use price IDs for checkout
const priceId = config.stripe.price_ids.premium_monthly;
```

**Environment Variables Required:**
- `STRIPE_PUBLISHABLE_KEY` - Stripe publishable key (pk_test_... or pk_live_...)
- `STRIPE_PRICE_PREMIUM_MONTHLY` - Premium monthly price ID
- `STRIPE_PRICE_PREMIUM_YEARLY` - Premium yearly price ID
- `STRIPE_PRICE_INSTITUTION_MONTHLY` - Institution monthly price ID
- `STRIPE_PRICE_INSTITUTION_YEARLY` - Institution yearly price ID

**Note:** This endpoint is already included in `backend/api/v1/urls.py` as:
```python
path('app-config/', include('apps.app_config.urls')),
```

---

## App Deep Linking

Deep linking endpoints for mobile app support, allowing apps to handle custom URL schemes and universal links.

### Validate Deep Link

**GET** `/app/deep-link/validate/`

**Authentication:** Not required

**Query Parameters:**
- `link` (required) - Deep link URL to validate (e.g., `scoova://survey/abc123` or `https://app.scoovapro.com/survey/abc123?token=xyz`)

**Response:** `200 OK`
```json
{
  "valid": true,
  "type": "survey",
  "resource_id": "uuid",
  "token": "invitation_token",
  "redirect_path": "/surveys/uuid?token=invitation_token",
  "requires_auth": true,
  "expires_at": "2024-12-31T23:59:59Z",
  "metadata": {
    "token": "invitation_token",
    "action": "open_survey"
  }
}
```

**Error Response:** `400 Bad Request` or `404 Not Found`
```json
{
  "valid": false,
  "error": "Invalid deep link format",
  "message": "The provided link is not a valid Scoova deep link. Valid types: survey, review, school, person, claim, auth"
}
```

**Valid Link Types:**
- `survey` - Survey deep links (e.g., `scoova://survey/{id}?token={token}`)
- `review` - Review deep links (e.g., `scoova://review/{id}`)
- `school` - School deep links (e.g., `scoova://school/{id}`)
- `person` - Person/educator deep links (e.g., `scoova://person/{id}`)
- `claim` - School claim deep links
- `auth` - Authentication deep links

**Example Requests:**
```bash
# Custom scheme
GET /api/v1/app/deep-link/validate/?link=scoova://survey/abc123?token=xyz

# HTTPS URL
GET /api/v1/app/deep-link/validate/?link=https://app.scoovapro.com/school/abc123
```

### Process Deep Link

**POST** `/app/deep-link/process/`

**Authentication:** Not required

**Request Body:**
```json
{
  "link": "scoova://survey/abc123?token=xyz",
  "device_id": "device-uuid",
  "platform": "ios",
  "app_version": "1.2.0"
}
```

**Response:** `200 OK`
```json
{
  "type": "survey",
  "resource": {
    "id": "uuid",
    "title": "Survey Title",
    "description": "Survey description",
    "is_active": true
  },
  "action": "open_survey",
  "redirect_url": "scoova://survey/uuid?token=xyz",
  "data": {
    "invitation_token": "xyz",
    "survey_url": "/surveys/uuid?token=xyz"
  }
}
```

**Error Response:** `400 Bad Request` or `404 Not Found`
```json
{
  "error": "Resource not found",
  "message": "Survey not found"
}
```

**Request Body Fields:**
- `link` (required) - Deep link URL to process
- `device_id` (optional) - Device identifier for analytics
- `platform` (optional) - Platform type (`ios`, `android`, `web`)
- `app_version` (optional) - App version for compatibility checks

**Supported Link Formats:**
- Custom scheme: `scoova://{type}/{id}?token={token}`
- HTTPS URL: `https://app.scoovapro.com/{type}/{id}?token={token}`

**Response Actions:**
- `open_survey` - Open survey in app
- `open_school` - Open school profile
- `open_review` - Open review detail
- `open_person` - Open person profile

---

## Users

### List Users

**GET** `/users/`

**Authentication:** Required (Admin)

**Query Parameters:**
- `search` - Search by email, username
- `role` - Filter by role (admin, reviewer, school_owner)
- `is_active` - Filter by active status
- `page` - Page number
- `page_size` - Items per page

**Response:** `200 OK`
```json
{
  "count": 100,
  "next": "http://api/v1/users/?page=2",
  "previous": null,
  "results": [
    {
      "id": "uuid",
      "email": "user@example.com",
      "username": "username",
      "first_name": "John",
      "last_name": "Doe",
      "role": "reviewer",
      "is_active": true
    }
  ]
}
```

### Get User

**GET** `/users/{id}/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "username": "username",
  "first_name": "John",
  "last_name": "Doe",
  "role": "reviewer",
  "is_active": true
}
```

### Update User

**PATCH** `/users/{id}/`

**Authentication:** Required (Self or Admin)

**Request Body:**
```json
{
  "first_name": "John",
  "last_name": "Doe"
}
```

**Response:** `200 OK`

### Delete User

**DELETE** `/users/{id}/`

**Authentication:** Required (Admin)

**Response:** `204 No Content`

### User Profiles

**GET** `/users/profiles/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "count": 1,
  "results": [
    {
      "id": "uuid",
      "user": "uuid",
      "bio": "User bio",
      "company": "Company Name",
      "profession": "Developer"
    }
  ]
}
```

**POST** `/users/profiles/`

**Authentication:** Required

**Request Body:**
```json
{
  "bio": "User bio",
  "company": "Company Name",
  "profession": "Developer"
}
```

**Response:** `201 Created`

**GET** `/users/profiles/{id}/`

**Authentication:** Required

**PATCH** `/users/profiles/{id}/`

**Authentication:** Required

---

## Schools

### List Schools

**GET** `/schools/`

**Authentication:** Not required (Public)

**Query Parameters (Enhanced with Location Support):**
- `latitude` (optional): User's latitude (-90 to 90)
- `longitude` (optional): User's longitude (-180 to 180)
- `sort_by_distance` (optional): Sort by distance (requires lat/long)
- `closest_to_me` (optional): Filter closest schools (legacy support)
- `lat` (optional): Legacy latitude parameter
- `lng` (optional): Legacy longitude parameter
- `search` - Search by name, description, city, country, curriculum
- `country` - Filter by country
- `city` - Filter by city
- `curriculum` - Filter by curriculum (IB, British, American, etc.)
- `school_type` - Filter by type (international, local, etc.)
- `is_verified` - Filter by verification status
- `ordering` - Order by (name, created_at, total_students)
- `page` - Page number
- `page_size` - Items per page

**Response:** `200 OK`
```json
{
  "count": 150,
  "next": "http://api/v1/schools/?page=2",
  "previous": null,
  "results": [
    {
      "id": "uuid",
      "name": "International School of Singapore",
      "description": "Leading international school...",
      "city": "Singapore",
      "country": "Singapore",
      "curriculum": "IB",
      "school_type": "international",
      "total_students": 1200,
      "is_verified": true,
      "overall_rating": 4.5,
      "images": [
        {
          "id": "uuid",
          "image": "school_images/image.jpg",
          "caption": "Main building",
          "order": 1
        }
      ]
    }
  ]
}
```

**Note:** When `latitude` and `longitude` are provided, results include `distance_km` and `distance_formatted` fields:
```json
{
  "id": "uuid",
  "name": "International School of Singapore",
  "distance_km": 5.2,
  "distance_formatted": "5.2 km",
  ...
}
```

### Nearby Schools Search (Optimized)

**GET** `/schools/nearby/`

**Authentication:** Not Required (AllowAny)

**Query Parameters:**
- `latitude` (required): User's latitude (-90 to 90)
- `longitude` (required): User's longitude (-180 to 180)
- `radius` (optional): Search radius in km (default: 50, max: 500)
- `limit` (optional): Max results (default: 20, max: 100)
- `country` (optional): Filter by country
- `city` (optional): Filter by city
- `curriculum` (optional): Filter by curriculum

**Example Request:**
```
GET /api/v1/schools/nearby/?latitude=1.3521&longitude=103.8198&radius=25&limit=50&country=Singapore
```

**Response:** `200 OK`
```json
{
  "success": true,
  "count": 10,
  "results": [
    {
      "id": "uuid",
      "name": "School Name",
      "city": "Singapore",
      "country": "Singapore",
      "curriculum": "IB",
      "latitude": 1.3521,
      "longitude": 103.8198,
      "distance_km": 2.5,
      "distance_formatted": "2.5 km",
      "average_rating": 4.5,
      "reviews_count": 25,
      ...
    }
  ]
}
```

**Error Response (Invalid Coordinates):**
```json
{
  "error": "Validation failed",
  "details": {
    "latitude": ["Latitude must be between -90 and 90"],
    "longitude": ["Longitude must be between -180 and 180"]
  }
}
```

### Get School

**GET** `/schools/{id}/`

**Authentication:** Not required (Public)

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "name": "International School of Singapore",
  "description": "Full description...",
  "short_description": "Brief description",
  "city": "Singapore",
  "country": "Singapore",
  "state": null,
  "address": "123 School Street",
  "postal_code": "123456",
  "latitude": 1.3521,
  "longitude": 103.8198,
  "curriculum": "IB",
  "school_type": "international",
  "total_students": 1200,
  "age_range_min": 3,
  "age_range_max": 18,
  "founded_year": 2000,
  "website": "https://school.edu",
  "phone": "+65 1234 5678",
  "email": "info@school.edu",
  "status": "active",
  "is_verified": true,
  "languages_offered": ["English", "Mandarin"],
  "facilities": ["Library", "Sports Complex"],
  "overall_rating": 4.5,
  "total_reviews": 45,
  "images": [...],
  "contacts": [...],
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Create School

**POST** `/schools/`

**Authentication:** Required

**Request Body:**
```json
{
  "name": "New International School",
  "description": "School description",
  "short_description": "Brief description",
  "city": "Singapore",
  "country": "Singapore",
  "curriculum": "IB",
  "school_type": "international",
  "total_students": 500,
  "age_range_min": 3,
  "age_range_max": 18,
  "founded_year": 2020,
  "website": "https://newschool.edu",
  "phone": "+65 1234 5678",
  "email": "info@newschool.edu"
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "name": "New International School",
  "status": "active",
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Update School

**PATCH** `/schools/{id}/`

**Authentication:** Required (Owner or Admin)

**Request Body:**
```json
{
  "description": "Updated description",
  "total_students": 600
}
```

**Response:** `200 OK`

### Delete School

**DELETE** `/schools/{id}/`

**Authentication:** Required (Owner or Admin)

**Response:** `204 No Content`

### Save/Follow School

**POST** `/schools/following/`

**Authentication:** Required

**Request Body:**
```json
{
  "school_id": "uuid"
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "school": {
    "id": "uuid",
    "name": "School Name"
  },
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Unsave/Unfollow School

**DELETE** `/schools/following/`

**Authentication:** Required

**Request Body:**
```json
{
  "school_id": "uuid"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "School unsaved successfully"
}
```

### Get Saved Schools

**GET** `/schools/following/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "results": [
    {
      "id": "uuid",
      "school": {
        "id": "uuid",
        "name": "School Name",
        "city": "Singapore",
        "country": "Singapore"
      },
      "created_at": "2024-01-01T00:00:00Z"
    }
  ],
  "count": 5
}
```

### Get Saved Schools (Alternative)

**GET** `/schools/saved/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "count": 5,
  "results": [
    {
      "id": "uuid",
      "name": "School Name",
      "city": "Singapore",
      "country": "Singapore"
    }
  ]
}
```

### Get My Schools

**GET** `/schools/my-schools/`

**Authentication:** Required (School Owner)

**Query Parameters:**
- `search` - Search query
- `status` - Filter by status
- `ordering` - Sort field
- `page` - Page number
- `page_size` - Items per page

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "count": 10,
    "results": [
      {
        "id": "uuid",
        "name": "My School",
        "status": "active"
      }
    ]
  }
}
```

### Follow/Unfollow School

**POST** `/schools/{id}/follow/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "School followed successfully"
}
```

**DELETE** `/schools/{id}/follow/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "School unfollowed successfully"
}
```

### Submit School for Review

**POST** `/schools/{id}/submit-for-review/`

**Authentication:** Required (Owner)

**Request Body:**
```json
{
  "notes": "Ready for review"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "School submitted for review",
  "data": {
    "id": "uuid",
    "status": "pending"
  }
}
```

### Get School Revisions

**GET** `/schools/{id}/revisions/`

**Authentication:** Required (Owner or Admin)

**Response:** `200 OK`
```json
{
  "count": 3,
  "results": [
    {
      "id": "uuid",
      "status": "pending",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Approve Auto-Created School

**POST** `/schools/{id}/approve-auto-created/`

**Authentication:** Required (Admin)

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "School approved",
  "data": {
    "id": "uuid",
    "status": "active"
  }
}
```

### Reject Auto-Created School

**POST** `/schools/{id}/reject-auto-created/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "rejection_reason": "Duplicate school"
}
```

**Response:** `200 OK`

### Get Validation Status

**GET** `/schools/{id}/validation-status/`

**Authentication:** Required (Owner or Admin)

**Response:** `200 OK`
```json
{
  "status": "valid",
  "validation_errors": [],
  "last_validated": "2024-01-01T00:00:00Z"
}
```

### Get Pending Auto-Created Schools

**GET** `/schools/pending-auto-created/`

**Authentication:** Required (Admin)

**Response:** `200 OK`
```json
{
  "count": 5,
  "results": [
    {
      "id": "uuid",
      "name": "Auto-created School",
      "status": "pending",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Merge Schools

**POST** `/schools/{id}/merge-schools/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "target_school_id": "uuid",
  "merge_notes": "Merging duplicate schools"
}
```

**Response:** `200 OK`

### Rollback Auto-Created School

**POST** `/schools/{id}/rollback-auto-created/`

**Authentication:** Required (Admin)

**Response:** `200 OK`

### Get Merge Candidates

**GET** `/schools/{id}/merge-candidates/`

**Authentication:** Required (Admin)

**Response:** `200 OK`
```json
{
  "count": 3,
  "results": [
    {
      "id": "uuid",
      "name": "Similar School",
      "similarity_score": 0.95
    }
  ]
}
```

### Get Auto-Create Analytics

**GET** `/schools/auto-create-analytics/`

**Authentication:** Required (Admin)

**Response:** `200 OK`
```json
{
  "total_auto_created": 50,
  "pending_approval": 5,
  "approved": 40,
  "rejected": 5
}
```

### Get Featured Schools

**GET** `/schools/featured/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "count": 10,
  "results": [
    {
      "id": "uuid",
      "name": "Featured School",
      "is_featured": true
    }
  ]
}
```

### Search Schools

**GET** `/schools/search/`

**Authentication:** Not required

**Query Parameters:**
- `q` - Search query
- `country` - Filter by country
- `city` - Filter by city

**Response:** `200 OK`

### Verify School

**POST** `/schools/{id}/verify/`

**Authentication:** Required (Admin)

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "School verified",
  "data": {
    "id": "uuid",
    "is_verified": true
  }
}
```

### Get School Images

**GET** `/schools/{id}/images/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "count": 5,
  "results": [
    {
      "id": "uuid",
      "image": "school_images/image.jpg",
      "caption": "Main building",
      "order": 1
    }
  ]
}
```

### Get School Contacts

**GET** `/schools/{id}/contacts/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "count": 3,
  "results": [
    {
      "id": "uuid",
      "name": "John Doe",
      "contact_type": "admissions",
      "email": "admissions@school.edu",
      "phone": "+65 1234 5678"
    }
  ]
}
```

### Add School Contact

**POST** `/schools/{id}/add-contact/`

**Authentication:** Required (Owner or Admin)

**Request Body:**
```json
{
  "name": "John Doe",
  "contact_type": "admissions",
  "email": "admissions@school.edu",
  "phone": "+65 1234 5678",
  "is_primary": false
}
```

**Response:** `201 Created`

### Remove School Image

**DELETE** `/schools/{id}/remove-image/{image_index}/`

**Authentication:** Required (Owner or Admin)

**Response:** `200 OK`

### Get School Gallery

**GET** `/schools/{id}/gallery/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "images": [
    {
      "id": "uuid",
      "image": "school_images/image.jpg",
      "caption": "Main building",
      "order": 1
    }
  ]
}
```

### Validate School Gallery

**POST** `/schools/{id}/validate-gallery/`

**Authentication:** Required (Owner or Admin)

**Response:** `200 OK`
```json
{
  "valid": true,
  "errors": []
}
```

### Get Management Tools

**GET** `/schools/management-tools/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "tools": [
    {
      "name": "merge_schools",
      "description": "Merge duplicate schools",
      "available": true
    }
  ]
}
```

### Upload School Image (Enhanced with Compression & Thumbnails)

**POST** `/schools/{id}/upload-image/`

**Authentication:** Required (Owner or Admin)

**Request:** `multipart/form-data`
- `image` - Image file (JPEG, PNG, WebP, max 10MB)
- `caption` - Image caption (optional)
- `order` - Display order (optional)
- `compress` (optional) - Auto-compress: `true` | `false` (default: `true`)
- `quality` (optional) - JPEG quality 1-100 (default: 85)
- `max_width` (optional) - Max width in pixels
- `max_height` (optional) - Max height in pixels

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "image": "school_images/image.jpg",
  "thumbnail": "school_images/image_thumb.jpg",
  "caption": "Main building",
  "order": 1,
  "original_size": 2048000,
  "compressed_size": 512000,
  "compression_ratio": 0.25,
  "width": 1920,
  "height": 1080,
  "format": "jpeg",
  "uploaded_at": "2024-01-01T00:00:00Z"
}
```

**Enhanced Response Fields:**
- `thumbnail` - Path to generated thumbnail (400x300px, quality 75)
- `original_size` - Original file size in bytes
- `compressed_size` - Compressed file size in bytes
- `compression_ratio` - Compression ratio (compressed/original, e.g., 0.25 = 25% of original)
- `width` - Processed image width in pixels
- `height` - Processed image height in pixels
- `format` - Image format (jpeg, png, webp)

**Compression Behavior:**
- Images are automatically resized to max 1920x1080 while maintaining aspect ratio
- JPEG quality defaults to 85 (adjustable via `quality` parameter)
- Thumbnails are automatically generated at 400x300px (or 400x400px for square images)
- Original file size is preserved for comparison

**Example Request:**
```bash
POST /api/v1/schools/{id}/upload-image/
Content-Type: multipart/form-data

image: [file]
caption: "Main building"
compress: true
quality: 85
max_width: 1920
max_height: 1080
```

### School Claims

**GET** `/schools/claims/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "count": 2,
  "results": [
    {
      "id": "uuid",
      "school": {
        "id": "uuid",
        "name": "School Name"
      },
      "requester_email": "requester@example.com",
      "requester_name": "John Doe",
      "status": "pending",
      "verification_status": "pending",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

**POST** `/schools/claims/`

**Authentication:** Not required

**Request Body:**
```json
{
  "school": "uuid",
  "requester_email": "requester@example.com",
  "requester_name": "John Doe",
  "requester_position": "Principal",
  "requester_phone": "+65 1234 5678",
  "claim_reason": "I am the principal of this school",
  "verification_documents": []
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "school": "uuid",
  "status": "pending",
  "verification_status": "pending",
  "created_at": "2024-01-01T00:00:00Z"
}
```

**GET** `/schools/claims/{id}/`

**Authentication:** Required

**PATCH** `/schools/claims/{id}/`

**Authentication:** Required (Admin)

**POST** `/schools/claims/{id}/approve/`

**Authentication:** Required (Admin)

**POST** `/schools/claims/{id}/reject/`

**Authentication:** Required (Admin)

**POST** `/schools/claims/{id}/moderate/`

**Authentication:** Required (Admin)

### Verify Email for Claim

**POST** `/schools/claims/verify-email/`

**Authentication:** Not required

**Request Body:**
```json
{
  "token": "verification_token"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Email verified successfully",
  "data": {
    "id": "uuid",
    "status": "pending",
    "verification_status": "verified"
  }
}
```

### Activate Claim

**POST** `/schools/claims/{id}/activate/`

**Authentication:** Required (Admin)

**Response:** `200 OK`

### Check My Claims

**GET** `/schools/claims/check-my-claims/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "count": 2,
  "results": [
    {
      "id": "uuid",
      "school": {
        "id": "uuid",
        "name": "School Name"
      },
      "status": "pending"
    }
  ]
}
```

### Manually Link Claims

**POST** `/schools/claims/manually-link-claims/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "claim_id": "uuid",
  "user_id": "uuid"
}
```

**Response:** `200 OK`

### Delete Claims by School

**DELETE** `/schools/claims/delete-by-school/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "school_id": "uuid"
}
```

**Response:** `200 OK`

### Bulk Delete Claims

**POST** `/schools/claims/bulk-delete/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "claim_ids": ["uuid1", "uuid2"]
}
```

**Response:** `200 OK`

### School Replies

**GET** `/schools/claims/replies/`

**Authentication:** Required

**POST** `/schools/claims/replies/`

**Authentication:** Required (School Owner)

**Request Body:**
```json
{
  "claim": "uuid",
  "reply_text": "Thank you for your claim. We will review it."
}
```

**Response:** `201 Created`

---

## Reviews

### List Reviews

**GET** `/reviews/`

**Authentication:** Not required (Public)

**Query Parameters:**
- `school` - Filter by school ID
- `user` - Filter by user ID
- `status` - Filter by status (pending, approved, rejected)
- `review_form` - Filter by form type (short, long)
- `overall_rating` - Filter by rating (1-5)
- `ordering` - Order by (created_at, overall_rating)
- `page` - Page number
- `page_size` - Items per page

**Response:** `200 OK`
```json
{
  "count": 100,
  "next": "http://api/v1/reviews/?page=2",
  "previous": null,
  "results": [
    {
      "id": "uuid",
      "school": {
        "id": "uuid",
        "name": "School Name"
      },
      "title": "Great School Experience",
      "content": "Review content...",
      "overall_rating": 5,
      "review_form": "long",
      "academics_rating": 5,
      "facilities_rating": 4,
      "staff_rating": 5,
      "value_rating": 4,
      "pros": "Excellent teachers, great facilities",
      "cons": "High tuition fees",
      "reviewer_type": "parent",
      "status": "approved",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Get Review

**GET** `/reviews/{id}/`

**Authentication:** Not required (Public)

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "school": {
    "id": "uuid",
    "name": "School Name"
  },
  "title": "Great School Experience",
  "content": "Full review content...",
  "overall_rating": 5,
  "review_form": "long",
  "academics_rating": 5,
  "facilities_rating": 4,
  "staff_rating": 5,
  "value_rating": 4,
  "pros": "Excellent teachers, great facilities",
  "cons": "High tuition fees",
  "detailed_text": "Additional detailed review...",
  "reviewer_type": "parent",
  "would_recommend": true,
  "attendance_years": "2020-2024",
  "status": "approved",
  "school_reply": {
    "id": "uuid",
    "reply_text": "Thank you for your review!",
    "status": "approved",
    "created_at": "2024-01-02T00:00:00Z"
  },
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Create Review

**POST** `/reviews/`

**Authentication:** Required

**Request Body (Short Form):**
```json
{
  "school": "uuid",
  "title": "Great School",
  "content": "This is a great school with excellent facilities and teachers.",
  "overall_rating": 5,
  "reviewer_type": "parent",
  "review_form": "short"
}
```

**Request Body (Long Form):**
```json
{
  "school": "uuid",
  "title": "Comprehensive Review of International School",
  "content": "Detailed review content...",
  "overall_rating": 5,
  "reviewer_type": "parent",
  "review_form": "long",
  "academics_rating": 5,
  "facilities_rating": 4,
  "staff_rating": 5,
  "value_rating": 4,
  "pros": "Excellent teachers, great facilities, diverse curriculum",
  "cons": "High tuition fees, limited parking",
  "detailed_text": "Additional detailed information about the school...",
  "would_recommend": true,
  "attendance_years": "2020-2024"
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "school": "uuid",
  "title": "Great School",
  "status": "pending",
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Submit Anonymous Review

**POST** `/reviews/anonymous/`

**Authentication:** Not Required (AllowAny)

**Request Body:**
```json
{
  "school_id": "uuid",
  "school_name": "New School Name",
  "title": "Great school experience",
  "content": "Detailed review content here...",
  "overall_rating": 5,
  "reviewer_type": "alumni" | "parent" | "educator",
  "device_id": "unique_device_identifier",
  "review_form": "short" | "long",
  "academics_rating": 5,
  "facilities_rating": 4,
  "staff_rating": 5,
  "value_rating": 4,
  "pros": "Great facilities, excellent teachers",
  "cons": "Expensive tuition",
  "detailed_text": "More detailed review...",
  "would_recommend": true,
  "attendance_years": "2020-2024"
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "message": "Review submitted successfully",
  "data": {
    "id": "uuid",
    "school": {
      "id": "uuid",
      "name": "School Name"
    },
    "title": "Great school experience",
    "content": "Detailed review content here...",
    "overall_rating": 5,
    "reviewer_type": "alumni",
    "is_anonymous": true,
    "status": "pending",
    "unlock_eligible": true,
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

**Rate Limiting:**
- Max 5 reviews per hour per device/IP
- Returns `429 Too Many Requests` if limit exceeded

**Error Response (Rate Limited):**
```json
{
  "error": "Rate limit exceeded",
  "message": "Too many anonymous reviews. Please try again later or create an account.",
  "retry_after": 3600
}
```

**Note:** If `school_name` is provided and `school_id` doesn't exist, a new school will be auto-created.

### Update Review (Admin Only)

**PATCH** `/reviews/{id}/`

**Authentication:** Required (Platform Admin Only)

**Note:** Regular users cannot edit their reviews after submission. This endpoint is only available to platform administrators for moderation purposes. Users cannot track, edit, or delete their reviews per platform rules.

**Request Body:**
```json
{
  "title": "Updated Review Title",
  "content": "Updated review content"
}
```

**Response:** `200 OK`

### Delete Review (Admin Only)

**DELETE** `/reviews/{id}/`

**Authentication:** Required (Platform Admin Only)

**Note:** Regular users cannot delete their reviews after submission. This endpoint is only available to platform administrators for moderation purposes. Users cannot track, edit, or delete their reviews per platform rules.

**Response:** `204 No Content`

### Moderate Review

**POST** `/reviews/{id}/moderate/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "action": "approve",
  "moderation_notes": "Review meets guidelines"
}
```

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "status": "approved",
  "moderated_at": "2024-01-01T00:00:00Z"
}
```

### Approve Review

**POST** `/reviews/{id}/approve/`

**Authentication:** Required (Admin)

**Response:** `200 OK`

### Reject Review

**POST** `/reviews/{id}/reject/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "rejection_reason": "Does not meet community guidelines"
}
```

**Response:** `200 OK`

### Vote on Review

**POST** `/reviews/{id}/vote/`

**Authentication:** Required

**Request Body:**
```json
{
  "vote_type": "helpful"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Vote recorded successfully",
  "data": {
    "review_id": "uuid",
    "helpful_votes": 10,
    "not_helpful_votes": 2
  }
}
```

### Review Comments

**GET** `/reviews/{id}/comments/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "count": 5,
    "results": [
      {
        "id": "uuid",
        "user": {
          "id": "uuid",
          "username": "user123"
        },
        "comment_text": "Great review!",
        "created_at": "2024-01-01T00:00:00Z"
      }
    ]
  }
}
```

**POST** `/reviews/{id}/comments/`

**Authentication:** Required

**Request Body:**
```json
{
  "comment_text": "Great review!"
}
```

**Response:** `201 Created`

### Review Images

**GET** `/reviews/{id}/images/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "count": 3,
    "results": [
      {
        "id": "uuid",
        "image": "review_images/image.jpg",
        "caption": "School building",
        "order": 1
      }
    ]
  }
}
```

**POST** `/reviews/{id}/images/`

**Authentication:** Required

**Request:** `multipart/form-data`
- `image` - Image file
- `caption` - Image caption (optional)
- `order` - Display order (optional)

**Response:** `201 Created`

### Review Highlights (Enhanced)

**GET** `/reviews/highlights/`

**Authentication:** Not Required (AllowAny)

**Query Parameters:**
- `school_id` (optional): Filter by school
- `limit` (optional): Max results (default: 10)

**Response:** `200 OK`
```json
{
  "success": true,
  "count": 10,
  "results": [
    {
      "id": "uuid",
      "school": {
        "id": "uuid",
        "name": "School Name"
      },
      "title": "Review Title",
      "content": "Full review content...",
      "preview": "Preview text...",
      "is_blurred": false,
      "preview_length": 100,
      "overall_rating": 5,
      "reviewer_type": "alumni",
      "subscription_cta": "Subscribe to read full review",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ],
  "user_subscription_status": {
    "has_subscription": false,
    "tier": null,
    "can_unlock": true
  }
}
```

**New Fields:**
- `is_blurred`: Boolean indicating if content is blurred for non-subscribers
- `preview`: Truncated content preview
- `preview_length`: Number of characters in preview
- `subscription_cta`: Call-to-action message for non-subscribers
- `user_subscription_status`: Current user's subscription information

### Unlock Review

**POST** `/reviews/unlock/`

**Authentication:** Not required

**Request Body:**
```json
{
  "review_id": "uuid"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Review unlocked",
  "data": {
    "review": {
      "id": "uuid",
      "title": "Review Title",
      "content": "Full review content..."
    }
  }
}
```

### Admin Reply to Review

**POST** `/reviews/{id}/admin-reply/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "reply_text": "Admin response to review"
}
```

**Response:** `200 OK`

### Reassign Review

**POST** `/reviews/reassign/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "review_id": "uuid",
  "new_school_id": "uuid"
}
```

**Response:** `200 OK`

### Merge Reviews

**POST** `/reviews/merge/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "source_review_ids": ["uuid1", "uuid2"],
  "target_review_id": "uuid3"
}
```

**Response:** `200 OK`

### Get Pending Reviews Over SLA

**GET** `/reviews/pending-over-sla/`

**Authentication:** Required (Admin)

**Response:** `200 OK`
```json
{
  "count": 5,
  "results": [
    {
      "id": "uuid",
      "title": "Review Title",
      "status": "pending",
      "created_at": "2024-01-01T00:00:00Z",
      "days_pending": 8
    }
  ]
}
```

### Get Review Form Schema

**GET** `/reviews/form-schema/`

**Authentication:** Not required

**Query Parameters:**
- `form_type` - Form type (short, long)

**Response:** `200 OK`
```json
{
  "form_type": "short",
  "questions": [
    {
      "id": "uuid",
      "type": "text",
      "label": "Review Title",
      "required": true,
      "min_length": 5,
      "max_length": 200
    },
    {
      "id": "uuid",
      "type": "textarea",
      "label": "Review Content",
      "required": true,
      "min_length": 50
    },
    {
      "id": "uuid",
      "type": "rating",
      "label": "Overall Rating",
      "required": true,
      "min_value": 1,
      "max_value": 5
    }
  ]
}
```

### Question Sets

**GET** `/reviews/question-sets/`

**Authentication:** Required (Admin for write, public for read)

**Query Parameters:**
- `form_type` - Filter by form type (`short`, `long`)
- `entity_type` - Filter by entity type (`school`, `person`)
- `is_active` - Filter by active status
- `is_default` - Filter by default status

**POST** `/reviews/question-sets/`

**Authentication:** Required (Admin)

**GET** `/reviews/question-sets/{id}/`

**Authentication:** Required (Admin for write, public for read)

**PATCH** `/reviews/question-sets/{id}/`

**Authentication:** Required (Admin)

**DELETE** `/reviews/question-sets/{id}/`

**Authentication:** Required (Admin)

**GET** `/reviews/question-sets/form-schema/`

**Authentication:** Not required

**Query Parameters:**
- `form_type` (optional) - Form type: `short` or `long` (default: `short`)
- `entity_type` (optional) - Entity type: `school` or `person` (default: `school`)

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Question schema retrieved successfully",
  "data": {
    "id": "uuid",
    "name": "Short Form - School Reviews",
    "form_type": "short",
    "entity_type": "school",
    "questions": [
      {
        "id": "uuid",
        "question_key": "title",
        "label": "Review Title",
        "field_type": "text",
        "is_required": true,
        "order": 1
      }
    ]
  }
}
```

**GET** `/reviews/question-sets/get-by-form-type/`

**Authentication:** Not required

**Query Parameters:**
- `form_type` (optional) - Form type: `short` or `long` (default: `short`)
- `entity_type` (optional) - Entity type: `school` or `person` (default: `school`)

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "name": "Short Form - School Reviews",
    "form_type": "short",
    "entity_type": "school",
    "questions": [...]
  }
}
```

**POST** `/reviews/question-sets/{id}/set-default/`

**Authentication:** Required (Admin)

**Description:** Set this question set as the default for its form_type/entity_type combination. This will unset other defaults for the same combination.

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Question set \"Short Form - School Reviews\" is now the default"
}
```

**POST** `/reviews/question-sets/{id}/deactivate/`

**Authentication:** Required (Admin)

**Description:** Deactivate a question set (sets `is_active=False`).

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Question set \"Short Form - School Reviews\" has been deactivated"
}
```

### Questions

**GET** `/reviews/questions/`

**Authentication:** Required (Admin)

**POST** `/reviews/questions/`

**Authentication:** Required (Admin)

**GET** `/reviews/questions/{id}/`

**Authentication:** Required (Admin)

**PATCH** `/reviews/questions/{id}/`

**Authentication:** Required (Admin)

**DELETE** `/reviews/questions/{id}/`

**Authentication:** Required (Admin)

### Reviewer Types

**GET** `/reviews/reviewer-types/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "count": 3,
  "results": [
    {
      "id": "uuid",
      "name": "alumni",
      "display_name": "Alumni",
      "description": "Former student"
    },
    {
      "id": "uuid",
      "name": "parent",
      "display_name": "Parent",
      "description": "Parent of current or former student"
    },
    {
      "id": "uuid",
      "name": "educator",
      "display_name": "Educator",
      "description": "Current or former staff member"
    }
  ]
}
```

### School Review Replies

**GET** `/reviews/school-replies/`

**Authentication:** Required

**POST** `/reviews/school-replies/`

**Authentication:** Required (School Owner)

**Request Body:**
```json
{
  "review": "uuid",
  "reply_text": "Thank you for your review. We appreciate your feedback."
}
```

**Response:** `201 Created`

**GET** `/reviews/school-replies/{id}/`

**Authentication:** Required

**PATCH** `/reviews/school-replies/{id}/`

**Authentication:** Required (School Owner)

**POST** `/reviews/school-replies/{id}/approve/`

**Authentication:** Required (Admin)

**POST** `/reviews/school-replies/{id}/reject/`

**Authentication:** Required (Admin)

**POST** `/reviews/school-replies/{id}/moderate/`

**Authentication:** Required (Admin)

### Review Gating

**GET** `/reviews/gating/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "can_submit_review": true,
  "subscription_required": false,
  "upgrade_message": null
}
```

**GET** `/reviews/gating/feature/{feature}/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "feature": "long_form_review",
  "allowed": true,
  "subscription_required": false
}
```

**GET** `/reviews/gating/upgrade-cta/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "message": "Upgrade to Premium to unlock long-form reviews",
  "cta_text": "Upgrade Now",
  "cta_url": "/pricing"
}
```

**GET** `/reviews/gating/usage-stats/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "reviews_submitted": 3,
  "reviews_limit": 5,
  "remaining_reviews": 2
}
```

---

## Subscriptions

### List Subscription Tiers

**GET** `/subscriptions/tiers/` or `/subscriptions/plans/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "count": 3,
  "results": [
    {
      "id": "uuid",
      "name": "free",
      "display_name": "Free",
      "price_monthly": 0,
      "price_yearly": 0,
      "currency": "USD",
      "features": [
        "5 short-form reviews per month",
        "Basic school search"
      ]
    },
    {
      "id": "uuid",
      "name": "premium",
      "display_name": "Premium",
      "price_monthly": 29.99,
      "price_yearly": 299.99,
      "currency": "USD",
      "features": [
        "Unlimited reviews",
        "Long-form reviews",
        "Advanced search",
        "School analytics"
      ]
    }
  ]
}
```

### Get Subscription Tier

**GET** `/subscriptions/tiers/{id}/`

**Authentication:** Not required

### List Subscriptions

**GET** `/subscriptions/subscriptions/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "count": 1,
  "results": [
    {
      "id": "uuid",
      "user": "uuid",
      "tier": {
        "id": "uuid",
        "name": "premium",
        "display_name": "Premium"
      },
      "status": "active",
      "billing_cycle": "monthly",
      "current_period_start": "2024-01-01T00:00:00Z",
      "current_period_end": "2024-02-01T00:00:00Z",
      "stripe_subscription_id": "sub_xxx"
    }
  ]
}
```

### Create Subscription

**POST** `/subscriptions/subscriptions/`

**Authentication:** Required

**Request Body:**
```json
{
  "tier": "uuid",
  "billing_cycle": "monthly",
  "payment_method_id": "pm_xxx"
}
```

**Response:** `201 Created`

### Get Subscription

**GET** `/subscriptions/subscriptions/{id}/`

**Authentication:** Required

### Get Current Subscription

**GET** `/subscriptions/subscriptions/current/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "tier": {
      "name": "premium",
      "display_name": "Premium"
    },
    "status": "active",
    "billing_cycle": "monthly"
  }
}
```

### Cancel Subscription

**POST** `/subscriptions/subscriptions/{id}/cancel/`

**Authentication:** Required (Owner)

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Subscription canceled successfully"
}
```

### Reprocess Subscription

**POST** `/subscriptions/subscriptions/{id}/reprocess/`

**Authentication:** Required (Admin)

**Response:** `200 OK`

### Update Subscription

**PATCH** `/subscriptions/subscriptions/{id}/`

**Authentication:** Required (Owner or Admin)

**Request Body:**
```json
{
  "tier": "uuid",
  "billing_cycle": "yearly"
}
```

**Response:** `200 OK`

### Cancel Subscription

**DELETE** `/subscriptions/subscriptions/{id}/`

**Authentication:** Required (Owner)

**Response:** `204 No Content`

### Checkout

**POST** `/subscriptions/checkout/`

**Authentication:** Required

**Request Body:**
```json
{
  "tier": "uuid",
  "billing_cycle": "monthly",
  "success_url": "https://app.scoovapro.com/success",
  "cancel_url": "https://app.scoovapro.com/cancel"
}
```

**Response:** `200 OK`
```json
{
  "checkout_session_id": "cs_xxx",
  "checkout_url": "https://checkout.stripe.com/..."
}
```

### Google Pay

**POST** `/subscriptions/google-pay/`

**Authentication:** Required

**Request Body:**
```json
{
  "tier": "uuid",
  "billing_cycle": "monthly",
  "payment_data": {}
}
```

**Response:** `200 OK`

### Apple Pay

**POST** `/subscriptions/apple-pay/`

**Authentication:** Required

**Request Body:**
```json
{
  "tier": "uuid",
  "billing_cycle": "monthly",
  "payment_data": {}
}
```

**Response:** `200 OK`

### Stripe Webhook

**POST** `/subscriptions/webhook/`

**Authentication:** Not required (Stripe signature verification)

**Request:** Stripe webhook event

**Response:** `200 OK`

### Sync Subscription

**POST** `/subscriptions/sync/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "user_id": "uuid",
  "stripe_subscription_id": "sub_xxx"
}
```

**Response:** `200 OK`

### Payments

**GET** `/subscriptions/payments/`

**Authentication:** Required

**GET** `/subscriptions/payments/{id}/`

**Authentication:** Required

### Webhook Events

**GET** `/subscriptions/webhooks/`

**Authentication:** Required (Admin)

**GET** `/subscriptions/webhooks/{id}/`

**Authentication:** Required (Admin)

---

## People

### List People

**GET** `/people/`

**Authentication:** Not required (Public)

**Query Parameters:**
- `search` - Search by name, bio, position, school name
- `position` - Filter by position (principal, admissions_director, etc.)
- `school` - Filter by school ID
- `ordering` - Order by (name, created_at)
- `page` - Page number
- `page_size` - Items per page

**Response:** `200 OK`
```json
{
  "count": 50,
  "next": "http://api/v1/people/?page=2",
  "previous": null,
  "results": [
    {
      "id": "uuid",
      "name": "Dr. Sarah Chen",
      "position": "admissions_director",
      "position_other": null,
      "bio": "10+ years helping international families...",
      "image": "people_images/image.jpg",
      "school": {
        "id": "uuid",
        "name": "International School"
      },
      "is_active": true,
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Get Person

**GET** `/people/{id}/`

**Authentication:** Not required (Public)

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "name": "Dr. Sarah Chen",
  "position": "admissions_director",
  "bio": "Full bio...",
  "image": "people_images/image.jpg",
  "school": {
    "id": "uuid",
    "name": "International School"
  },
  "is_active": true,
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Create Person

**POST** `/people/`

**Authentication:** Required

**Request Body:**
```json
{
  "name": "Dr. Sarah Chen",
  "position": "admissions_director",
  "position_other": null,
  "bio": "10+ years helping international families...",
  "school": "uuid",
  "image": "image_file"
}
```

**Response:** `201 Created`

### Update Person

**PATCH** `/people/{id}/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "bio": "Updated bio..."
}
```

**Response:** `200 OK`

### Delete Person

**DELETE** `/people/{id}/`

**Authentication:** Required (Admin)

**Response:** `204 No Content`

### Bulk Import People

**POST** `/people/bulk-import/`

**Authentication:** Required (School Owner or Admin)

**Request:** `multipart/form-data`
- `csv_file` - CSV file with people data
- `school_id` - School ID (optional)

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Import completed: 10 successful, 2 failed",
  "data": {
    "successful_count": 10,
    "failed_count": 2,
    "error_log": []
  }
}
```

### Bulk Export People

**GET** `/people/bulk-export/`

**Authentication:** Required (School Owner or Admin)

**Query Parameters:**
- `school_id` - Filter by school ID
- `position` - Filter by position
- `is_active` - Filter by active status
- `format` - Export format (csv, json)

**Response:** `200 OK` (CSV or JSON file)

### Get Person Audit Log

**GET** `/people/{id}/audit-log/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "count": 5,
  "results": [
    {
      "action": "created",
      "user": "uuid",
      "timestamp": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Get Filter Options

**GET** `/people/filter-options/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "positions": ["principal", "admissions_director"],
  "schools": [
    {
      "id": "uuid",
      "name": "School Name"
    }
  ]
}
```

### Get Person Reviews

**GET** `/people/{id}/reviews/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "count": 5,
  "results": [
    {
      "id": "uuid",
      "review": {
        "id": "uuid",
        "title": "Great Educator"
      },
      "rating": 5,
      "comment": "Very helpful"
    }
  ]
}
```

### Contact Person

**POST** `/people/{id}/contact/`

**Authentication:** Required

**Request Body:**
```json
{
  "message": "I would like to contact you",
  "subject": "Inquiry"
}
```

**Response:** `200 OK`

### Follow Person

**POST** `/people/follows/`

**Authentication:** Required

**Request Body:**
```json
{
  "person": "uuid"
}
```

**Response:** `201 Created`

### Unfollow Person

**DELETE** `/people/follows/{id}/`

**Authentication:** Required

**Response:** `204 No Content`

### Get Person Reviews

**GET** `/people/reviews/`

**Authentication:** Not required (Public)

**Query Parameters:**
- `person` - Filter by person ID
- `page` - Page number

**Response:** `200 OK`
```json
{
  "count": 10,
  "results": [
    {
      "id": "uuid",
      "person": {
        "id": "uuid",
        "name": "Dr. Sarah Chen"
      },
      "review": {
        "id": "uuid",
        "title": "Great Admissions Director"
      },
      "rating": 5,
      "comment": "Very helpful and responsive",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

## Analytics

### Get Analytics

**GET** `/analytics/`

**Authentication:** Required (Admin)

**Query Parameters:**
- `start_date` - Start date (YYYY-MM-DD)
- `end_date` - End date (YYYY-MM-DD)
- `metric` - Metric type (schools, reviews, users, subscriptions)

**Response:** `200 OK`
```json
{
  "total_schools": 150,
  "total_reviews": 1250,
  "total_users": 500,
  "active_subscriptions": 200,
  "reviews_by_month": [
    {
      "month": "2024-01",
      "count": 45
    }
  ],
  "schools_by_country": [
    {
      "country": "Singapore",
      "count": 25
    }
  ]
}
```

### Get Dashboard Analytics

**GET** `/analytics/dashboard/`

**Authentication:** Required (Premium or Admin)

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "total_users": 500,
    "total_schools": 150,
    "total_reviews": 1250,
    "recent_activity": []
  }
}
```

### Get Advanced Dashboard

**GET** `/analytics/advanced/`

**Authentication:** Required (Institution Tier or Admin)

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "total_users": 500,
    "advanced_metrics": {
      "trend_analysis": {},
      "weighted_scores": {},
      "engagement_metrics": {}
    }
  },
  "is_advanced": true
}
```

### Export Analytics

**POST** `/analytics/export/`

**Authentication:** Required

**Request Body:**
```json
{
  "format": "csv",
  "start_date": "2024-01-01",
  "end_date": "2024-01-31"
}
```

**Response:** `200 OK`
```json
{
  "job_id": "uuid",
  "status": "processing",
  "message": "Export job created"
}
```

### Get Export Status

**GET** `/analytics/export/{job_id}/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "job_id": "uuid",
  "status": "completed",
  "download_url": "https://api.scoovapro.com/exports/file.csv"
}
```

### Enhanced Analytics

Enhanced analytics endpoints are available under `/analytics/enhanced/`:

- **Weighted Scores**: `/analytics/enhanced/weighted-scores/`
- **Subscription Analytics**: `/analytics/enhanced/subscription-analytics/`
- **User Interactions**: `/analytics/enhanced/user-interactions/`
- **Review Trends**: `/analytics/enhanced/review-trends/`
- **Analytics Dashboards**: `/analytics/enhanced/dashboards/`

**GET** `/analytics/enhanced/`

**Authentication:** Required (Admin)

**Response:** `200 OK`
```json
{
  "dashboard": {
    "overview": {...},
    "trends": {...},
    "insights": [...]
  }
}
```

### Track Analytics Events (Mobile)

**POST** `/analytics/events/`

**Authentication:** Optional (supports anonymous tracking with device_id)

**Request Body:**
```json
{
  "device_id": "unique_device_id",
  "platform": "ios",
  "app_version": "1.0.0",
  "events": [
    {
      "event_type": "screen_view",
      "screen_name": "SchoolDetail",
      "screen_class": "SchoolDetailScreen",
      "timestamp": "2024-01-01T12:00:00Z",
      "properties": {
        "school_id": "uuid",
        "school_name": "International School"
      }
    },
    {
      "event_type": "user_interaction",
      "interaction_type": "tap",
      "element": "follow_button",
      "screen": "SchoolDetail",
      "timestamp": "2024-01-01T12:00:05Z",
      "properties": {
        "school_id": "uuid"
      }
    },
    {
      "event_type": "review_submitted",
      "timestamp": "2024-01-01T12:10:00Z",
      "properties": {
        "school_id": "uuid",
        "review_type": "long",
        "reviewer_type": "parent"
      }
    }
  ]
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "events_received": 3,
  "events_processed": 3,
  "events_failed": 0,
  "session_id": "session_uuid",
  "errors": null
}
```

**Supported Event Types:**
- `screen_view` - Screen navigation
- `user_interaction` - Button taps, swipes, etc.
- `review_submitted` - Review submission
- `review_viewed` - Review viewed
- `school_viewed` - School profile viewed
- `person_viewed` - Person profile viewed
- `subscription_started` - Subscription initiated
- `subscription_completed` - Subscription completed
- `search_performed` - Search query
- `filter_applied` - Filter usage
- `deep_link_opened` - Deep link usage
- `push_notification_received` - Push notification received
- `push_notification_opened` - Push notification opened

**Notes:**
- Supports batch events (up to 100 events per request)
- If authenticated, events are linked to user account
- If not authenticated, `device_id` is required for anonymous tracking
- All events in a batch share the same `session_id`
- Timestamps can be provided by client or auto-generated by server

### Get Analytics Events

**GET** `/analytics/events/`

**Authentication:** Required

**Query Parameters:**
- `event_type` (optional) - Filter by event type (e.g., `screen_view`, `user_interaction`)
- `start_date` (optional) - Start date (YYYY-MM-DD)
- `end_date` (optional) - End date (YYYY-MM-DD)
- `page` (optional) - Page number (default: 1)
- `page_size` (optional) - Results per page (default: 50, max: 100)

**Response:** `200 OK`
```json
{
  "count": 150,
  "next": "http://api/v1/analytics/events/?page=2",
  "previous": null,
  "results": [
    {
      "id": "uuid",
      "event_type": "screen_view",
      "screen_name": "SchoolDetail",
      "screen_class": "SchoolDetailScreen",
      "interaction_type": null,
      "element": null,
      "screen": null,
      "properties": {
        "school_id": "uuid",
        "school_name": "International School"
      },
      "timestamp": "2024-01-01T12:00:00Z",
      "created_at": "2024-01-01T12:00:01Z",
      "platform": "ios",
      "app_version": "1.0.0",
      "session_id": "session_uuid"
    }
  ]
}
```

**Notes:**
- Returns only events for the authenticated user
- Results are ordered by timestamp (most recent first)
- Supports pagination with configurable page size
- Date filters use the event timestamp (client-provided time)

---

## Notifications

### List Notification Templates

**GET** `/notifications/templates/`

**Authentication:** Required (Admin)

**POST** `/notifications/templates/`

**Authentication:** Required (Admin)

**GET** `/notifications/templates/{id}/`

**Authentication:** Required (Admin)

**PATCH** `/notifications/templates/{id}/`

**Authentication:** Required (Admin)

**DELETE** `/notifications/templates/{id}/`

**Authentication:** Required (Admin)

### Email Notifications

**GET** `/notifications/emails/`

**Authentication:** Required

**POST** `/notifications/emails/`

**Authentication:** Required (Admin)

**GET** `/notifications/emails/{id}/`

**Authentication:** Required

### Push Notifications

**GET** `/notifications/push/`

**Authentication:** Required

**POST** `/notifications/push/`

**Authentication:** Required (Admin)

**GET** `/notifications/push/{id}/`

**Authentication:** Required

### SMS Notifications

**GET** `/notifications/sms/`

**Authentication:** Required

**POST** `/notifications/sms/`

**Authentication:** Required (Admin)

**GET** `/notifications/sms/{id}/`

**Authentication:** Required

### Notification Preferences

**GET** `/notifications/preferences/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "email_enabled": true,
  "push_enabled": true,
  "sms_enabled": false,
  "preferences": {
    "review_approved": true,
    "review_rejected": true,
    "school_claimed": true
  }
}
```

**GET** `/notifications/my-preferences/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "email_enabled": true,
  "push_enabled": true,
  "preferences": {}
}
```

**POST** `/notifications/preferences/`

**Authentication:** Required

**Request Body:**
```json
{
  "email_enabled": true,
  "push_enabled": true,
  "preferences": {
    "review_approved": true
  }
}
```

**Response:** `201 Created`

**PATCH** `/notifications/preferences/{id}/`

**Authentication:** Required

### Send Email

**POST** `/notifications/send/email/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "to": "user@example.com",
  "subject": "Notification Subject",
  "template": "template_name",
  "context": {}
}
```

**Response:** `200 OK`

### Send Push

**POST** `/notifications/send/push/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "user": "uuid",
  "title": "Push Title",
  "body": "Push message",
  "data": {}
}
```

**Response:** `200 OK`

### Send SMS

**POST** `/notifications/send/sms/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "to": "+1234567890",
  "message": "SMS message"
}
```

**Response:** `200 OK`

### Bulk Notification

**POST** `/notifications/send/bulk/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "users": ["uuid1", "uuid2"],
  "type": "email",
  "template": "template_name",
  "context": {}
}
```

**Response:** `200 OK`

### Push Device Registration

**POST** `/notifications/devices/`

**Authentication:** Required (Bearer Token)

**Request Body:**
```json
{
  "device_token": "fcm_token_or_apns_token",
  "platform": "ios" | "android",
  "device_id": "unique_device_identifier",
  "app_version": "1.0.0",
  "os_version": "iOS 17.0" | "Android 14",
  "device_model": "iPhone 15 Pro" | "Samsung Galaxy S24",
  "push_enabled": true
}
```

**Response:** `201 Created` (new device) or `200 OK` (updated device)
```json
{
  "id": "uuid",
  "device_token": "fcm_token_or_apns_token",
  "platform": "ios",
  "device_id": "unique_device_identifier",
  "app_version": "1.0.0",
  "os_version": "iOS 17.0",
  "device_model": "iPhone 15 Pro",
  "push_enabled": true,
  "registered_at": "2024-01-01T00:00:00Z",
  "last_active": "2024-01-01T00:00:00Z"
}
```

**Alternative Endpoint:** `POST /notifications/devices/register/` (same functionality)

**GET** `/notifications/devices/`

**Authentication:** Required (Bearer Token)

**Query Parameters:**
- `page` (optional): Page number (default: 1)
- `page_size` (optional): Results per page (default: 20, max: 100)

**Response:** `200 OK`
```json
{
  "count": 2,
  "next": null,
  "previous": null,
  "results": [
    {
      "id": "uuid",
      "device_token": "fcm_token",
      "platform": "android",
      "device_id": "device_id_1",
      "app_version": "1.0.0",
      "os_version": "Android 14",
      "device_model": "Samsung Galaxy S24",
      "push_enabled": true,
      "registered_at": "2024-01-01T00:00:00Z",
      "last_active": "2024-01-01T00:00:00Z"
    }
  ]
}
```

**PATCH** `/notifications/devices/{device_id}/`

**Authentication:** Required (Bearer Token)

**Request Body:**
```json
{
  "device_token": "new_fcm_token",
  "app_version": "1.0.1",
  "push_enabled": true
}
```

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "device_token": "new_fcm_token",
  "platform": "ios",
  "device_id": "unique_device_identifier",
  "app_version": "1.0.1",
  "os_version": "iOS 17.0",
  "device_model": "iPhone 15 Pro",
  "push_enabled": true,
  "registered_at": "2024-01-01T00:00:00Z",
  "last_active": "2024-01-01T12:00:00Z"
}
```

**Alternative Endpoint:** `PATCH /notifications/devices/{device_id}/update/` (same functionality)

**DELETE** `/notifications/devices/{device_id}/unregister/`

**Authentication:** Required (Bearer Token)

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Device unregistered successfully"
}
```

---

## Surveys

### List Surveys

**GET** `/surveys/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "count": 10,
  "results": [
    {
      "id": "uuid",
      "title": "School Satisfaction Survey",
      "description": "Survey description",
      "status": "active",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Get Survey

**GET** `/surveys/{id}/`

**Authentication:** Required

### Create Survey

**POST** `/surveys/`

**Authentication:** Required (Admin)

**Request Body:**
```json
{
  "title": "New Survey",
  "description": "Survey description",
  "status": "draft"
}
```

**Response:** `201 Created`

### Update Survey

**PATCH** `/surveys/{id}/`

**Authentication:** Required (Admin)

### Delete Survey

**DELETE** `/surveys/{id}/`

**Authentication:** Required (Admin)

### Survey Questions

**GET** `/surveys/questions/`

**Authentication:** Required

**POST** `/surveys/questions/`

**Authentication:** Required (Admin)

**GET** `/surveys/questions/{id}/`

**Authentication:** Required

**PATCH** `/surveys/questions/{id}/`

**Authentication:** Required (Admin)

**DELETE** `/surveys/questions/{id}/`

**Authentication:** Required (Admin)

### Submit Survey Response

**POST** `/surveys/{id}/submit-response/`

**Authentication:** Not required (Public for anonymous surveys)

**Request Body:**
```json
{
  "answers": [
    {
      "question": "uuid",
      "answer": "Response text"
    }
  ],
  "invitation_token": "token" // Optional
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "message": "Response submitted successfully",
  "data": {
    "id": "uuid",
    "survey": "uuid"
  }
}
```

### Upload Email List

**POST** `/surveys/{id}/upload-emails/`

**Authentication:** Required (Survey Owner)

**Request:** `multipart/form-data`
- `csv_file` - CSV file with email addresses

**Response:** `200 OK`

### Send Survey Invitations

**POST** `/surveys/{id}/send-invitations/`

**Authentication:** Required (Survey Owner)

**Request Body:**
```json
{
  "email_list": ["email1@example.com", "email2@example.com"],
  "subject": "Survey Invitation",
  "message": "Please complete this survey"
}
```

**Response:** `200 OK`

### Get Survey Analytics

**GET** `/surveys/{id}/analytics/`

**Authentication:** Required (Survey Owner)

**Response:** `200 OK`
```json
{
  "total_responses": 50,
  "completion_rate": 0.75,
  "average_time": 300,
  "response_breakdown": {}
}
```

### Validate Invitation Token

**GET** `/surveys/{id}/invitation/{token}/validate/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "valid": true,
  "survey": {
    "id": "uuid",
    "title": "Survey Title"
  }
}
```

### Use Invitation Token

**POST** `/surveys/{id}/invitation/{token}/use/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Invitation token used",
  "survey_id": "uuid"
}
```

### Enhanced Surveys

Enhanced survey endpoints are available under `/surveys/enhanced/`:

- **Survey Fields**: `/surveys/enhanced/fields/`
- **Survey Templates**: `/surveys/enhanced/templates/`
- **Email Invitations**: `/surveys/enhanced/invitations/`
- **CSV Uploads**: `/surveys/enhanced/csv-uploads/`
- **Survey Analytics**: `/surveys/enhanced/analytics/`
- **Survey Distributions**: `/surveys/enhanced/distributions/`
- **Email Event Webhook**: `/surveys/enhanced/webhooks/email-events/`

**GET** `/surveys/enhanced/`

**Authentication:** Required

---

## Admin

### Dashboard Stats

**GET** `/admin/dashboard-stats/`

**Authentication:** Required (Admin)

**Response:** `200 OK`
```json
{
  "total_schools": 150,
  "total_reviews": 1250,
  "total_users": 500,
  "active_subscriptions": 200,
  "pending_reviews": 25,
  "pending_claims": 5
}
```

### Export Dashboard Stats (CSV)

**GET** `/admin/dashboard-stats/export/csv/`

**Authentication:** Required (Admin)

**Response:** `200 OK` (CSV file)

### Export Dashboard Stats (PDF)

**GET** `/admin/dashboard-stats/export/pdf/`

**Authentication:** Required (Admin)

**Response:** `200 OK` (PDF file)

### Webhook Status

**GET** `/admin/webhook-status/`

**Authentication:** Required (Admin)

**Response:** `200 OK`
```json
{
  "stripe_webhooks": {
    "status": "active",
    "last_event": "2024-01-01T00:00:00Z"
  }
}
```

### Audit Logs

**GET** `/admin/audit-logs/`

**Authentication:** Required (Admin)

**POST** `/admin/audit-logs/`

**Authentication:** Required (Admin)

**GET** `/admin/audit-logs/{id}/`

**Authentication:** Required (Admin)

**PATCH** `/admin/audit-logs/{id}/`

**Authentication:** Required (Admin)

**DELETE** `/admin/audit-logs/{id}/`

**Authentication:** Required (Admin)

### Admin Settings

**GET** `/admin/settings/`

**Authentication:** Required (Admin)

**POST** `/admin/settings/`

**Authentication:** Required (Admin)

**GET** `/admin/settings/{id}/`

**Authentication:** Required (Admin)

**PATCH** `/admin/settings/{id}/`

**Authentication:** Required (Admin)

**DELETE** `/admin/settings/{id}/`

**Authentication:** Required (Admin)

---

## Files

### Get Image Upload Guidelines

**GET** `/files/upload-guidelines/`

**Authentication:** Not required

**Query Parameters:**
- `type` (optional) - Image type: `school`, `profile`, `review`, `person` (default: `school`)

**Response:** `200 OK`
```json
{
  "max_file_size_mb": 10,
  "max_file_size_bytes": 10485760,
  "supported_formats": ["jpg", "jpeg", "png", "webp"],
  "recommended_dimensions": {
    "width": 1920,
    "height": 1080,
    "aspect_ratio": "16:9",
    "min_width": 800,
    "min_height": 600
  },
  "compression": {
    "enabled": true,
    "default_quality": 85,
    "auto_resize": true,
    "max_dimension": 1920
  },
  "thumbnail": {
    "enabled": true,
    "width": 400,
    "height": 300,
    "quality": 75
  },
  "optimization_tips": [
    "Use JPEG for photos, PNG for graphics",
    "Recommended resolution: 1920x1080",
    "File size should be under 2MB for best performance"
  ]
}
```

**Type-Specific Guidelines:**
- `school` - 1920x1080 (16:9), max 10MB
- `profile` - 800x800 (1:1), max 5MB
- `review` - 1920x1080 (16:9), max 5MB
- `person` - 800x800 (1:1), max 5MB

**Example Requests:**
```bash
GET /api/v1/files/upload-guidelines/?type=school
GET /api/v1/files/upload-guidelines/?type=profile
```

### Upload File

**POST** `/files/upload/`

**Authentication:** Required

**Request:** `multipart/form-data`
- `file` - File to upload (images: JPEG, PNG, WebP, max 10MB)

**Response:** `201 Created`
```json
{
  "file_id": "uuid",
  "filename": "image.jpg",
  "url": "https://api.scoovapro.com/media/uploads/2024/01/01/image.jpg",
  "path": "uploads/2024/01/01/image.jpg",
  "size": 1024000,
  "content_type": "image/jpeg",
  "uploaded_at": "2024-01-01T00:00:00Z"
}
```

---

## Dashboard Metrics

### Get Dashboard Metrics

**GET** `/dashboard/metrics/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "total_schools": 150,
  "total_reviews": 1250,
  "total_users": 500,
  "active_schools": 145,
  "pending_reviews": 25,
  "verified_schools": 120,
  "average_rating": 4.2,
  "recent_activity": [
    {
      "type": "new_school",
      "count": 5,
      "period": "last_7_days"
    }
  ]
}
```

---

## Error Responses

All endpoints return standardized error responses:

### 400 Bad Request
```json
{
  "error": "Validation failed",
  "details": {
    "field_name": ["Error message"]
  }
}
```

### 401 Unauthorized
```json
{
  "error": "Authentication required",
  "message": "You must be logged in to access this resource"
}
```

### 403 Forbidden
```json
{
  "error": "Permission denied",
  "message": "You do not have permission to perform this action"
}
```

### 404 Not Found
```json
{
  "error": "Resource not found",
  "message": "The requested resource does not exist"
}
```

### 500 Internal Server Error
```json
{
  "error": "Internal server error",
  "message": "An unexpected error occurred"
}
```

---

## Rate Limiting

Some endpoints have rate limiting:
- **School Creation**: 5 schools per user per day
- **Review Submission**: Based on subscription tier
- **File Uploads**: 20 uploads per hour

Rate limit headers:
```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1640995200
```

---

## Pagination

List endpoints support pagination:

**Query Parameters:**
- `page` - Page number (default: 1)
- `page_size` - Items per page (default: 20, max: 100)

**Response Format:**
```json
{
  "count": 100,
  "next": "http://api/v1/resource/?page=3",
  "previous": "http://api/v1/resource/?page=1",
  "results": [...]
}
```

---

## Filtering and Search

Most list endpoints support filtering and search:

**Query Parameters:**
- `search` - Full-text search
- `ordering` - Order by field (prefix with `-` for descending)
- Field-specific filters (e.g., `country`, `status`, `rating`)

**Example:**
```
GET /api/v1/schools/?search=singapore&country=Singapore&ordering=-created_at
```

---

## Versioning

Current API version: **v1**

Base path: `/api/v1/`

Future versions will be available at `/api/v2/`, etc.

---

## Support

For API support, contact:
- **Email:** api-support@scoovapro.com
- **Documentation:** https://docs.scoovapro.com
- **Status Page:** https://status.scoovapro.com

---

**Last Updated:** 2025-01-02  
**API Version:** 1.0

