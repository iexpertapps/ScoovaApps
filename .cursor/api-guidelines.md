# API Development Guidelines

## Base URL
- Production: `https://api.scoovapro.com/api/v1`
- Development: `http://localhost:8000/api/v1`

## Authentication
- JWT tokens in Authorization header: `Authorization: Bearer <access_token>`
- Refresh tokens for token renewal
- OAuth endpoints support device registration

## Response Formats

### Success Response
```json
{
  "success": true,
  "message": "Operation successful",
  "data": {...}
}
```

### Error Response
```json
{
  "error": "Error type",
  "message": "Human-readable error message",
  "details": {...}
}
```

### Pagination
```json
{
  "count": 100,
  "next": "http://api/v1/resource/?page=2",
  "previous": null,
  "results": [...]
}
```

## Rate Limiting
- Anonymous review submission: 5 reviews/hour per device/IP
- App config: 100 requests/hour per IP
- Rate limit headers:
  - `X-RateLimit-Limit`
  - `X-RateLimit-Remaining`
  - `X-RateLimit-Reset`

## Device Registration
When implementing authentication endpoints, support device registration:
- `device_token`: FCM/APNS token
- `platform`: "ios" | "android"
- `device_id`: Unique device identifier
- `app_version`, `os_version`, `device_model`
- `push_enabled`: Boolean

## Review Endpoints

### Anonymous Review
- `POST /reviews/anonymous/` - No auth required
- Accepts `school_id` or `school_name`
- Auto-creates school if needed
- Returns `unlock_eligible` flag

### Review Highlights
- `GET /reviews/highlights/` - Public endpoint
- Returns subscription-gated content
- Includes `is_blurred`, `preview`, `subscription_cta` fields

## Location-Based Search
- `GET /schools/nearby/` - Requires latitude/longitude
- Returns `distance_km` and `distance_formatted`
- Supports radius and limit parameters

## Deep Linking
- `GET /app/deep-link/validate/` - Validate deep links
- `POST /app/deep-link/process/` - Process deep links
- Supports: survey, review, school, person, claim, auth

## File Uploads
- Max size: 10MB
- Supported formats: JPEG, PNG, WebP
- Use `multipart/form-data`
- Upload progress should be shown

## Error Codes
- `400` - Bad Request (validation errors)
- `401` - Unauthorized (authentication required)
- `403` - Forbidden (permission denied)
- `404` - Not Found
- `429` - Too Many Requests (rate limited)
- `500` - Internal Server Error

