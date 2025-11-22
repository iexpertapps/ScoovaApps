# Backend Architecture for Scoova Mobile Platform

**Version:** 1.0  
**Date:** 2025-01-15  
**Status:** Ready for Implementation

## Executive Summary

This document outlines a clean, maintainable backend architecture for the Scoova mobile platform—a review platform for international schools. The architecture emphasizes RESTful API design, GDPR-compliant UK data residency, anonymous review submission with rate limiting, push notification device management, location-based search with geo-indexing, and deep linking support. All data must be stored in UK-based infrastructure with encryption-at-rest, and the system must handle high-volume anonymous submissions while maintaining content quality through automated moderation workflows.

---

## 1. System Architecture Overview

```mermaid
graph TB
    Client[Mobile Apps] --> Gateway[API Gateway]
    Gateway --> Auth[Auth Service]
    Gateway --> Reviews[Reviews Service]
    Gateway --> Schools[Schools Service]
    Gateway --> Notifications[Notifications Service]
    Gateway --> Surveys[Surveys Service]
    Gateway --> Subscriptions[Subscriptions Service]
    
    Reviews --> DB[(PostgreSQL<br/>UK Region)]
    Schools --> DB
    Notifications --> DB
    Surveys --> DB
    Subscriptions --> DB
    
    Reviews --> Redis[(Redis Cache<br/>UK Region)]
    Schools --> Redis
    Notifications --> Redis
    
    Notifications --> Worker[Background Workers]
    Surveys --> Worker
    Reviews --> Worker
    
    Worker --> Email[Email Service]
    Worker --> Push[FCM/APNS]
    
    Schools --> CDN[CDN<br/>Static Assets]
    Reviews --> CDN
```

**Core Components:**
- **API Gateway**: Request routing, rate limiting, authentication middleware
- **Auth Service**: JWT/OAuth (Google/Apple), device registration
- **Reviews Service**: Anonymous submissions, moderation queue, highlights
- **Schools Service**: CRUD, location search (PostGIS), auto-create
- **Notifications Service**: Device management, push dispatch
- **Surveys Service**: Custom surveys, CSV upload, email invites
- **Subscriptions Service**: Stripe integration, tier management
- **Background Workers**: Async jobs (email, push, moderation notifications)
- **PostgreSQL**: Primary database with PostGIS extension for geo-queries
- **Redis**: Caching, rate limiting, session storage

---

## 2. API Design & Contracts

### 2.1 Conventions

**URI Patterns:**
- Base: `https://api.scoovapro.com/api/v1`
- Resource-based: `/schools/{id}/`, `/reviews/{id}/`
- Actions: `/reviews/{id}/moderate/`, `/schools/{id}/claim/`
- Collections: `/schools/`, `/reviews/` (with pagination)

**HTTP Verbs:**
- `GET`: Read operations
- `POST`: Create operations
- `PATCH`: Partial updates
- `DELETE`: Delete operations

**Versioning:**
- URL-based: `/api/v1/`, `/api/v2/`
- Header: `Accept: application/vnd.scoova.v1+json`

**Pagination:**
```json
{
  "count": 150,
  "next": "https://api.scoovapro.com/api/v1/schools/?page=3",
  "previous": "https://api.scoovapro.com/api/v1/schools/?page=1",
  "results": [...]
}
```

**Filtering:**
- Query params: `?country=Singapore&curriculum=IB&limit=20`
- Sorting: `?ordering=-created_at,distance_km`

**Standard Response Schema:**
```json
{
  "success": true,
  "message": "Operation successful",
  "data": {...},
  "errors": null
}
```

**Error Format:**
```json
{
  "error": "Validation failed",
  "message": "Invalid input",
  "details": {
    "field": ["Error message"]
  },
  "code": "VALIDATION_ERROR"
}
```

**Rate Limiting Headers:**
```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1640995200
Retry-After: 3600
```

### 2.2 Notification Devices Endpoints

**POST** `/notifications/devices/`
```json
// Request
{
  "device_token": "fcm_token_or_apns_token",
  "platform": "ios" | "android",
  "device_id": "unique_device_identifier",
  "app_version": "1.0.0",
  "os_version": "iOS 17.0",
  "device_model": "iPhone 15 Pro",
  "push_enabled": true
}

// Response: 201 Created
{
  "id": "uuid",
  "device_token": "fcm_token",
  "platform": "ios",
  "device_id": "unique_device_identifier",
  "registered_at": "2024-01-01T00:00:00Z",
  "last_active": "2024-01-01T00:00:00Z"
}
```

