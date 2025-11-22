# Missing Mobile App APIs - Analysis Report

**Date:** 2025-01-XX  
**API Collection Version:** 1.1  
**Status:** Critical Gaps Identified

---

## Executive Summary

After deep review of the API collection against the SRS and feature specification, **12 critical mobile-specific API endpoints** are missing that are essential for Flutter mobile app functionality. Additionally, **5 enhancements** to existing endpoints are recommended.

---

## Critical Missing APIs

### 1. Push Notification Device Registration ⚠️ **CRITICAL**

**Issue:** No endpoint to register FCM/APNS device tokens for push notifications.

**Required Endpoints:**

#### Register Device Token
**POST** `/notifications/devices/register/`

**Authentication:** Required

**Request Body:**
```json
{
  "device_token": "fcm_token_or_apns_token",
  "platform": "ios" | "android",
  "device_id": "unique_device_identifier",
  "app_version": "1.0.0",
  "os_version": "iOS 17.0" | "Android 14"
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "device_token": "fcm_token_or_apns_token",
  "platform": "ios",
  "registered_at": "2024-01-01T00:00:00Z"
}
```

#### Unregister Device Token
**DELETE** `/notifications/devices/{device_id}/unregister/`

**Authentication:** Required

**Response:** `200 OK`

#### Update Device Token
**PATCH** `/notifications/devices/{device_id}/`

**Authentication:** Required

**Request Body:**
```json
{
  "device_token": "new_token",
  "app_version": "1.0.1"
}
```

**Response:** `200 OK`

---

### 2. Location-Based Search ("Closest to Me") ⚠️ **CRITICAL**

**Issue:** Schools list endpoint doesn't support location-based distance sorting.

**Required Enhancement:**

#### Enhanced Schools List with Location
**GET** `/schools/` (Enhanced)

**New Query Parameters:**
- `latitude` - User's latitude (required for distance calculation)
- `longitude` - User's longitude (required for distance calculation)
- `radius` - Search radius in kilometers (default: 50)
- `sort_by_distance` - Sort results by distance (true/false)

**Response Enhancement:**
```json
{
  "count": 150,
  "results": [
    {
      "id": "uuid",
      "name": "International School",
      "latitude": 1.3521,
      "longitude": 103.8198,
      "distance_km": 2.5,  // NEW: Distance from user
      "distance_miles": 1.55  // NEW: Distance in miles
    }
  ]
}
```

**New Endpoint:**

#### Get Nearby Schools
**GET** `/schools/nearby/`

**Authentication:** Not required

**Query Parameters:**
- `latitude` - User's latitude (required)
- `longitude` - User's longitude (required)
- `radius` - Search radius in kilometers (default: 50)
- `limit` - Maximum results (default: 20)

**Response:** `200 OK`
```json
{
  "count": 15,
  "results": [
    {
      "id": "uuid",
      "name": "School Name",
      "distance_km": 2.5,
      "latitude": 1.3521,
      "longitude": 103.8198
    }
  ]
}
```

---

### 3. Anonymous Review Submission ⚠️ **CRITICAL**

**Issue:** Current `/reviews/` endpoint requires authentication, but SRS specifies reviews can be submitted anonymously.

**Required Endpoint:**

#### Submit Anonymous Review
**POST** `/reviews/anonymous/`

**Authentication:** Not required

**Request Body:**
```json
{
  "school": "uuid" | "school_name_string",  // Can be UUID or new school name
  "title": "Review Title",
  "content": "Review content...",
  "overall_rating": 5,
  "reviewer_type": "parent" | "alumni" | "educator",
  "review_form": "short" | "long",
  "academics_rating": 5,  // For long form
  "facilities_rating": 4,
  "staff_rating": 5,
  "value_rating": 4,
  "pros": "Pros text",
  "cons": "Cons text",
  "detailed_text": "Detailed review",
  "would_recommend": true,
  "attendance_years": "2020-2024",
  "captcha_token": "recaptcha_token"  // Optional: for spam prevention
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "status": "pending",
  "message": "Review submitted successfully. It will be published after moderation.",
  "unlock_review_eligible": true  // If free user, can unlock one review
}
```

**Note:** If school name is provided instead of UUID, system should auto-create school profile.

---

