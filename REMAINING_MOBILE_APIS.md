# Remaining Mobile App APIs - Updated Analysis

**Date:** 2025-01-XX  
**API Collection Version:** 1.2  
**Status:** 4 Critical APIs Still Missing

---

## Executive Summary

After reviewing the updated API collection (v1.2), **4 critical mobile-specific API endpoints** are still missing. Several important features have been added (App Configuration, Review Highlights, People Following), but core mobile functionality gaps remain.

---

## ✅ What's Been Added (Good Progress!)

1. ✅ **App Configuration** (`/app-config/`) - Includes:
   - Feature flags
   - Firebase config
   - App versioning (current, min supported, force update)
   - Stripe publishable keys
   - Brand colors & typography
   - Platform-specific configs

2. ✅ **Review Highlights** (`/reviews/highlights/`) - For non-subscribers

3. ✅ **People Following** (`/people/follows/`) - Follow/unfollow people

4. ✅ **Review Unlock** (`/reviews/unlock/`) - Unlock one review for free users

---

## ❌ Still Missing - Critical APIs

### 1. Push Notification Device Registration ⚠️ **CRITICAL**

**Status:** ❌ **MISSING**

**Issue:** No endpoint to register FCM/APNS device tokens. Without this, push notifications cannot be delivered to mobile devices.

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
  "os_version": "iOS 17.0" | "Android 14",
  "device_model": "iPhone 15 Pro" | "Samsung Galaxy S24",
  "push_enabled": true
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "device_token": "fcm_token_or_apns_token",
  "platform": "ios",
  "device_id": "unique_device_identifier",
  "registered_at": "2024-01-01T00:00:00Z",
  "last_active": "2024-01-01T00:00:00Z"
}
```

#### Update Device Token
**PATCH** `/notifications/devices/{device_id}/`

**Authentication:** Required

**Request Body:**
```json
{
  "device_token": "new_token",
  "app_version": "1.0.1",
  "push_enabled": true
}
```

**Response:** `200 OK`

#### Unregister Device Token
**DELETE** `/notifications/devices/{device_id}/unregister/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Device unregistered successfully"
}
```

#### Get User Devices
**GET** `/notifications/devices/`

**Authentication:** Required

**Response:** `200 OK`
```json
{
  "count": 2,
  "results": [
    {
      "id": "uuid",
      "platform": "ios",
      "device_id": "unique_device_identifier",
      "app_version": "1.0.0",
      "last_active": "2024-01-01T00:00:00Z",
      "push_enabled": true
    }
  ]
}
```

---

### 2. Anonymous Review Submission ⚠️ **CRITICAL**

**Status:** ❌ **MISSING**

**Issue:** Current `/reviews/` endpoint requires authentication, but SRS explicitly states reviews can be submitted anonymously without login.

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
  "captcha_token": "recaptcha_token",  // Optional: for spam prevention
  "device_id": "unique_device_id"  // Optional: for rate limiting
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "status": "pending",
  "message": "Review submitted successfully. It will be published after moderation (typically within 2 days).",
  "unlock_review_eligible": true,  // If free user, can unlock one review
  "school": {
    "id": "uuid",
    "name": "School Name"
  },
  "created_at": "2024-01-01T00:00:00Z"
}
```

**Note:** 
- If school name is provided instead of UUID, system should auto-create school profile
- Review should be marked as anonymous (no user linkage)
- Should include rate limiting to prevent spam

---

### 3. Location-Based Search ("Closest to Me") ⚠️ **CRITICAL**

**Status:** ❌ **MISSING**

**Issue:** Schools list endpoint doesn't support location-based distance calculation and sorting. The SRS requires "Closest to Me" filter functionality.

**Required Endpoints:**

#### Get Nearby Schools
**GET** `/schools/nearby/`

**Authentication:** Not required

**Query Parameters:**
- `latitude` - User's latitude (required)
- `longitude` - User's longitude (required)
- `radius` - Search radius in kilometers (default: 50, max: 500)
- `limit` - Maximum results (default: 20, max: 100)
- `country` - Filter by country (optional)
- `city` - Filter by city (optional)
- `curriculum` - Filter by curriculum (optional)

**Response:** `200 OK`
```json
{
  "count": 15,
  "user_location": {
    "latitude": 1.3521,
    "longitude": 103.8198
  },
  "results": [
    {
      "id": "uuid",
      "name": "International School of Singapore",
      "city": "Singapore",
      "country": "Singapore",
      "latitude": 1.3521,
      "longitude": 103.8198,
      "distance_km": 2.5,
      "distance_miles": 1.55,
      "overall_rating": 4.5,
      "total_reviews": 45,
      "is_verified": true
    }
  ]
}
```

#### Enhanced Schools List with Location
**GET** `/schools/` (Enhanced)