**PATCH** `/notifications/devices/{device_id}/`
```json
// Request
{
  "device_token": "new_token",
  "push_enabled": false
}
```

**DELETE** `/notifications/devices/{device_id}/unregister/`
```json
// Response: 200 OK
{
  "success": true,
  "message": "Device unregistered successfully"
}
```

**GET** `/notifications/devices/`
- Returns paginated list of user's devices
- Query: `?page=1&page_size=20`

### 2.3 Anonymous Reviews Endpoint

**POST** `/reviews/anonymous/`

**Request:**
```json
{
  "school_id": "uuid",
  "school_name": "New School Name",
  "title": "Great school experience",
  "content": "Detailed review content...",
  "overall_rating": 5,
  "reviewer_type": "alumni" | "parent" | "educator",
  "device_id": "unique_device_identifier",
  "review_form": "short" | "long",
  "academics_rating": 5,
  "facilities_rating": 4,
  "staff_rating": 5,
  "value_rating": 4,
  "pros": "Great facilities",
  "cons": "Expensive tuition",
  "would_recommend": true,
  "attendance_years": "2020-2024"
}
```

**Validation Rules:**
- `reviewer_type`: Required, enum validation
- `review_form`: Required, "long" not allowed for people reviews
- `overall_rating`: Required, 1-5 integer
- `device_id`: Optional, used for rate limiting
- `school_name`: Auto-creates school if `school_id` not provided

**Rate Limiting:**
- 5 reviews/hour per `device_id` or IP
- Returns `429` with `Retry-After: 3600`
- Captcha recommended after 3 submissions/hour

**Response:**
```json
{
  "success": true,
  "message": "Review submitted successfully",
  "data": {
    "id": "uuid",
    "school": {"id": "uuid", "name": "School Name"},
    "status": "pending",
    "is_anonymous": true,
    "unlock_eligible": true,
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

**Auto-Create School Behavior:**
- If `school_name` provided and `school_id` missing/invalid
- Creates blank school profile with `status: "pending_approval"`
- Notifies platform admin via background job
- Links review to new school

### 2.4 Location-Based Endpoints

**GET** `/schools/nearby/`

**Query Parameters:**
- `latitude` (required): -90 to 90
- `longitude` (required): -180 to 180
- `radius` (optional): km, default 50, max 500
- `limit` (optional): default 20, max 100
- `country` (optional): Filter by country
- `city` (optional): Filter by city

**Response:**
```json
{
  "success": true,
  "count": 10,
  "results": [
    {
      "id": "uuid",
      "name": "International School",
      "city": "Singapore",
      "country": "Singapore",
      "latitude": 1.3521,
      "longitude": 103.8198,
      "distance_km": 2.5,
      "distance_formatted": "2.5 km",
      "average_rating": 4.5,
      "reviews_count": 25
    }
  ]
}
```

**Implementation:**
- Use PostGIS `ST_Distance` for accurate calculations
- Index on `(latitude, longitude)` with GIST
- Cache results for 5 minutes (Redis key: `nearby:{lat}:{lng}:{radius}`)

### 2.5 Deep Link Endpoints

**GET** `/app/deep-link/validate/`
```json
// Query: ?link=scoova://survey/abc123?token=xyz

// Response: 200 OK
{
  "valid": true,
  "type": "survey",
  "resource_id": "uuid",
  "token": "invitation_token",
  "redirect_path": "/surveys/uuid?token=invitation_token",
  "requires_auth": true,
  "expires_at": "2024-12-31T23:59:59Z"
}
```

**POST** `/app/deep-link/process/`
```json
// Request
{
  "link": "scoova://survey/abc123?token=xyz",
  "device_id": "device-uuid",
  "platform": "ios",
  "app_version": "1.2.0"
}

// Response: 200 OK
{
  "type": "survey",
  "resource": {
    "id": "uuid",
    "title": "Survey Title",
    "is_active": true
  },
  "action": "open_survey",
  "redirect_url": "scoova://survey/uuid?token=xyz"
}
```

**Token Expiry Handling:**
- Validate `expires_at` on process
- Return `410 Gone` if expired
- Log expired link attempts for analytics

---

## 3. Data Models & Migrations

### 3.1 Core Tables

**devices**
```sql
CREATE TABLE devices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    device_token TEXT NOT NULL,
    platform VARCHAR(10) NOT NULL CHECK (platform IN ('ios', 'android')),
    device_id VARCHAR(255) UNIQUE NOT NULL,
    app_version VARCHAR(20),
    os_version VARCHAR(50),
    device_model VARCHAR(100),
    push_enabled BOOLEAN DEFAULT true,
    registered_at TIMESTAMP DEFAULT NOW(),
    last_active TIMESTAMP DEFAULT NOW(),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_devices_user_id ON devices(user_id);