### 4. Review Highlights for Non-Subscribers ⚠️ **CRITICAL**

**Issue:** No endpoint to fetch review highlights (blurred/preview) for non-subscribers.

**Required Endpoint:**

#### Get Review Highlights
**GET** `/reviews/highlights/`

**Authentication:** Not required

**Query Parameters:**
- `school_id` - School ID (required)
- `limit` - Number of highlights (default: 3, max: 10)

**Response:** `200 OK`
```json
{
  "school_id": "uuid",
  "highlights": [
    {
      "id": "uuid",
      "title": "Great School Experience",
      "excerpt": "This is a great school with excellent...",  // Truncated
      "overall_rating": 5,
      "reviewer_type": "parent",
      "is_blurred": true,  // For non-subscribers
      "preview_length": 100  // Characters shown
    }
  ],
  "total_reviews": 45,
  "requires_subscription": true,
  "subscription_cta": {
    "message": "Subscribe to unlock full reviews",
    "url": "/subscriptions"
  }
}
```

---

### 5. App Version & Update Check ⚠️ **IMPORTANT**

**Issue:** No endpoint to check app version compatibility and force updates.

**Required Endpoint:**

#### Check App Version
**GET** `/app/version/`

**Authentication:** Not required

**Query Parameters:**
- `platform` - "ios" | "android" (required)
- `current_version` - Current app version (e.g., "1.0.0")

**Response:** `200 OK`
```json
{
  "current_version": "1.0.0",
  "latest_version": "1.0.1",
  "minimum_version": "1.0.0",
  "update_required": false,
  "update_available": true,
  "force_update": false,
  "update_message": "New features and bug fixes",
  "update_url": {
    "ios": "https://apps.apple.com/app/scoova/id123456",
    "android": "https://play.google.com/store/apps/details?id=com.scoova.app"
  },
  "changelog": "Bug fixes and performance improvements"
}
```

---

### 6. Deep Linking Support ⚠️ **IMPORTANT**

**Issue:** No endpoints to handle deep links for surveys, reviews, schools, etc.

**Required Endpoints:**

#### Validate Deep Link
**GET** `/app/deep-link/validate/`

**Authentication:** Not required

**Query Parameters:**
- `link` - Deep link URL (e.g., "scoova://survey/abc123")

**Response:** `200 OK`
```json
{
  "valid": true,
  "type": "survey" | "review" | "school" | "person" | "claim",
  "resource_id": "uuid",
  "redirect_url": "/surveys/{id}",
  "requires_auth": false
}
```

#### Process Deep Link
**POST** `/app/deep-link/process/`

**Authentication:** Not required (may require auth based on link type)

**Request Body:**
```json
{
  "link": "scoova://survey/abc123",
  "device_id": "unique_device_id"
}
```

**Response:** `200 OK`
```json
{
  "type": "survey",
  "resource": {
    "id": "uuid",
    "title": "Survey Title"
  },
  "action": "open_survey",
  "data": {}
}
```

---

### 7. Following/Favorites Management for People ⚠️ **IMPORTANT**

**Issue:** People endpoints don't have follow/unfollow functionality like schools.

**Required Endpoints:**

