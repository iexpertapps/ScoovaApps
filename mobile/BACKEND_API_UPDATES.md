# Backend API Updates Required for Mobile App

This document outlines the backend API endpoints that need to be implemented or updated based on `REMAINING_MOBILE_APIS.md`.

## Critical APIs (Must Have)

### 1. Push Notification Device Registration

**Endpoints:**
- `POST /notifications/devices/register/` - Register device token
- `PATCH /notifications/devices/{device_id}/` - Update device token
- `DELETE /notifications/devices/{device_id}/unregister/` - Unregister device
- `GET /notifications/devices/` - List user devices

**Status:** ❌ Missing - Must be implemented before mobile app launch

### 2. Anonymous Review Submission

**Endpoint:**
- `POST /reviews/anonymous/` - Submit review without authentication

**Status:** ❌ Missing - Core SRS requirement

**Requirements:**
- No authentication required
- Rate limiting (5 reviews/hour per device/IP)
- Auto-create school if name provided instead of UUID
- Mark review as anonymous (no user linkage)

### 3. Location-Based Search

**Endpoints:**
- `GET /schools/nearby/` - Get nearby schools with distance
- `GET /schools/` - Enhanced with location parameters

**Status:** ❌ Missing - Required for "Closest to Me" feature

**Requirements:**
- Accept `latitude` and `longitude` query parameters
- Calculate distance using PostGIS
- Return `distance_km` and `distance_miles` in response
- Support `sort_by_distance` parameter

### 4. Deep Linking

**Endpoints:**
- `GET /app/deep-link/validate/` - Validate deep link
- `POST /app/deep-link/process/` - Process deep link

**Status:** ❌ Missing - Important for user experience

**Requirements:**
- Support deep link types: survey, review, school, person, claim, auth
- Return navigation target and metadata
- Handle expiration and validation errors

## Implementation Priority

1. **Phase 1 (MVP - Critical):**
   - Push Notification Device Registration (4 endpoints)
   - Anonymous Review Submission (1 endpoint)
   - Location-Based Nearby Schools (2 endpoints)
   
   **Total: 7 endpoints - MUST be implemented before mobile app launch**

2. **Phase 2 (Important):**
   - Deep Linking Support (2 endpoints)
   
   **Total: 2 endpoints - Important for user experience**

## API Specifications

See `REMAINING_MOBILE_APIS.md` for detailed API specifications including:
- Request/response formats
- Authentication requirements
- Validation rules
- Error responses

## Testing

All endpoints should be tested with:
- Unit tests
- Integration tests
- Mobile app integration tests

## Notes

- All endpoints must comply with GDPR requirements
- Data must be stored in UK region
- Rate limiting must be implemented for anonymous endpoints
- Location calculations must use PostGIS for accuracy