CREATE INDEX idx_devices_device_id ON devices(device_id);
CREATE INDEX idx_devices_platform ON devices(platform);
```

**anonymous_reviews**
```sql
CREATE TABLE anonymous_reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID REFERENCES schools(id),
    person_id UUID REFERENCES people(id),
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    overall_rating INTEGER CHECK (overall_rating BETWEEN 1 AND 5),
    reviewer_type VARCHAR(20) CHECK (reviewer_type IN ('alumni', 'parent', 'educator')),
    review_form VARCHAR(10) CHECK (review_form IN ('short', 'long')),
    device_id VARCHAR(255),
    ip_address INET,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    is_anonymous BOOLEAN DEFAULT true,
    unlock_eligible BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    moderated_at TIMESTAMP,
    INDEX idx_anonymous_reviews_school ON anonymous_reviews(school_id),
    INDEX idx_anonymous_reviews_status ON anonymous_reviews(status),
    INDEX idx_anonymous_reviews_device ON anonymous_reviews(device_id)
);
```

**deep_links**
```sql
CREATE TABLE deep_links (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    link_type VARCHAR(20) NOT NULL,
    resource_id UUID NOT NULL,
    token VARCHAR(255) UNIQUE,
    expires_at TIMESTAMP,
    metadata JSONB,
    created_at TIMESTAMP DEFAULT NOW(),
    INDEX idx_deep_links_token ON deep_links(token),
    INDEX idx_deep_links_resource ON deep_links(link_type, resource_id)
);
```

### 3.2 Data Residency

**Partitioning:**
- All tables in UK region PostgreSQL instance
- Use `pg_trgm` for text search (UK locale)
- Backup retention: 30 days in UK

**Encryption-at-Rest:**
- PostgreSQL TDE enabled
- S3 buckets encrypted (UK region)
- Redis AUTH enabled

**PII Storage Rules:**
- User emails: Encrypted column
- Device tokens: Encrypted at rest
- IP addresses: Hashed after 30 days
- Anonymous reviews: No PII linkage

---

## 4. Security & Auth

### 4.1 Authentication Flow

**JWT Tokens:**
- Access token: 15 minutes expiry
- Refresh token: 7 days expiry
- Algorithm: HS256
- Claims: `user_id`, `email`, `role`, `scopes`

**OAuth (Google/Apple):**
- Google: OAuth 2.0 with `openid`, `email`, `profile`
- Apple: Sign in with Apple (JWT validation)
- Auto-register device on OAuth login

**Service-to-Service:**
- API keys for dashboard/admin services
- Scope-based: `reviews:moderate`, `schools:manage`

### 4.2 Input Validation

- Schema validation (JSON Schema or Pydantic)
- SQL injection: Parameterized queries only
- XSS: Sanitize user input, escape output
- CSRF: Token validation for state-changing ops

### 4.3 Anti-Spam

**Rate Limiting:**
- Anonymous reviews: 5/hour per device/IP
- Device registration: 10/hour per IP
- Nearby search: 100/hour per IP

**Captcha:**
- reCAPTCHA v3 for anonymous reviews
- Trigger after 3 submissions/hour
- Score threshold: 0.5

**Content Moderation:**
- Pre-filter: Profanity detection (automated)
- Queue: All reviews → `pending` status
- Admin review: Manual approval required

### 4.4 Audit Logs

```sql
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY,
    user_id UUID,
    action VARCHAR(50),
    resource_type VARCHAR(50),
    resource_id UUID,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);