#### Follow Person
**POST** `/people/{id}/follow/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Person followed successfully",
  "following": {
    "id": "uuid",
    "person": {
      "id": "uuid",
      "name": "Dr. Sarah Chen"
    },
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

#### Unfollow Person
**DELETE** `/people/{id}/follow/`

**Authentication:** Required

**Response:** `200 OK`

#### Get Followed People
**GET** `/people/following/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "count": 5,
  "results": [
    {
      "id": "uuid",
      "person": {
        "id": "uuid",
        "name": "Dr. Sarah Chen",
        "position": "Principal"
      },
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

### 8. App Configuration & Feature Flags ⚠️ **IMPORTANT**

**Issue:** No endpoint to fetch app configuration, feature flags, and settings.

**Required Endpoint:**

#### Get App Configuration
**GET** `/app/config/`

**Authentication:** Not required

**Query Parameters:**
- `platform` - "ios" | "android" (optional)

**Response:** `200 OK`
```json
{
  "app_name": "Scoova",
  "api_version": "1.0",
  "features": {
    "anonymous_reviews": true,
    "push_notifications": true,
    "location_services": true,
    "google_pay": true,
    "apple_pay": true,
    "surveys": true,
    "analytics": true
  },
  "settings": {
    "min_review_length": 50,
    "max_review_length": 5000,
    "max_image_size_mb": 10,
    "supported_image_formats": ["jpg", "jpeg", "png", "webp"],
    "review_moderation_sla_days": 2,
    "max_school_images": 20
  },
  "stripe": {
    "publishable_key": "pk_test_...",
    "google_pay_enabled": true,
    "apple_pay_enabled": true
  },
  "social": {
    "google_client_id": "client_id",
    "apple_client_id": "client_id"
  },
  "urls": {
    "privacy_policy": "https://scoovapro.com/privacy",
    "terms_of_service": "https://scoovapro.com/terms",
    "support": "https://support.scoovapro.com"
  }
}
```

---

### 9. Image Upload Optimization ⚠️ **RECOMMENDED**

**Issue:** No guidance on image compression/optimization for mobile uploads.

**Required Enhancement:**

#### Upload School Image (Enhanced)
**POST** `/schools/{id}/upload-image/` (Enhanced)

**Request:** `multipart/form-data`
- `image` - Image file
- `caption` - Image caption (optional)
- `order` - Display order (optional)
- `compress` - Auto-compress image (true/false, default: true)
- `max_width` - Max width in pixels (optional)
- `max_height` - Max height in pixels (optional)
- `quality` - JPEG quality 1-100 (default: 85)

**Response Enhancement:**
```json
{
  "id": "uuid",
  "image": "school_images/image.jpg",
  "thumbnail": "school_images/image_thumb.jpg",  // NEW: Thumbnail URL
  "original_size": 2048000,  // NEW: Original file size
  "compressed_size": 512000,  // NEW: Compressed file size
  "compression_ratio": 0.25,  // NEW: Compression ratio
  "width": 1920,  // NEW: Image dimensions
  "height": 1080,
  "uploaded_at": "2024-01-01T00:00:00Z"
}
```

**New Endpoint:**

#### Get Image Upload Guidelines
**GET** `/files/upload-guidelines/`

**Authentication:** Not required

**Response:** `200 OK`
```json
{
  "max_file_size_mb": 10,
  "max_file_size_bytes": 10485760,
  "supported_formats": ["jpg", "jpeg", "png", "webp"],
  "recommended_dimensions": {
    "school_images": {
      "width": 1920,
      "height": 1080,
      "aspect_ratio": "16:9"
    },
    "profile_images": {
      "width": 800,
      "height": 800,
      "aspect_ratio": "1:1"
    }
  },
  "compression": {
    "enabled": true,
    "default_quality": 85,
    "auto_resize": true
  }
}
```

---

### 10. Offline Sync Support ⚠️ **RECOMMENDED**

**Issue:** No endpoints to support offline data sync for mobile apps.

**Required Endpoints:**

#### Get Sync Status
**GET** `/app/sync/status/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "last_sync": "2024-01-01T00:00:00Z",
  "pending_changes": 0,
  "sync_required": false
}
```

#### Sync Data
**POST** `/app/sync/`

**Authentication:** Required

**Request Body:**
```json
{
  "last_sync": "2024-01-01T00:00:00Z",
  "device_id": "unique_device_id",
  "changes": [
    {
      "type": "review",
      "action": "create",
      "data": {}
    }
  ]
}
```

**Response:** `200 OK`
```json
{
  "synced": true,
  "conflicts": [],
  "server_changes": []
}
```

---

### 11. OAuth Mobile-Specific Handling ⚠️ **ENHANCEMENT**

**Issue:** OAuth callback endpoint needs mobile-specific redirect handling.

**Required Enhancement:**

#### OAuth Callback (Enhanced)
**POST** `/auth/oauth/callback/` (Enhanced)

**Request Body Enhancement:**
```json
{
  "provider": "google" | "apple",
  "code": "oauth_code",
  "state": "state_parameter",
  "platform": "ios" | "android",  // NEW
  "redirect_uri": "scoova://auth/callback",  // NEW: Mobile deep link
  "device_id": "unique_device_id"  // NEW
}
```

**Response Enhancement:**
```json
{
  "user": {
    "id": "uuid",
    "email": "user@example.com"
  },
  "tokens": {
    "access": "eyJ0eXAiOiJKV1QiLCJhbGc...",
    "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc..."
  },
  "redirect_url": "scoova://auth/success",  // NEW: Deep link for mobile
  "is_new_user": false  // NEW
}
```

---

### 12. Survey Deep Link Handling ⚠️ **ENHANCEMENT**

**Issue:** Survey invitation links need better mobile app handling.

**Required Enhancement:**

#### Validate Survey Invitation Token (Enhanced)
**GET** `/surveys/{id}/invitation/{token}/validate/` (Enhanced)

**New Query Parameters:**
- `platform` - "ios" | "android" | "web"
- `app_version` - App version (optional)

**Response Enhancement:**
```json
{
  "valid": true,
  "survey": {
    "id": "uuid",
    "title": "Survey Title",
    "status": "active"
  },
  "deep_link": "scoova://survey/{id}?token={token}",  // NEW
  "web_url": "https://app.scoovapro.com/surveys/{id}?token={token}",  // NEW
  "expires_at": "2024-01-15T00:00:00Z",  // NEW
  "already_completed": false  // NEW
}
```

---

## Summary of Missing APIs

| Priority | API Category | Endpoints Missing | Status |
|----------|-------------|-------------------|--------|
| 🔴 **CRITICAL** | Push Notifications | 3 endpoints | **MUST HAVE** |
| 🔴 **CRITICAL** | Location Services | 2 endpoints | **MUST HAVE** |
| 🔴 **CRITICAL** | Anonymous Reviews | 1 endpoint | **MUST HAVE** |
| 🔴 **CRITICAL** | Review Highlights | 1 endpoint | **MUST HAVE** |
| 🟡 **IMPORTANT** | App Version Check | 1 endpoint | **SHOULD HAVE** |
| 🟡 **IMPORTANT** | Deep Linking | 2 endpoints | **SHOULD HAVE** |
| 🟡 **IMPORTANT** | People Following | 3 endpoints | **SHOULD HAVE** |
| 🟡 **IMPORTANT** | App Configuration | 1 endpoint | **SHOULD HAVE** |
| 🟢 **RECOMMENDED** | Image Optimization | 2 endpoints | **NICE TO HAVE** |
| 🟢 **RECOMMENDED** | Offline Sync | 2 endpoints | **NICE TO HAVE** |
| 🔵 **ENHANCEMENT** | OAuth Mobile | Enhanced | **ENHANCEMENT** |
| 🔵 **ENHANCEMENT** | Survey Deep Links | Enhanced | **ENHANCEMENT** |

**Total:** 18 new endpoints + 4 enhanced endpoints = **22 API additions needed**

---

## Implementation Priority

### Phase 1 (MVP - Critical)
1. ✅ Push Notification Device Registration
2. ✅ Location-Based Search ("Closest to Me")
3. ✅ Anonymous Review Submission
4. ✅ Review Highlights for Non-Subscribers

### Phase 2 (Important Features)
5. ✅ App Version Check
6. ✅ Deep Linking Support
7. ✅ People Following
8. ✅ App Configuration

### Phase 3 (Enhancements)
9. ✅ Image Upload Optimization
10. ✅ Offline Sync Support
11. ✅ OAuth Mobile Enhancements
12. ✅ Survey Deep Link Enhancements

---

## Additional Recommendations

### 1. Rate Limiting for Mobile
- Consider separate rate limits for mobile vs web
- Document rate limits in API responses

### 2. Error Handling
- Mobile-specific error codes
- Retry mechanisms for network failures
- Offline error messages

### 3. Caching Headers
- Add proper cache headers for static content
- ETag support for efficient data sync

### 4. Batch Operations
- Batch follow/unfollow operations
- Batch image uploads
- Batch review submissions (if applicable)

### 5. Analytics Events
- Track mobile app usage
- Screen view events
- User interaction events

---

## Next Steps

1. **Review and prioritize** missing APIs with backend team
2. **Create API specifications** for each missing endpoint
3. **Update API documentation** with mobile-specific examples
4. **Implement Phase 1 APIs** before mobile app development starts
5. **Test mobile integration** with new endpoints

---

**Document Status:** Ready for Review  
**Last Updated:** 2025-01-XX