**New Query Parameters:**
- `latitude` - User's latitude (optional, enables distance calculation)
- `longitude` - User's longitude (optional, enables distance calculation)
- `radius` - Search radius in kilometers (optional, used with lat/long)
- `sort_by_distance` - Sort results by distance (true/false, requires lat/long)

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
      "distance_km": 2.5,  // NEW: Only included if lat/long provided
      "distance_miles": 1.55  // NEW: Only included if lat/long provided
    }
  ]
}
```

---

### 4. Deep Linking Support ⚠️ **IMPORTANT**

**Status:** ❌ **MISSING**

**Issue:** No endpoints to handle deep links for surveys, reviews, schools, etc. Mobile apps need to validate and process deep links.

**Required Endpoints:**

#### Validate Deep Link
**GET** `/app/deep-link/validate/`

**Authentication:** Not required

**Query Parameters:**
- `link` - Deep link URL (e.g., "scoova://survey/abc123" or "https://app.scoovapro.com/survey/abc123")

**Response:** `200 OK`
```json
{
  "valid": true,
  "type": "survey" | "review" | "school" | "person" | "claim" | "auth",
  "resource_id": "uuid",
  "redirect_path": "/surveys/{id}",
  "requires_auth": false,
  "expires_at": "2024-01-15T00:00:00Z",  // If applicable
  "metadata": {
    "token": "survey_token",  // For surveys
    "action": "complete_survey"
  }
}
```

**Error Response:** `400 Bad Request`
```json
{
  "valid": false,
  "error": "Invalid deep link format",
  "message": "The provided link is not a valid Scoova deep link"
}
```

#### Process Deep Link
**POST** `/app/deep-link/process/`

**Authentication:** Not required (may require auth based on link type)

**Request Body:**
```json
{
  "link": "scoova://survey/abc123",
  "device_id": "unique_device_id",
  "platform": "ios" | "android",
  "app_version": "1.0.0"
}
```

**Response:** `200 OK`
```json
{
  "type": "survey",
  "resource": {
    "id": "uuid",
    "title": "Survey Title",
    "status": "active"
  },
  "action": "open_survey",
  "data": {
    "invitation_token": "token",
    "survey_url": "/surveys/{id}?token={token}"
  },
  "redirect_url": "scoova://survey/{id}?token={token}"
}
```

---

## Summary of Remaining Gaps

| Priority | API Category | Endpoints Missing | Status |
|----------|-------------|-------------------|--------|
| 🔴 **CRITICAL** | Push Notification Devices | 4 endpoints | **MUST HAVE** |
| 🔴 **CRITICAL** | Anonymous Reviews | 1 endpoint | **MUST HAVE** |
| 🔴 **CRITICAL** | Location Services | 2 endpoints | **MUST HAVE** |
| 🟡 **IMPORTANT** | Deep Linking | 2 endpoints | **SHOULD HAVE** |

**Total:** 9 new endpoints still needed

---

## Additional Recommendations

### 1. Enhanced Review Highlights Response

The current `/reviews/highlights/` endpoint should include subscription status:

**Enhanced Response:**
```json
{
  "success": true,
  "data": {
    "school_id": "uuid",
    "highlights": [
      {
        "id": "uuid",
        "title": "Review Title",
        "excerpt": "Review excerpt...",
        "overall_rating": 5,
        "is_blurred": true,  // NEW: For non-subscribers
        "preview_length": 100  // NEW: Characters shown
      }
    ],
    "total_reviews": 45,
    "requires_subscription": true,  // NEW
    "subscription_cta": {  // NEW
      "message": "Subscribe to unlock full reviews",
      "url": "/subscriptions"
    }
  }
}
```

### 2. Schools List Enhancement

Add distance calculation when location is provided:

**Enhanced Query Parameters:**
```bash
GET /api/v1/schools/?latitude=1.3521&longitude=103.8198&sort_by_distance=true
```

### 3. OAuth Mobile Enhancement

Enhance OAuth callback to support mobile deep links:

**Enhanced Request:**
```json
{
  "provider": "google" | "apple",
  "code": "oauth_code",
  "state": "state_parameter",
  "platform": "ios" | "android",  // NEW
  "redirect_uri": "scoova://auth/callback",  // NEW
  "device_id": "unique_device_id"  // NEW
}
```

**Enhanced Response:**
```json
{
  "user": {...},
  "tokens": {...},
  "redirect_url": "scoova://auth/success",  // NEW
  "is_new_user": false  // NEW
}
```

### 4. Survey Deep Link Enhancement

Enhance survey invitation validation to return mobile deep links:

**Enhanced Response:**
```json
{
  "valid": true,
  "survey": {...},
  "deep_link": "scoova://survey/{id}?token={token}",  // NEW
  "web_url": "https://app.scoovapro.com/surveys/{id}?token={token}",  // NEW
  "expires_at": "2024-01-15T00:00:00Z",  // NEW
  "already_completed": false  // NEW
}
```

---

## Implementation Priority

### Phase 1 (MVP - Critical) - **URGENT**
1. ⚠️ Push Notification Device Registration (4 endpoints)
2. ⚠️ Anonymous Review Submission (1 endpoint)
3. ⚠️ Location-Based Nearby Schools (2 endpoints)

**Total: 7 endpoints - MUST be implemented before mobile app launch**

### Phase 2 (Important) - **SHOULD HAVE**
4. ⚠️ Deep Linking Support (2 endpoints)

**Total: 2 endpoints - Important for user experience**

---

## Impact Assessment

### Without Push Notification Device Registration:
- ❌ Push notifications **will not work**
- ❌ Users won't receive updates about followed schools/people
- ❌ Critical feature from SRS is non-functional

### Without Anonymous Review Submission:
- ❌ Core SRS requirement violated
- ❌ Users must create account to submit reviews
- ❌ Reduces review submission rate significantly

### Without Location-Based Search:
- ❌ "Closest to Me" filter cannot be implemented
- ❌ Users cannot find nearby schools efficiently
- ❌ Core feature from SRS missing

### Without Deep Linking:
- ❌ Survey links won't open in mobile app
- ❌ Poor user experience for email invitations
- ❌ Reduced survey completion rates

---

## Next Steps

1. **URGENT:** Implement Phase 1 endpoints (7 endpoints) - **Before mobile app development starts**
2. **IMPORTANT:** Implement Phase 2 endpoints (2 endpoints) - **Before MVP launch**
3. **NICE TO HAVE:** Implement enhancements to existing endpoints

---

**Document Status:** Ready for Backend Team Review  
**Last Updated:** 2025-01-XX