```

---

## 5. Moderation & Workflow

**Review Status Flow:**
```
pending → [admin review] → approved | rejected
```

**Moderation Queue:**
- Endpoint: `GET /admin/reviews/pending/`
- Filters: `?status=pending&reviewer_type=parent`
- SLA: 2 days (not strict, alert after 48h)

**Reassign/Merge:**
- `POST /reviews/{id}/reassign/` → `{"target_school_id": "uuid"}`
- `POST /reviews/{id}/merge/` → `{"target_review_id": "uuid"}`
- Log all reassignments in audit_logs

**Notifications:**
- Admin: Email on new pending review
- School: Push notification on approved review (if school admin subscribed)

---

## 6. Background Jobs & Deliverability

**Email Sending:**
- Queue: Celery/RQ with Redis broker
- Retry: Exponential backoff (3 attempts)
- Idempotency: `idempotency_key` per email
- Templates: Jinja2 with i18n support

**Push Dispatch:**
- Batch: 1000 devices per job
- Retry: 3 attempts with backoff
- Invalid tokens: Auto-unregister after 3 failures
- Platform-specific: FCM for Android, APNS for iOS

**Job Monitoring:**
- Metrics: Queue depth, processing time, failure rate
- Alerts: Queue depth > 10,000, failure rate > 5%

---

## 7. Performance & Scalability

**Caching Strategy:**
- School profiles: 1 hour TTL (Redis)
- Nearby schools: 5 minutes TTL
- Review highlights: 30 minutes TTL
- Cache keys: `school:{id}`, `nearby:{lat}:{lng}:{radius}`

**Geo-Indexing:**
- PostGIS extension enabled
- GIST index on `(latitude, longitude)`
- Query: `ST_DWithin` for radius search

**Pagination:**
- Cursor-based for large datasets
- Default: 20 items, max: 100
- Response includes `next`, `previous`, `count`

**Read Replicas:**
- Primary: Write operations
- Replica: Read-heavy queries (schools list, reviews)
- Connection pooling: PgBouncer

---

## 8. Observability & SLOs

**Metrics (Prometheus):**
- `http_requests_total` (by endpoint, status)
- `http_request_duration_seconds` (p50, p95, p99)
- `review_submissions_total` (by type, status)
- `push_notifications_sent_total` (by platform, status)
- `queue_depth` (by queue name)

**Logging:**
- Format: JSON structured logs
- Fields: `timestamp`, `level`, `service`, `request_id`, `user_id`, `message`
- Retention: 30 days

**Alerting Thresholds:**
- P99 latency > 1s: Warning
- Error rate > 1%: Critical
- Queue depth > 10,000: Warning
- Database connections > 80%: Warning

**SLO Targets:**
- Availability: 99.5% (monthly)
- P99 latency: < 500ms (API endpoints)
- Review moderation: < 48h (95th percentile)

---

## 9. Testing & Contract Safety

**Contract Tests:**
- Provider: OpenAPI/Swagger schema validation
- Consumer: Pact tests for mobile clients
- Version: Semantic versioning (v1, v2)

**E2E Tests:**
- Deep link flow: Validate → Process → Open resource
- Anonymous review: Submit → Moderation → Publish
- Device registration: Register → Update → Unregister

**Load Testing:**
- Nearby queries: 1000 req/s target
- Review ingestion: 500 req/s target
- Tools: k6 or Locust

---

## 10. CI/CD & Release Strategy

**Migration Strategy:**
- Versioned migrations (Flyway/Liquibase)
- Rollback scripts for each migration
- Blue-green deployment for zero downtime

**Feature Flags:**
- LaunchDarkly or in-house solution
- Flags: `anonymous_reviews_enabled`, `deep_linking_enabled`

**Dark Launches:**
- 10% traffic → 50% → 100%
- Monitor error rates, latency

**Rollback Plan:**
- Database: Migration rollback scripts
- API: Route traffic to previous version
- Feature flags: Instant disable

**Canary Release:**
- 5% canary → monitor 15 min → 50% → 100%
- Auto-rollback on error rate spike

---

## 11. Backward Compatibility & Migration Notes

**Adding New Fields:**
- Optional fields only (nullable)
- Default values for existing records
- Versioned responses: `?version=v1` vs `?version=v2`

**Deprecation Policy:**
- Announce: 3 months notice
- Sunset: 6 months after deprecation
- Headers: `Deprecation: true`, `Sunset: 2024-12-31`

**Feature Flags:**
- Gradual rollout for breaking changes
- A/B testing for new endpoints

---

## 12. Checklist for Implementation

### Notification Devices
- [ ] Implement `POST /notifications/devices/` with validation
- [ ] Implement `PATCH /notifications/devices/{id}/`
- [ ] Implement `DELETE /notifications/devices/{id}/unregister/`
- [ ] Implement `GET /notifications/devices/` with pagination
- [ ] Unit tests for device registration logic
- [ ] Integration tests for device CRUD
- [ ] Migration script for `devices` table
- [ ] Sample curl requests in docs

### Anonymous Reviews
- [ ] Implement `POST /reviews/anonymous/` endpoint
- [ ] Rate limiting: 5/hour per device/IP (Redis)
- [ ] Captcha integration (reCAPTCHA v3)
- [ ] Auto-create school logic
- [ ] Validation: Prevent long form for people reviews
- [ ] Unit tests for validation and rate limiting
- [ ] Integration tests for submission flow
- [ ] Migration script for `anonymous_reviews` table
- [ ] Sample curl request

### Location-Based Search
- [ ] Implement `GET /schools/nearby/` with PostGIS
- [ ] GIST index on `(latitude, longitude)`
- [ ] Distance calculation (`distance_km` field)
- [ ] Caching: 5-minute TTL (Redis)
- [ ] Unit tests for geo-queries
- [ ] Integration tests with sample coordinates
- [ ] Migration script for PostGIS extension
- [ ] Sample curl request

### Deep Linking
- [ ] Implement `GET /app/deep-link/validate/`
- [ ] Implement `POST /app/deep-link/process/`
- [ ] Token expiry validation
- [ ] Support: survey, review, school, person, claim, auth
- [ ] Unit tests for link parsing
- [ ] E2E tests for deep link flow
- [ ] Migration script for `deep_links` table
- [ ] Sample curl requests

### General
- [ ] API documentation (OpenAPI/Swagger)
- [ ] Error handling middleware
- [ ] Logging: Structured JSON logs
- [ ] Metrics: Prometheus exporters
- [ ] Health check endpoint: `/health/`
- [ ] Database migrations: Versioned and tested
- [ ] Security: Input validation, SQL injection prevention
- [ ] GDPR: Data encryption, UK residency verified

---

## 13. Appendix

### Example cURL Requests

**Register Device:**
```bash
curl -X POST https://api.scoovapro.com/api/v1/notifications/devices/ \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "device_token": "fcm_token_123",
    "platform": "ios",
    "device_id": "unique_device_id",
    "push_enabled": true
  }'
```

**Submit Anonymous Review:**
```bash
curl -X POST https://api.scoovapro.com/api/v1/reviews/anonymous/ \
  -H "Content-Type: application/json" \
  -d '{
    "school_name": "New International School",
    "title": "Great experience",
    "content": "Excellent teachers and facilities",
    "overall_rating": 5,
    "reviewer_type": "parent",
    "review_form": "short",
    "device_id": "device_123"
  }'
```

**Get Nearby Schools:**
```bash
curl "https://api.scoovapro.com/api/v1/schools/nearby/?latitude=1.3521&longitude=103.8198&radius=25&limit=20"
```

**Validate Deep Link:**
```bash
curl "https://api.scoovapro.com/api/v1/app/deep-link/validate/?link=scoova://survey/abc123?token=xyz"
```

**Process Deep Link:**
```bash
curl -X POST https://api.scoovapro.com/api/v1/app/deep-link/process/ \
  -H "Content-Type: application/json" \
  -d '{
    "link": "scoova://survey/abc123?token=xyz",
    "device_id": "device_123",
    "platform": "ios"
  }'
```

### JSON Schema Examples

**Device Registration:**
```json
{
  "type": "object",
  "required": ["device_token", "platform", "device_id"],
  "properties": {
    "device_token": {"type": "string", "minLength": 1},
    "platform": {"type": "string", "enum": ["ios", "android"]},
    "device_id": {"type": "string", "minLength": 1},
    "push_enabled": {"type": "boolean", "default": true}
  }
}
```

**Anonymous Review:**
```json
{
  "type": "object",
  "required": ["title", "content", "overall_rating", "reviewer_type", "review_form"],
  "properties": {
    "title": {"type": "string", "minLength": 5, "maxLength": 255},
    "content": {"type": "string", "minLength": 50},
    "overall_rating": {"type": "integer", "minimum": 1, "maximum": 5},
    "reviewer_type": {"type": "string", "enum": ["alumni", "parent", "educator"]},
    "review_form": {"type": "string", "enum": ["short", "long"]}
  }
}
```

### Anonymous Review Submission Flow

```mermaid
sequenceDiagram
    participant Mobile
    participant API
    participant RateLimit
    participant DB
    participant Queue
    participant Admin

    Mobile->>API: POST /reviews/anonymous/
    API->>RateLimit: Check device_id/IP limit
    RateLimit-->>API: Allowed (5/hour)
    API->>API: Validate input
    API->>DB: Check school exists
    alt School not found
        API->>DB: Auto-create school (pending)
        API->>Queue: Notify admin (new school)
    end
    API->>DB: Create review (status: pending)
    DB-->>API: Review created
    API-->>Mobile: 201 Created
    API->>Queue: Notify admin (new review)
    Queue->>Admin: Email notification
    Admin->>API: Approve review
    API->>DB: Update status: approved
    DB-->>API: Updated
    API->>Queue: Notify school (if admin subscribed)
```

---

**Backend doc generated on: 2025-01-15**

