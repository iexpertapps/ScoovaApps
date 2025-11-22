# Feature Assignments - Scoova Apps (8 Workers)

**Generated:** 2025-01-XX  
**Team Size:** 8 Workers  
**Timeline:** 8-12 weeks  
**Status Tracking:** Each worker must update task status to "Progress" when starting work

---

## ⚠️ CRITICAL: Mandatory Compliance with `.cursorrules`

**ALL WORKERS MUST STRICTLY FOLLOW `.cursorrules`** - This is the **PRIMARY** coding standard document.

**Location:** `.cursorrules` (root directory)

**Failure to comply with `.cursorrules` will result in code rejection during review.**

### Key Sections in `.cursorrules` for Each Worker:

- **Workers 1-4 (Backend):** 
  - Backend-Specific Patterns (Anonymous Reviews, Rate Limiting, Validation, API Routes)
  - Cross-Cutting Concerns (Error Handling, Testing, Security)
  
- **Workers 5-7 (Frontend):** 
  - Mobile-Specific Patterns (Clean Architecture, Repository Pattern, Design System)
  - Cross-Cutting Concerns (Error Handling, Testing, Security)
  
- **Worker 8 (Full-Stack):** 
  - All sections (Backend, Mobile, Cross-Cutting Concerns, Testing)

**See Section 4.1 for detailed `.cursorrules` requirements.**

---

## Table of Contents

1. [Team Composition](#1-team-composition)
2. [Worker Assignments](#2-worker-assignments)
3. [Task Status Definitions](#3-task-status-definitions)
4. [Documentation References & Coding Rules](#4-documentation-references--coding-rules)
5. [Environment Configuration & Test Credentials](#5-environment-configuration--test-credentials)
6. [E2E Testing Requirements](#6-e2e-testing-requirements)
7. [Worker 1: Backend - Authentication & Analytics](#7-worker-1-backend---authentication--analytics)
8. [Worker 2: Backend - Schools & People](#8-worker-2-backend---schools--people)
9. [Worker 3: Backend - Reviews & Subscriptions](#9-worker-3-backend---reviews--subscriptions)
10. [Worker 4: Backend - Notifications, Profile, Surveys](#10-worker-4-backend---notifications-profile-surveys)
11. [Worker 5: Frontend - Architecture Refactoring](#11-worker-5-frontend---architecture-refactoring)
12. [Worker 6: Frontend - Review Highlights & People Following](#12-worker-6-frontend---review-highlights--people-following)
13. [Worker 7: Frontend - Survey Visualization & Settings](#13-worker-7-frontend---survey-visualization--settings)
14. [Worker 8: Full-Stack - Integration & QA](#14-worker-8-full-stack---integration--qa)
15. [Progress Tracking](#15-progress-tracking)
16. [Quality Assurance Checklist](#16-quality-assurance-checklist)
17. [Development Setup & Quick Reference](#17-development-setup--quick-reference)
18. [Communication & Coordination](#18-communication--coordination)
19. [Success Criteria](#19-success-criteria)

---

## 1. Team Composition

| Worker ID | Role | Primary Skills | Secondary Skills |
|-----------|------|----------------|------------------|
| **Worker 1** | Backend Developer | Django REST Framework, JWT, OAuth, PostgreSQL | Analytics, Security |
| **Worker 2** | Backend Developer | Django REST Framework, PostGIS, PostgreSQL, RESTful APIs | Location Services |
| **Worker 3** | Backend Developer | Django REST Framework, Stripe, Payment Processing | Subscriptions, Webhooks |
| **Worker 4** | Backend Developer | Django REST Framework, Push Notifications, Email | Surveys, Background Jobs |
| **Worker 5** | Frontend Developer | Flutter, Clean Architecture, BLoC, Dart | Architecture Patterns |
| **Worker 6** | Frontend Developer | Flutter, UI/UX, Design System, BLoC | Feature Integration |
| **Worker 7** | Frontend Developer | Flutter, Data Visualization, Charts, UI/UX | Settings, Forms |
| **Worker 8** | Full-Stack Developer | Flutter, Django, Integration, Testing | QA, E2E Testing |

---

## 2. Worker Assignments

### Assignment Overview

| Worker | Primary Focus | Endpoints/Features | Estimated Effort | Dependencies |
|--------|---------------|-------------------|------------------|-------------|
| **Worker 1** | Authentication & Analytics | 11 endpoints | 3-4 weeks | None (foundation) |
| **Worker 2** | Schools & People | 18 endpoints | 3-4 weeks | Authentication (Week 1+) |
| **Worker 3** | Reviews & Subscriptions | 14 endpoints | 4-5 weeks | Authentication, Schools |
| **Worker 4** | Notifications, Profile, Surveys | 10 endpoints | 3-4 weeks | Authentication |
| **Worker 5** | Architecture Refactoring | 2 modules | 3 weeks | None |
| **Worker 6** | Review Highlights & People Following | 2 features | 3 weeks | Reviews API, People API |
| **Worker 7** | Survey Visualization & Settings | 3 features | 3-4 weeks | Surveys API, Profile API |
| **Worker 8** | Integration & QA | All features | Ongoing | All APIs |

---

## 3. Task Status Definitions

Each worker must update task status using these values:

- **Pending** - Task not started
- **Progress** - Task in progress (worker has started work)
- **Review** - Task completed, awaiting code review
- **Testing** - Code reviewed, E2E tests being written/executed
- **Completed** - Task fully complete (code + tests + review)
- **Blocked** - Task blocked by dependency or issue

**Status Update Rule:** Worker must update status to **"Progress"** immediately when starting work on a task.

---

## 4. Documentation References & Coding Rules

### 4.1 Mandatory Compliance: `.cursorrules`

**⚠️ CRITICAL:** All workers **MUST** strictly follow `.cursorrules` - this is the **PRIMARY** coding standard document.

**Location:** `.cursorrules` (root directory)

**Key Requirements from `.cursorrules`:**

#### Project Principles (MANDATORY)
1. **Anonymous Reviews**: Reviews are completely anonymous, cannot be tracked to users
2. **Moderation Required**: All reviews must be moderated before publishing
3. **No Edit/Delete**: Users cannot edit/delete their reviews after submission
4. **Subscription-Based**: Full access requires subscription
5. **GDPR Compliance**: All data stored in UK

#### Backend-Specific Rules (Workers 1-4)
- **Anonymous Review Endpoint**: Use `@permission_classes([AllowAny])`, rate limit 5 reviews/hour per device/IP
- **Rate Limiting**: Use Django cache (Redis recommended), key format: `anonymous_review_limit:{device_id_or_ip}`
- **Location-Based Search**: Require `latitude` and `longitude`, use PostGIS, validate coordinates
- **Validation**: Validate people reviews cannot use long form in view layer (defense-in-depth)
- **API Routes**: No user-facing edit/delete endpoints in `urls_mobile.py`

#### Mobile-Specific Rules (Workers 5-7)
- **Clean Architecture**: Follow domain/data/presentation layer separation
- **Review Validation**: Multiple validation layers, people reviews force `review_form = 'short'`
- **Repository Pattern**: No `updateReview()` or `deleteReview()` in user-facing repositories
- **API Service Pattern**: Use Retrofit/Chopper, anonymous endpoint: `POST /reviews/anonymous/`
- **Location Search**: Require latitude/longitude, validate in use case layer
- **Design System**: Use Scoova Design System v2.5 tokens, no inline styling, component-driven architecture
- **Subscription System**: Support `type: 'individual'` and `type: 'institution'`, Stripe integration

#### Cross-Cutting Concerns (All Workers)
- **Error Handling**: Use Result/Either pattern, consistent error format, proper HTTP status codes
- **Testing**: Unit tests for business logic, integration tests for API endpoints
- **Security**: All data in UK, encrypt sensitive data, validate all inputs, rate limiting
- **Code Review**: See `.cursor/CODE_REVIEW_CHECKLIST.md`

**Violation Consequences:** Code that violates `.cursorrules` will be **REJECTED** in code review.

---

### 4.2 Additional Documentation References

All workers must also follow these documentation files:

1. **`srs.md`** - Software Requirements Specification (Source of Truth)
2. **`API_COLLECTION.md`** - Complete API endpoint specifications
3. **`modules.md`** - Module breakdown and Clean Architecture structure
4. **`architecture.md`** - System architecture overview and patterns
5. **`backend.md`** - Backend architecture and implementation guide
6. **`frontend.md`** - Frontend design system and component architecture
7. **`Scoova_Design_System_Flutter_v2_5.md`** - Design system tokens and components
8. **`WOW_REFLECTION_EXECUTOR.mdc`** - Visual refinement guidelines

**Priority Order:**
1. **`.cursorrules`** (PRIMARY - Must follow)
2. **`srs.md`** (Source of Truth for requirements)
3. **`API_COLLECTION.md`** (API specifications)
4. **Other documentation** (Architecture, Design System, etc.)

**Critical:** All implementations must align with these documents. Any deviation requires explicit approval.

---

## 5. Environment Configuration & Test Credentials

### 5.1 Production Environment URLs

**⚠️ CRITICAL:** All workers must use these production URLs for E2E testing:

| Environment | URL | Purpose |
|-------------|-----|---------|
| **Backend API** | `https://scoovapro-production.up.railway.app/api/v1` | API endpoints |
| **Backend Base** | `https://scoovapro-production.up.railway.app` | Backend root |
| **Frontend** | `https://scoova-pro.vercel.app` | Web frontend |
| **Database** | `postgresql://postgres:aJpNmtCLmpZsaHFCOmRBtuXyKNzeoQIn@yamabiko.proxy.rlwy.net:26544/railway` | PostgreSQL (Backend only) |

### 5.2 Test Account Credentials

**⚠️ SECURITY:** These credentials are for E2E testing only. Never commit to version control.

#### Regular User Account

**Email:** `iamsyedzia@gmail.com`  
**Password:** `Sadaat@81`  
**Purpose:** User role testing (Subscriber/Free User features)

#### Admin Account

**Email:** `admin@scoovapro.com`  
**Password:** `admin123`  
**Purpose:** Platform Admin testing (Moderation, Claims, Reports)

### 5.3 Test Configuration File

**Location:** `mobile/integration_test/test_config.dart`

**Current Configuration:**
```dart
class TestConfig {
  // User credentials
  static const String testEmail = 'iamsyedzia@gmail.com';
  static const String testPassword = 'Sadaat@81';
  
  // Admin credentials
  static const String adminEmail = 'admin@scoovapro.com';
  static const String adminPassword = 'admin123';
  
  // API URLs
  static const String apiBaseUrl = 'https://scoovapro-production.up.railway.app/api/v1';
  static const String backendUrl = 'https://scoovapro-production.up.railway.app';
  static const String frontendUrl = 'https://scoova-pro.vercel.app';
}
```

**All workers must:**
1. Use these credentials for E2E tests
2. Update `test_config.dart` if URLs change
3. Never hardcode credentials in test files
4. Use `TestConfig` class for all test credentials

### 5.4 Backend Environment Variables

**For Backend Workers (1-4):**

Required environment variables:
```bash
DATABASE_PUBLIC_URL=postgresql://postgres:aJpNmtCLmpZsaHFCOmRBtuXyKNzeoQIn@yamabiko.proxy.rlwy.net:26544/railway
FRONTEND_URL=https://scoova-pro.vercel.app
BACKEND_URL=https://scoovapro-production.up.railway.app
```

**Note:** Backend workers should configure these in their local `.env` files for development.

---

## 6. E2E Testing Requirements

### 6.1 Mandatory E2E Tests

**⚠️ CRITICAL:** Manual E2E testing is **NOT ACCEPTABLE**. Every worker must:

1. **Write automated E2E tests** for all assigned features
2. **Execute tests** before marking task as "Review"
3. **Ensure tests pass** before task completion
4. **Use existing test framework** (Flutter integration_test)

### 6.2 Test Framework

**Location:** `mobile/integration_test/`

**Existing Test Structure:**
- `auth/auth_flow_test.dart` - Authentication flows
- `reviews/anonymous_review_flow_test.dart` - Review submission
- `subscriptions/subscription_purchase_flow_test.dart` - Payment flows
- `surveys/survey_completion_flow_test.dart` - Survey flows
- `smoke_test/` - Minimal journey tests

### 6.3 Test Requirements per Feature

Each feature must have:

1. **Success Flow Test** - Happy path end-to-end
2. **Error Handling Test** - Network failures, validation errors
3. **Edge Case Test** - Boundary conditions, empty states
4. **BLoC State Verification** - Verify state changes
5. **UI Interaction Test** - Button taps, form submissions, navigation

### 6.4 Test Execution

**Before marking task as "Review":**
```bash
cd mobile

# Check available devices/emulators
flutter devices

# Run tests on specific device (REQUIRED for integration tests)
flutter test integration_test/[feature_module]/ --device-id=<device-id>

# Or run all integration tests
flutter test integration_test/ --device-id=<device-id>
```

**Device Requirements:**
- **iOS:** iOS Simulator or physical iOS device
- **Android:** Android Emulator or physical Android device
- **Setup:** See Section 17.1 (Frontend Development Setup) for device setup

**If No Device Available:**
1. **Use Emulator:** Set up iOS Simulator (macOS) or Android Emulator
2. **Request Access:** Ask Tech Lead for device access if needed
3. **Document Limitation:** Note in PR that tests require device to run

**All tests must pass** before task completion. If tests fail:
1. **Fix Issues:** Address test failures
2. **Re-run Tests:** Verify fixes
3. **Update Status:** Only mark as "Review" when all tests pass

### 6.5 Test Coverage

- **Minimum Coverage:** 70% for new code
- **E2E Coverage:** 100% of user journeys
- **Integration Coverage:** All API endpoints tested

### 6.6 Test Credentials Usage

**All E2E tests must use credentials from `TestConfig`:**

```dart
import '../test_config.dart';

// Use test user
final email = TestConfig.testEmail;
final password = TestConfig.testPassword;

// Use admin user
final adminEmail = TestConfig.adminEmail;
final adminPassword = TestConfig.adminPassword;

// Use API URL
final apiUrl = TestConfig.apiBaseUrl;
```

**⚠️ Never hardcode credentials in test files. Always use `TestConfig`.**

---

## 7. Worker 1: Backend - Authentication & Analytics

**Worker:** Backend Developer #1  
**Focus:** Authentication APIs (Foundation) + Analytics  
**Timeline:** Week 1-4 (Auth: Week 1-3, Analytics: Week 4)  
**Mandatory Compliance:** `.cursorrules` - Backend-Specific Patterns (Section: Backend-Specific Patterns)

---

### Task 1.1: Authentication APIs (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical (blocks all other work)  
**Estimated Effort:** 2-3 weeks  
**Dependencies:** None

#### Endpoints to Implement

| Endpoint | Method | Status | Reference |
|----------|--------|--------|-----------|
| `/auth/register/` | POST | Pending | API_COLLECTION.md:37 |
| `/auth/login/` | POST | Pending | API_COLLECTION.md:90 |
| `/auth/logout/` | POST | Pending | API_COLLECTION.md:140 |
| `/auth/token/refresh/` | POST | Pending | API_COLLECTION.md:161 |
| `/auth/me/` | GET | Pending | API_COLLECTION.md:181 |
| `/auth/update-profile/` | PUT/PATCH | Pending | API_COLLECTION.md:214 |
| `/auth/change-password/` | POST | Pending | API_COLLECTION.md:240 |
| `/auth/forgot-password/` | POST | Pending | API_COLLECTION.md:264 |
| `/auth/reset-password/` | POST | Pending | API_COLLECTION.md:285 |
| `/auth/oauth/google/` | POST | Pending | API_COLLECTION.md:338 |
| `/auth/oauth/apple/` | POST | Pending | API_COLLECTION.md:390 |

**Total:** 11 endpoints

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `backend.md`** for architecture patterns
3. **Follow `API_COLLECTION.md`** for exact request/response formats
4. **Follow `srs.md`** for requirements (SRS 2.3 - Authentication)
5. **Implement JWT token management** (access + refresh tokens)
6. **Device registration** integrated with auth (per API_COLLECTION.md)
7. **OAuth integration** (Google + Apple) with device registration
8. **Email verification** flow (currently missing - see USER_ROLE_FEATURE_GAPS.md:345)
9. **Password reset** flow with email tokens
10. **GDPR compliance** - all data in UK (`.cursorrules` + backend.md)
11. **Error handling** - Use Result/Either pattern (`.cursorrules`)
12. **Security** - Encrypt sensitive data, validate all inputs (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/auth/auth_flow_test.dart` (extend existing)

**Test Cases:**
1. ✅ Email/Password Registration - Success Flow
2. ✅ Email/Password Registration - Validation Errors
3. ✅ Email/Password Login - Success Flow
4. ✅ Email/Password Login - Invalid Credentials
5. ✅ Google OAuth - Success Flow
6. ✅ Apple OAuth - Success Flow
7. ✅ Token Refresh - Success Flow
8. ✅ Token Refresh - Expired Refresh Token
9. ✅ Get Current User - Authenticated
10. ✅ Get Current User - Unauthenticated
11. ✅ Update Profile - Success Flow
12. ✅ Change Password - Success Flow
13. ✅ Change Password - Invalid Old Password
14. ✅ Forgot Password - Success Flow
15. ✅ Reset Password - Success Flow
16. ✅ Reset Password - Invalid Token
17. ✅ Logout - Success Flow
18. ✅ Device Registration on Login/Register

**Test Execution:**
```bash
cd mobile
flutter test integration_test/auth/auth_flow_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for user tests
- Use `TestConfig.adminEmail` and `TestConfig.adminPassword` for admin tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] All 11 endpoints implemented per API_COLLECTION.md
- [ ] JWT tokens generated and validated correctly
- [ ] OAuth flows complete with device registration
- [ ] Email verification working
- [ ] Password reset flow functional
- [ ] All E2E tests passing
- [ ] Code reviewed and approved
- [ ] Documentation updated

#### Files to Create/Modify

**Backend:**
- `backend/apps/auth/views.py` - Auth views
- `backend/apps/auth/serializers.py` - Auth serializers
- `backend/apps/auth/urls.py` - Auth URLs
- `backend/apps/auth/utils.py` - Token utilities
- `backend/apps/auth/oauth.py` - OAuth handlers

**Testing:**
- `mobile/integration_test/auth/auth_flow_test.dart` - Extend existing tests

---

### Task 1.2: Analytics APIs (P2 - Medium)

**Status:** Pending  
**Priority:** P2 - Medium  
**Estimated Effort:** 1 week  
**Dependencies:** Authentication, Schools, Reviews (Week 4+)

#### Endpoints to Implement

| Endpoint | Method | Status | Reference |
|----------|--------|--------|-----------|
| `/analytics/events/` | POST | Pending | API_COLLECTION.md:3510 |
| `/analytics/events/` | GET | Pending | API_COLLECTION.md:3589 |

**Total:** 2 endpoints

#### Requirements

1. **Event tracking** for mobile analytics
2. **Batch event support** (up to 100 events per request)
3. **Anonymous tracking** with device_id
4. **Authenticated tracking** linked to user account
5. **Query events** by type, date range, pagination

#### E2E Tests Required

**File:** `mobile/integration_test/analytics/analytics_events_test.dart` (create new)

**Test Cases:**
1. ✅ Track Single Event - Authenticated
2. ✅ Track Single Event - Anonymous (device_id)
3. ✅ Track Batch Events - Success Flow
4. ✅ Track Batch Events - Validation Errors
5. ✅ Query Events - By Type
6. ✅ Query Events - By Date Range
7. ✅ Query Events - Pagination
8. ✅ Session ID Generation

**Test Execution:**
```bash
cd mobile
flutter test integration_test/analytics/analytics_events_test.dart
```

#### Acceptance Criteria

- [ ] Event tracking endpoint implemented
- [ ] Event query endpoint implemented
- [ ] Batch support working
- [ ] Anonymous tracking functional
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

## 8. Worker 2: Backend - Schools & People

**Worker:** Backend Developer #2  
**Focus:** Schools APIs + People APIs  
**Timeline:** Week 2-5  
**Dependencies:** Authentication (can start after Week 1)  
**Mandatory Compliance:** `.cursorrules` - Backend-Specific Patterns (Location-Based Search, Validation, API Routes)

---

### Task 2.1: Schools APIs (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical  
**Estimated Effort:** 2-3 weeks  
**Dependencies:** Authentication (Week 1+)

#### Endpoints to Implement

| Endpoint | Method | Status | Reference |
|----------|--------|--------|-----------|
| `/schools/{id}/` | GET | Pending | API_COLLECTION.md:1129 |
| `/schools/` | GET | Pending | API_COLLECTION.md:1009 (enhance existing) |
| `/schools/search/` | GET | Pending | API_COLLECTION.md:1572 |
| `/schools/{id}/reviews/` | GET | Pending | API_COLLECTION.md (Reviews section) |
| `/schools/{id}/follow/` | POST | Pending | API_COLLECTION.md:1352 |
| `/schools/{id}/follow/` | DELETE | Pending | API_COLLECTION.md:1364 |
| `/schools/following/` | GET | Pending | API_COLLECTION.md:1276 |
| `/schools/{id}/gallery/` | GET | Pending | API_COLLECTION.md:1673 |
| `/schools/{id}/analytics/` | GET | Pending | SRS 2.2 |

**Total:** 9 endpoints (1 already implemented: `/schools/nearby/`)

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `backend.md`** for PostGIS location queries
3. **Follow `API_COLLECTION.md`** for exact request/response formats
4. **Follow `srs.md`** for requirements (SRS 2.2 - Schools)
5. **Location-based search** - Require `latitude` and `longitude`, use PostGIS (`.cursorrules`)
6. **Location validation** - Validate coordinates: latitude (-90 to 90), longitude (-180 to 180) (`.cursorrules`)
7. **Follow/unfollow functionality** with proper permissions
8. **School gallery** image retrieval
9. **School analytics** (followers, reviews, weighted scores)
10. **Review listing** for schools (integrate with Reviews API)
11. **Error handling** - Consistent error format: `{'error': 'type', 'message': 'description'}` (`.cursorrules`)
12. **API Routes** - RESTful conventions: `/resource/{id}/action/` (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/schools/schools_flow_test.dart` (create new)

**Test Cases:**
1. ✅ Get School by ID - Success Flow
2. ✅ Get School by ID - Not Found
3. ✅ List Schools - Success Flow
4. ✅ List Schools - With Filters (country, city, curriculum)
5. ✅ List Schools - With Location (latitude/longitude)
6. ✅ Search Schools - By Name
7. ✅ Search Schools - With Filters
8. ✅ Get School Reviews - Success Flow
9. ✅ Get School Reviews - Pagination
10. ✅ Follow School - Success Flow
11. ✅ Follow School - Already Following
12. ✅ Unfollow School - Success Flow
13. ✅ Get Followed Schools - Success Flow
14. ✅ Get Followed Schools - Empty State
15. ✅ Get School Gallery - Success Flow
16. ✅ Get School Analytics - Success Flow
17. ✅ Get School Analytics - Unauthorized (non-subscriber)

**Test Execution:**
```bash
cd mobile
flutter test integration_test/schools/schools_flow_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for authenticated tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] All 9 endpoints implemented per API_COLLECTION.md
- [ ] Location-based search working
- [ ] Follow/unfollow functionality working
- [ ] School gallery retrieval working
- [ ] School analytics working
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

#### Files to Create/Modify

**Backend:**
- `backend/apps/schools/views.py` - School views
- `backend/apps/schools/serializers.py` - School serializers
- `backend/apps/schools/views_location.py` - Location views (enhance)
- `backend/apps/schools/views_following.py` - Following views (create)
- `backend/apps/schools/views_analytics.py` - Analytics views (create)

**Testing:**
- `mobile/integration_test/schools/schools_flow_test.dart` - Create new

---

### Task 2.2: People APIs (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical  
**Estimated Effort:** 1-2 weeks  
**Dependencies:** Authentication (Week 1+)

#### Endpoints to Implement

| Endpoint | Method | Status | Reference |
|----------|--------|--------|-----------|
| `/people/{id}/` | GET | Pending | API_COLLECTION.md:3129 |
| `/people/` | GET | Pending | API_COLLECTION.md:3091 |
| `/people/search/` | GET | Pending | API_COLLECTION.md (enhance list endpoint) |
| `/people/?school_id={id}` | GET | Pending | API_COLLECTION.md:3091 (filter) |
| `/people/{id}/reviews/` | GET | Pending | API_COLLECTION.md:3272 |
| `/people/{id}/follow/` | POST | Pending | API_COLLECTION.md:3312 |
| `/people/follows/{id}/` | DELETE | Pending | API_COLLECTION.md:3327 |
| `/people/following/` | GET | Pending | API_COLLECTION.md (create new) |

**Total:** 8 endpoints

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `backend.md`** for API patterns
3. **Follow `API_COLLECTION.md`** for exact request/response formats
4. **Follow `srs.md`** for requirements (SRS 2.2 - People)
5. **People listing** with search and filters
6. **People by school** filtering
7. **Follow/unfollow functionality** for people
8. **People reviews** listing (integrate with Reviews API)
9. **Error handling** - Consistent error format (`.cursorrules`)
10. **API Routes** - RESTful conventions (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/people/people_flow_test.dart` (create new)

**Test Cases:**
1. ✅ Get Person by ID - Success Flow
2. ✅ Get Person by ID - Not Found
3. ✅ List People - Success Flow
4. ✅ List People - With Filters (position, school)
5. ✅ Search People - By Name
6. ✅ Get People by School - Success Flow
7. ✅ Get People Reviews - Success Flow
8. ✅ Get People Reviews - Pagination
9. ✅ Follow Person - Success Flow
10. ✅ Unfollow Person - Success Flow
11. ✅ Get Followed People - Success Flow
12. ✅ Get Followed People - Empty State

**Test Execution:**
```bash
cd mobile
flutter test integration_test/people/people_flow_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for authenticated tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] All 8 endpoints implemented per API_COLLECTION.md
- [ ] People search working
- [ ] Follow/unfollow functionality working
- [ ] People reviews listing working
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

## 9. Worker 3: Backend - Reviews & Subscriptions

**Worker:** Backend Developer #3  
**Focus:** Reviews APIs + Subscriptions APIs (Stripe)  
**Timeline:** Week 3-7  
**Dependencies:** Authentication (Week 1+), Schools (Week 2+)  
**Mandatory Compliance:** `.cursorrules` - Backend-Specific Patterns (Anonymous Reviews, Rate Limiting, Validation, No Edit/Delete)

---

### Task 3.1: Reviews APIs (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical  
**Estimated Effort:** 1-2 weeks  
**Dependencies:** Authentication, Schools

#### Endpoints to Implement

| Endpoint | Method | Status | Reference |
|----------|--------|--------|-----------|
| `/reviews/highlights/` | GET | Pending | API_COLLECTION.md:2367 |
| `/reviews/` | GET | Pending | API_COLLECTION.md:1989 (enhance) |
| `/reviews/{id}/` | GET | Pending | API_COLLECTION.md:2036 |
| `/reviews/unlock/` | POST | Pending | API_COLLECTION.md:2415 |

**Total:** 4 endpoints (1 already implemented: `/reviews/anonymous/`)

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `srs.md`** for requirements (SRS 2.2 - Reviews)
3. **Review highlights** with subscription gating (blur for non-subscribers)
4. **Full reviews** listing with pagination
5. **Individual review** retrieval
6. **Unlock review** for free users (24-hour access)
7. **Subscription status** check in highlights response
8. **People reviews validation** (short form only) - already implemented ✅
9. **Anonymous reviews** - No auth required, rate limited (`.cursorrules`)
10. **Rate limiting** - 5 reviews/hour per device/IP (`.cursorrules`)
11. **Validation** - Validate people reviews cannot use long form (`.cursorrules`)
12. **No Edit/Delete** - Users cannot edit/delete reviews (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/reviews/reviews_flow_test.dart` (extend existing)

**Test Cases:**
1. ✅ Get Review Highlights - Non-Subscriber (Blurred)
2. ✅ Get Review Highlights - Subscriber (Full Content)
3. ✅ Get Review Highlights - With Subscription CTA
4. ✅ List Reviews - Success Flow
5. ✅ List Reviews - By School ID
6. ✅ List Reviews - By Person ID
7. ✅ List Reviews - Pagination
8. ✅ Get Review by ID - Success Flow
9. ✅ Get Review by ID - Not Found
10. ✅ Unlock Review - Free User (Success)
11. ✅ Unlock Review - Already Unlocked
12. ✅ Unlock Review - Invalid Review ID

**Test Execution:**
```bash
cd mobile
flutter test integration_test/reviews/reviews_flow_test.dart
```

#### Acceptance Criteria

- [ ] All 4 endpoints implemented per API_COLLECTION.md
- [ ] Review highlights with blur/CTA working
- [ ] Subscription gating working
- [ ] Unlock review functionality working
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

### Task 3.2: Subscriptions APIs (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical (Revenue Blocking)  
**Estimated Effort:** 3-4 weeks  
**Dependencies:** Authentication

#### Endpoints to Implement

| Endpoint | Method | Status | Reference |
|----------|--------|--------|-----------|
| `/subscriptions/tiers/` | GET | Pending | API_COLLECTION.md:2816 |
| `/subscriptions/subscriptions/current/` | GET | Pending | API_COLLECTION.md:2915 |
| `/subscriptions/subscriptions/` | POST | Pending | API_COLLECTION.md:2892 |
| `/subscriptions/subscriptions/{id}/cancel/` | POST | Pending | API_COLLECTION.md:2937 |
| `/subscriptions/checkout/` | POST | Pending | API_COLLECTION.md:2983 |
| `/subscriptions/google-pay/` | POST | Pending | API_COLLECTION.md:3007 |
| `/subscriptions/apple-pay/` | POST | Pending | API_COLLECTION.md:3024 |
| `/subscriptions/webhook/` | POST | Pending | API_COLLECTION.md:3041 |
| `/subscriptions/subscriptions/{id}/` | PATCH | Pending | API_COLLECTION.md:2959 |

**Total:** 9 endpoints

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `srs.md`** for requirements (SRS 2.2 - Subscriptions)
3. **Stripe integration** (Card, Google Pay, Apple Pay)
4. **Subscription tiers** - Support `type: 'individual'` and `type: 'institution'` (`.cursorrules`)
5. **Billing cycles** - Monthly and yearly (`.cursorrules`)
6. **Webhook handling** for Stripe events
7. **Subscription management** (create, cancel, update)
8. **Payment method management**
9. **GDPR compliance** - All data stored in UK (`.cursorrules`)
10. **Error handling** - Use Result/Either pattern (`.cursorrules`)
11. **Security** - Encrypt sensitive payment data (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/subscriptions/subscription_flow_test.dart` (extend existing)

**Test Cases:**
1. ✅ Get Subscription Plans - Success Flow
2. ✅ Get Subscription Plans - Filter by Type
3. ✅ Get Current Subscription - Active
4. ✅ Get Current Subscription - None
5. ✅ Create Subscription - Card Payment (Success)
6. ✅ Create Subscription - Card Payment (Declined)
7. ✅ Create Subscription - Google Pay (Success)
8. ✅ Create Subscription - Apple Pay (Success)
9. ✅ Cancel Subscription - Success Flow
10. ✅ Update Subscription - Change Plan
11. ✅ Update Subscription - Change Billing Cycle
12. ✅ Stripe Webhook - Payment Success
13. ✅ Stripe Webhook - Payment Failed
14. ✅ Stripe Webhook - Subscription Cancelled
15. ✅ Checkout Session - Success Flow

**Test Execution:**
```bash
cd mobile
flutter test integration_test/subscriptions/subscription_flow_test.dart
```

**Note:** Use Stripe test mode for E2E tests. Never use production keys in tests.

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for subscription tests
- API URL: `TestConfig.apiBaseUrl` (already configured)
- Stripe test mode keys from `AppConfig` (loaded from backend)

#### Acceptance Criteria

- [ ] All 9 endpoints implemented per API_COLLECTION.md
- [ ] Stripe integration working (Card, Google Pay, Apple Pay)
- [ ] Webhook handling working
- [ ] Subscription management working
- [ ] All E2E tests passing
- [ ] Code reviewed and approved
- [ ] Stripe test mode configured

#### Files to Create/Modify

**Backend:**
- `backend/apps/subscriptions/views.py` - Subscription views
- `backend/apps/subscriptions/serializers.py` - Subscription serializers
- `backend/apps/subscriptions/stripe_integration.py` - Stripe handlers (create)
- `backend/apps/subscriptions/webhooks.py` - Webhook handlers (create)

**Testing:**
- `mobile/integration_test/subscriptions/subscription_flow_test.dart` - Extend existing

---

## 10. Worker 4: Backend - Notifications, Profile, Surveys

**Worker:** Backend Developer #4  
**Focus:** Notifications, Profile, Surveys APIs  
**Timeline:** Week 4-7  
**Dependencies:** Authentication (Week 1+)  
**Mandatory Compliance:** `.cursorrules` - Backend-Specific Patterns (API Routes, Validation, Error Handling)

---

### Task 4.1: Notifications APIs (P1 - High)

**Status:** Pending  
**Priority:** P1 - High  
**Estimated Effort:** 1-2 weeks  
**Dependencies:** Authentication

#### Endpoints to Implement

| Endpoint | Method | Status | Reference |
|----------|--------|--------|-----------|
| `/notifications/` | GET | Pending | API_COLLECTION.md (create) |
| `/notifications/{id}/read/` | PATCH | Pending | API_COLLECTION.md (create) |
| `/notifications/mark-all-read/` | POST | Pending | API_COLLECTION.md (create) |
| `/notifications/preferences/` | GET | Pending | API_COLLECTION.md:3706 |
| `/notifications/preferences/` | PUT | Pending | API_COLLECTION.md:3737 |

**Total:** 5 endpoints (2 already implemented: device registration)

#### Requirements

1. **Notification listing** with pagination
2. **Mark as read** functionality
3. **Mark all as read** bulk operation
4. **Notification preferences** management
5. **Push notification** delivery (FCM/APNS)
6. **Email notification** support

#### E2E Tests Required

**File:** `mobile/integration_test/notifications/notifications_flow_test.dart` (create new)

**Test Cases:**
1. ✅ Get Notifications - Success Flow
2. ✅ Get Notifications - Pagination
3. ✅ Get Notifications - Unread Only Filter
4. ✅ Mark Notification as Read - Success Flow
5. ✅ Mark All Notifications as Read - Success Flow
6. ✅ Get Notification Preferences - Success Flow
7. ✅ Update Notification Preferences - Success Flow
8. ✅ Push Notification Delivery - Success Flow

**Test Execution:**
```bash
cd mobile
flutter test integration_test/notifications/notifications_flow_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for authenticated tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] All 5 endpoints implemented per API_COLLECTION.md
- [ ] Notification listing working
- [ ] Mark as read working
- [ ] Preferences management working
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

### Task 4.2: Profile APIs (P1 - High)

**Status:** Pending  
**Priority:** P1 - High  
**Estimated Effort:** 1 week  
**Dependencies:** Authentication

#### Endpoints to Implement

| Endpoint | Method | Status | Reference |
|----------|--------|--------|-----------|
| `/auth/me/` | GET | Pending | API_COLLECTION.md:181 (Worker 1) |
| `/auth/update-profile/` | PUT | Pending | API_COLLECTION.md:214 (Worker 1) |
| `/auth/change-password/` | POST | Pending | API_COLLECTION.md:240 (Worker 1) |

**Total:** 3 endpoints (covered by Worker 1, coordinate)

#### Requirements

1. **Coordinate with Worker 1** - these endpoints are in auth module
2. **Profile update** functionality
3. **Password change** functionality
4. **Profile retrieval** functionality

#### E2E Tests Required

**File:** `mobile/integration_test/auth/auth_flow_test.dart` (extend existing)

**Test Cases:** (Covered by Worker 1)

---

### Task 4.3: Surveys APIs (P1 - High)

**Status:** Pending  
**Priority:** P1 - High  
**Estimated Effort:** 1 week  
**Dependencies:** Authentication

#### Endpoints to Implement

| Endpoint | Method | Status | Reference |
|----------|--------|--------|-----------|
| `/surveys/{id}/submit-response/` | POST | Pending | API_COLLECTION.md:4024 |
| `/surveys/{id}/analytics/` | GET | Pending | API_COLLECTION.md:4083 |

**Total:** 2 endpoints

#### Requirements

1. **Survey response submission** (anonymous or authenticated)
2. **Survey analytics** (response counts, completion rates)
3. **Invitation token** validation
4. **Response validation** per survey schema

#### E2E Tests Required

**File:** `mobile/integration_test/surveys/survey_completion_flow_test.dart` (extend existing)

**Test Cases:**
1. ✅ Submit Survey Response - Success Flow
2. ✅ Submit Survey Response - With Invitation Token
3. ✅ Submit Survey Response - Validation Errors
4. ✅ Get Survey Analytics - Success Flow
5. ✅ Get Survey Analytics - Unauthorized

**Test Execution:**
```bash
cd mobile
flutter test integration_test/surveys/survey_completion_flow_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for authenticated tests
- Anonymous tests don't require credentials
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] Both endpoints implemented per API_COLLECTION.md
- [ ] Survey response submission working
- [ ] Survey analytics working
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

## 11. Worker 5: Frontend - Architecture Refactoring

**Worker:** Frontend Developer #1  
**Focus:** Search & Following Module Architecture  
**Timeline:** Week 1-3  
**Dependencies:** None (can start immediately)  
**Mandatory Compliance:** `.cursorrules` - Mobile-Specific Patterns (Clean Architecture, Repository Pattern, Design System)

---

### Task 5.1: Search Module Architecture (P1 - High)

**Status:** Pending  
**Priority:** P1 - High  
**Estimated Effort:** 1 week  
**Dependencies:** None

#### Problem Statement

**Current State:** Search module violates Clean Architecture
- Only presentation layer exists
- Direct BLoC-to-API calls
- No domain or data layers

**Required:** Implement Clean Architecture pattern per `modules.md` and `architecture.md`

#### Implementation Tasks

1. **Create Domain Layer:**
   - `mobile/lib/features/search/domain/entities/search_result.dart`
   - `mobile/lib/features/search/domain/repositories/search_repository.dart`
   - `mobile/lib/features/search/domain/usecases/search_schools_usecase.dart`
   - `mobile/lib/features/search/domain/usecases/search_people_usecase.dart`

2. **Create Data Layer:**
   - `mobile/lib/features/search/data/repositories/search_repository_impl.dart`
   - `mobile/lib/features/search/data/datasources/search_remote_datasource.dart`
   - `mobile/lib/features/search/data/models/search_result_dto.dart`

3. **Refactor Presentation Layer:**
   - `mobile/lib/features/search/presentation/bloc/search_bloc.dart` (create new)
   - `mobile/lib/features/search/presentation/screens/search_results_screen.dart` (refactor)
   - Remove direct BLoC-to-API calls
   - Use use cases instead

4. **Update Dependency Injection:**
   - `mobile/lib/core/di/injection.dart` - Register search dependencies

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `modules.md`** for module structure
3. **Follow `architecture.md`** for Clean Architecture patterns
4. **Follow `frontend.md`** for frontend patterns
5. **Clean Architecture** - Domain/data/presentation layer separation (`.cursorrules`)
6. **Repository Pattern** - Repository interface in domain layer, no implementation details (`.cursorrules`)
7. **No direct API calls** from presentation layer
8. **Use cases** for all business logic
9. **Design System** - Use Scoova Design System v2.5 tokens, no inline styling (`.cursorrules`)
10. **Component-driven architecture** - atoms → molecules → organisms → screens (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/search/search_flow_test.dart` (create new)

**Test Cases:**
1. ✅ Search Schools - Success Flow
2. ✅ Search Schools - Empty Results
3. ✅ Search People - Success Flow
4. ✅ Search People - Empty Results
5. ✅ Search with Filters - Success Flow
6. ✅ Search with Location - Success Flow
7. ✅ Search Error Handling - Network Failure
8. ✅ Search BLoC State Verification

**Test Execution:**
```bash
cd mobile
flutter test integration_test/search/search_flow_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for authenticated tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] Domain layer created per modules.md
- [ ] Data layer created per modules.md
- [ ] Presentation layer refactored
- [ ] No architecture violations
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

### Task 5.2: Following Module Architecture (P1 - High)

**Status:** Pending  
**Priority:** P1 - High  
**Estimated Effort:** 1 week  
**Dependencies:** None

#### Problem Statement

**Current State:** Following module violates Clean Architecture
- Only presentation layer exists
- Direct BLoC-to-SchoolBloc calls
- People following not implemented

**Required:** Implement Clean Architecture pattern per `modules.md` and `architecture.md`

#### Implementation Tasks

1. **Create Domain Layer:**
   - `mobile/lib/features/following/domain/entities/following.dart`
   - `mobile/lib/features/following/domain/repositories/following_repository.dart`
   - `mobile/lib/features/following/domain/usecases/get_followed_schools_usecase.dart`
   - `mobile/lib/features/following/domain/usecases/get_followed_people_usecase.dart`

2. **Create Data Layer:**
   - `mobile/lib/features/following/data/repositories/following_repository_impl.dart`
   - `mobile/lib/features/following/data/datasources/following_remote_datasource.dart`
   - `mobile/lib/features/following/data/models/following_dto.dart`

3. **Refactor Presentation Layer:**
   - `mobile/lib/features/following/presentation/bloc/following_bloc.dart` (create new)
   - `mobile/lib/features/following/presentation/screens/following_list_screen.dart` (refactor)
   - Remove direct BLoC-to-SchoolBloc calls
   - Use use cases instead

4. **Update Dependency Injection:**
   - `mobile/lib/core/di/injection.dart` - Register following dependencies

#### Requirements

1. **Follow `modules.md`** for module structure
2. **Follow `architecture.md`** for Clean Architecture patterns
3. **Follow `frontend.md`** for frontend patterns
4. **No direct BLoC-to-BLoC calls**
5. **Use cases** for all business logic
6. **Repository pattern** for data access

#### E2E Tests Required

**File:** `mobile/integration_test/following/following_flow_test.dart` (create new)

**Test Cases:**
1. ✅ Get Followed Schools - Success Flow
2. ✅ Get Followed Schools - Empty State
3. ✅ Get Followed People - Success Flow
4. ✅ Get Followed People - Empty State
5. ✅ Following BLoC State Verification
6. ✅ Following Error Handling - Network Failure

**Test Execution:**
```bash
cd mobile
flutter test integration_test/following/following_flow_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for authenticated tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] Domain layer created per modules.md
- [ ] Data layer created per modules.md
- [ ] Presentation layer refactored
- [ ] No architecture violations
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

### Task 5.3: Code Review & Integration (P1 - High)

**Status:** Pending  
**Priority:** P1 - High  
**Estimated Effort:** 1 week  
**Dependencies:** Tasks 5.1, 5.2

#### Tasks

1. **Code Review:**
   - Review all architecture changes
   - Verify Clean Architecture compliance
   - Check design system compliance

2. **Integration:**
   - Ensure modules work together
   - Fix any integration issues
   - Update documentation

3. **Testing:**
   - Run all E2E tests
   - Verify no regressions
   - Update test coverage

#### Acceptance Criteria

- [ ] All code reviewed
- [ ] All tests passing
- [ ] No regressions
- [ ] Documentation updated

---

## 12. Worker 6: Frontend - Review Highlights & People Following

**Worker:** Frontend Developer #2  
**Focus:** Review Highlights UI + People Following Feature  
**Timeline:** Week 4-6  
**Dependencies:** Reviews API (Week 3+), People API (Week 2+)  
**Mandatory Compliance:** `.cursorrules` - Mobile-Specific Patterns (Review Validation, Design System, Component-Driven Architecture)

---

### Task 6.1: Review Highlights Implementation (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical  
**Estimated Effort:** 1 week  
**Dependencies:** Reviews API (Worker 3, Week 3+)

#### Problem Statement

**SRS Requirement:** Non-subscribers can see 'highlights' from reviews **with a CTA to subscribe to unlock full review**.

**Current State:**
- `getReviewHighlights()` method exists
- Backend API endpoint missing (Worker 3)
- UI does not show blurred highlights
- Subscription CTA not displayed

#### Implementation Tasks

1. **Update Review Cards:**
   - `mobile/lib/components/cards/review_card.dart` (modify)
   - Add blur effect for non-subscribers
   - Add subscription CTA button
   - Check subscription status

2. **Update Review Screens:**
   - `mobile/lib/features/reviews/presentation/screens/school_reviews_screen.dart` (modify)
   - `mobile/lib/features/reviews/presentation/screens/people_reviews_screen.dart` (modify)
   - Display highlights for non-subscribers
   - Display full reviews for subscribers

3. **Design System Compliance:**
   - Use `BackdropFilter` with blur
   - Use design system tokens (Scoova_Design_System_Flutter_v2_5.md)
   - Apply motion animations (WOW_REFLECTION_EXECUTOR.mdc)
   - Subscription CTA styling

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `SRS 2.2`** - Review highlights requirement
3. **Follow `Scoova_Design_System_Flutter_v2_5.md`** - Design tokens
4. **Follow `WOW_REFLECTION_EXECUTOR.mdc`** - Visual refinement
5. **Follow `frontend.md`** - Frontend patterns
6. **Design System** - Use tokens only, no inline styling (`.cursorrules`)
7. **Component-driven architecture** - Use existing components (`.cursorrules`)
8. **Blur effect** for locked content
9. **Subscription CTA** with proper styling
10. **Smooth animations** when unlocking
11. **Review Validation** - Multiple validation layers (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/reviews/review_highlights_test.dart` (create new)

**Test Cases:**
1. ✅ Display Review Highlights - Non-Subscriber (Blurred)
2. ✅ Display Review Highlights - Subscriber (Full Content)
3. ✅ Subscription CTA - Visible for Non-Subscribers
4. ✅ Subscription CTA - Navigate to Subscription Screen
5. ✅ Unlock Review - Free User Flow
6. ✅ Review Card - Blur Effect Applied
7. ✅ Review Card - Smooth Animation on Unlock
8. ✅ Review Highlights - Empty State

**Test Execution:**
```bash
cd mobile
flutter test integration_test/reviews/review_highlights_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for subscriber tests
- Use anonymous mode for non-subscriber tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] Review highlights displayed for non-subscribers
- [ ] Blur effect implemented per design system
- [ ] Subscription CTA displayed and functional
- [ ] Full reviews displayed for subscribers
- [ ] Smooth animations implemented
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

### Task 6.2: People Following Feature (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical  
**Estimated Effort:** 1 week  
**Dependencies:** People API (Worker 2, Week 2+)

#### Problem Statement

**Current State:**
- UI screen exists: `following_list_screen.dart`
- Domain repository interface exists: `person_repository.dart`
- Backend API endpoints missing (Worker 2)
- Code comment: `// People following - will be implemented when API is available`

#### Implementation Tasks

1. **Update Following Screen:**
   - `mobile/lib/features/following/presentation/screens/following_list_screen.dart` (modify)
   - Enable people tab
   - Implement people following list
   - Remove placeholder code

2. **Update People Profile:**
   - `mobile/lib/features/people/presentation/screens/people_profile_screen.dart` (modify)
   - Add follow/unfollow button
   - Update follow status

3. **Integration:**
   - Connect to People API (Worker 2)
   - Update FollowingBloc (Worker 5)
   - Handle errors gracefully

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `SRS 2.2`** - Follow schools/people requirement
3. **Follow `frontend.md`** - Frontend patterns
4. **Follow `Scoova_Design_System_Flutter_v2_5.md`** - Design tokens
5. **Clean Architecture** - Use repository pattern (`.cursorrules`)
6. **Design System** - Use tokens only, no inline styling (`.cursorrules`)
7. **Follow/unfollow functionality** working
8. **Empty states** handled
9. **Error handling** - Use Result/Either pattern (`.cursorrules`)
10. **Component-driven architecture** - Use existing components (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/following/people_following_test.dart` (create new)

**Test Cases:**
1. ✅ Follow Person - Success Flow
2. ✅ Unfollow Person - Success Flow
3. ✅ Get Followed People - Success Flow
4. ✅ Get Followed People - Empty State
5. ✅ People Following - Error Handling
6. ✅ Following List Screen - People Tab
7. ✅ People Profile - Follow Button

**Test Execution:**
```bash
cd mobile
flutter test integration_test/following/people_following_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for authenticated tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] People following feature implemented
- [ ] Follow/unfollow functionality working
- [ ] Following list screen updated
- [ ] People profile updated
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

### Task 6.3: Integration Testing (P1 - High)

**Status:** Pending  
**Priority:** P1 - High  
**Estimated Effort:** 1 week  
**Dependencies:** Tasks 6.1, 6.2

#### Tasks

1. **Integration:**
   - Integrate with backend APIs
   - Test end-to-end flows
   - Fix integration issues

2. **Testing:**
   - Run all E2E tests
   - Verify no regressions
   - Update test coverage

#### Acceptance Criteria

- [ ] All features integrated
- [ ] All tests passing
- [ ] No regressions
- [ ] Documentation updated

---

## 13. Worker 7: Frontend - Survey Visualization & Settings

**Worker:** Frontend Developer #3  
**Focus:** Survey Result Visualization + Settings Screens  
**Timeline:** Week 5-8  
**Dependencies:** Surveys API (Week 4+), Profile API (Week 1+)  
**Mandatory Compliance:** `.cursorrules` - Mobile-Specific Patterns (Design System, Component-Driven Architecture, Error Handling)

---

### Task 7.1: Survey Result Visualization (P1 - High)

**Status:** Pending  
**Priority:** P1 - High  
**Estimated Effort:** 1 week  
**Dependencies:** Surveys API (Worker 4, Week 4+)

#### Problem Statement

**Current State:**
- Screen exists: `survey_result_screen.dart`
- Placeholder text: `'Results visualization will be implemented here'`
- No charts, graphs, or data visualization

#### Implementation Tasks

1. **Create Visualization Components:**
   - `mobile/lib/components/charts/bar_chart.dart` (create)
   - `mobile/lib/components/charts/pie_chart.dart` (create)
   - `mobile/lib/components/charts/histogram.dart` (create)
   - `mobile/lib/components/charts/timeline_chart.dart` (create)

2. **Update Survey Result Screen:**
   - `mobile/lib/features/surveys/presentation/screens/survey_result_screen.dart` (modify)
   - Implement chart visualizations
   - Handle different question types
   - Display analytics

3. **Design System Compliance:**
   - Use design system colors (Scoova_Design_System_Flutter_v2_5.md)
   - Use typography tokens
   - Use spacing tokens
   - Apply motion animations

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `Scoova_Design_System_Flutter_v2_5.md`** - Design tokens
3. **Follow `WOW_REFLECTION_EXECUTOR.mdc`** - Visual refinement
4. **Follow `frontend.md`** - Frontend patterns
5. **Design System** - Use tokens only, no inline styling (`.cursorrules`)
6. **Component-driven architecture** - Create reusable chart components (`.cursorrules`)
7. **Chart library:** Use `fl_chart` (already in dependencies)
8. **Responsive layouts** for mobile
9. **Accessibility** support
10. **Error handling** - Use Result/Either pattern (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/surveys/survey_visualization_test.dart` (create new)

**Test Cases:**
1. ✅ Display Survey Results - Multiple Choice (Bar Chart)
2. ✅ Display Survey Results - Rating (Histogram)
3. ✅ Display Survey Results - Text Responses (List)
4. ✅ Display Survey Results - Date/Time (Timeline)
5. ✅ Survey Analytics - Completion Rate
6. ✅ Survey Analytics - Average Time
7. ✅ Survey Visualization - Empty State
8. ✅ Survey Visualization - Error Handling

**Test Execution:**
```bash
cd mobile
flutter test integration_test/surveys/survey_visualization_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for authenticated tests
- Use `TestConfig.adminEmail` and `TestConfig.adminPassword` for admin tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] Survey result visualization implemented
- [ ] Charts display correctly
- [ ] Design system compliant
- [ ] Responsive layouts
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

### Task 7.2: Settings Screens (P2 - Medium)

**Status:** Pending  
**Priority:** P2 - Medium  
**Estimated Effort:** 1 week  
**Dependencies:** Profile API (Week 1+)

#### Problem Statement

**Current State:**
- `SettingsScreen` exists but navigation targets are empty
- Privacy settings: `// Navigate to privacy settings`
- Language settings: `// Navigate to language settings`
- Help & Support: `// Navigate to help`
- Terms & Conditions: `// Navigate to terms`

#### Implementation Tasks

1. **Create Settings Screens:**
   - `mobile/lib/features/profile/presentation/screens/privacy_settings_screen.dart` (create)
   - `mobile/lib/features/profile/presentation/screens/language_settings_screen.dart` (create)
   - `mobile/lib/features/profile/presentation/screens/help_support_screen.dart` (create)
   - `mobile/lib/features/profile/presentation/screens/terms_conditions_screen.dart` (create)

2. **Update Settings Screen:**
   - `mobile/lib/features/profile/presentation/screens/settings_screen.dart` (modify)
   - Implement navigation
   - Remove placeholder comments

3. **Design System Compliance:**
   - Use design system tokens
   - Follow frontend.md patterns
   - Apply motion animations

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `Scoova_Design_System_Flutter_v2_5.md`** - Design tokens
3. **Follow `frontend.md`** - Frontend patterns
4. **Follow `SRS 2.2`** - Settings requirements
5. **Design System** - Use tokens only, no inline styling (`.cursorrules`)
6. **Component-driven architecture** - Use existing components (`.cursorrules`)
7. **Navigation** implemented
8. **Content** displayed (can use placeholder text initially)
9. **Error handling** - Use Result/Either pattern (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/profile/settings_flow_test.dart` (create new)

**Test Cases:**
1. ✅ Navigate to Privacy Settings - Success Flow
2. ✅ Navigate to Language Settings - Success Flow
3. ✅ Navigate to Help & Support - Success Flow
4. ✅ Navigate to Terms & Conditions - Success Flow
5. ✅ Settings Screen - All Options Accessible

**Test Execution:**
```bash
cd mobile
flutter test integration_test/profile/settings_flow_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for authenticated tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] All settings screens created
- [ ] Navigation implemented
- [ ] Design system compliant
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

### Task 7.3: Email Verification UI (P1 - High)

**Status:** Pending  
**Priority:** P1 - High  
**Estimated Effort:** 3 days  
**Dependencies:** Authentication API (Worker 1, Week 1+)

#### Implementation Tasks

1. **Create Email Verification Screen:**
   - `mobile/lib/features/auth/presentation/screens/email_verification_screen.dart` (create)
   - Display verification status
   - Resend verification email
   - Success/error states

2. **Update Registration Flow:**
   - `mobile/lib/features/auth/presentation/screens/registration_screen.dart` (modify)
   - Navigate to verification screen after registration
   - Handle verification token

#### Requirements

1. **Follow `.cursorrules`** - PRIMARY coding standard (MANDATORY)
2. **Follow `Scoova_Design_System_Flutter_v2_5.md`** - Design tokens
3. **Follow `frontend.md`** - Frontend patterns
4. **Follow `SRS 2.2`** - Email verification requirement
5. **Design System** - Use tokens only, no inline styling (`.cursorrules`)
6. **Component-driven architecture** - Use existing components (`.cursorrules`)
7. **Resend functionality** working
8. **Error handling** - Use Result/Either pattern (`.cursorrules`)

#### E2E Tests Required

**File:** `mobile/integration_test/auth/email_verification_test.dart` (create new)

**Test Cases:**
1. ✅ Email Verification - Success Flow
2. ✅ Email Verification - Invalid Token
3. ✅ Resend Verification Email - Success Flow
4. ✅ Email Verification - Expired Token

**Test Execution:**
```bash
cd mobile
flutter test integration_test/auth/email_verification_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for authenticated tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] Email verification screen created
- [ ] Verification flow working
- [ ] Resend functionality working
- [ ] All E2E tests passing
- [ ] Code reviewed and approved

---

## 14. Worker 8: Full-Stack - Integration & QA

**Worker:** Full-Stack Developer  
**Focus:** Integration, E2E Testing, QA  
**Timeline:** Week 5-12 (Ongoing)  
**Dependencies:** All APIs and Features  
**Mandatory Compliance:** `.cursorrules` - All sections (Backend, Mobile, Cross-Cutting Concerns, Testing)

---

### Task 8.1: E2E Test Framework Setup (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical  
**Estimated Effort:** 1 week  
**Dependencies:** None (can start immediately)

#### Tasks

1. **Review Existing Test Framework:**
   - `mobile/integration_test/` - Review existing tests
   - Identify gaps and improvements
   - Document test patterns

2. **Create Test Utilities:**
   - `mobile/integration_test/helpers/test_helpers.dart` (create/enhance)
   - `mobile/integration_test/helpers/api_helpers.dart` (create)
   - `mobile/integration_test/helpers/ui_helpers.dart` (create)

3. **Test Configuration:**
   - `mobile/integration_test/test_config.dart` (already configured with production URLs and credentials)
   - Verify environment configuration matches:
     - Backend URL: `https://scoovapro-production.up.railway.app/api/v1`
     - Frontend URL: `https://scoova-pro.vercel.app`
     - Test user: `iamsyedzia@gmail.com` / `Sadaat@81`
     - Admin user: `admin@scoovapro.com` / `admin123`
   - Test data setup

#### Requirements

1. **Follow Flutter integration_test** patterns
2. **Support live API testing** (no mocks)
3. **BLoC state verification** helpers
4. **UI interaction** helpers
5. **Error handling** helpers

#### Acceptance Criteria

- [ ] Test framework reviewed
- [ ] Test utilities created
- [ ] Test configuration updated
- [ ] Documentation created

---

### Task 8.2: API Integration Testing (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical  
**Estimated Effort:** 3-4 weeks (ongoing)  
**Dependencies:** All backend APIs (Week 5+)

#### Tasks

1. **Test Authentication APIs** (Week 5-6)
   - Coordinate with Worker 1
   - Write comprehensive E2E tests
   - Verify all flows
   - **Use Test Credentials:**
     - User: `TestConfig.testEmail` / `TestConfig.testPassword`
     - Admin: `TestConfig.adminEmail` / `TestConfig.adminPassword`
     - API: `TestConfig.apiBaseUrl`

2. **Test Schools & People APIs** (Week 6-7)
   - Coordinate with Worker 2
   - Write comprehensive E2E tests
   - Verify all flows
   - **Use Test Credentials:**
     - User: `TestConfig.testEmail` / `TestConfig.testPassword`
     - API: `TestConfig.apiBaseUrl`

3. **Test Reviews & Subscriptions APIs** (Week 7-8)
   - Coordinate with Worker 3
   - Write comprehensive E2E tests
   - Verify all flows
   - **Use Test Credentials:**
     - User: `TestConfig.testEmail` / `TestConfig.testPassword`
     - API: `TestConfig.apiBaseUrl`
     - **Stripe:** Use test mode keys from `AppConfig` (never production keys)

4. **Test Notifications, Profile, Surveys APIs** (Week 7-8)
   - Coordinate with Worker 4
   - Write comprehensive E2E tests
   - Verify all flows
   - **Use Test Credentials:**
     - User: `TestConfig.testEmail` / `TestConfig.testPassword`
     - API: `TestConfig.apiBaseUrl`

#### Requirements

1. **100% API coverage** - All endpoints tested
2. **Success flows** - Happy paths
3. **Error handling** - Network failures, validation errors
4. **Edge cases** - Boundary conditions
5. **Performance** - Response time verification

#### Acceptance Criteria

- [ ] All APIs tested
- [ ] All E2E tests passing
- [ ] Test coverage documented
- [ ] Issues reported and tracked

---

### Task 8.3: Frontend Integration Testing (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical  
**Estimated Effort:** 2-3 weeks (ongoing)  
**Dependencies:** All frontend features (Week 5+)

#### Tasks

1. **Test Architecture Refactoring** (Week 5-6)
   - Coordinate with Worker 5
   - Verify Clean Architecture compliance
   - Test module integration

2. **Test Review Highlights** (Week 6-7)
   - Coordinate with Worker 6
   - Verify blur/CTA functionality
   - Test subscription gating

3. **Test Survey Visualization** (Week 7-8)
   - Coordinate with Worker 7
   - Verify chart rendering
   - Test data visualization

#### Requirements

1. **UI interaction testing** - Button taps, form submissions
2. **Navigation testing** - Route transitions
3. **State management testing** - BLoC state verification
4. **Design system compliance** - Visual verification
5. **Accessibility testing** - Screen reader support

#### Acceptance Criteria

- [ ] All frontend features tested
- [ ] All E2E tests passing
- [ ] UI/UX verified
- [ ] Issues reported and tracked

---

### Task 8.4: End-to-End User Journey Testing (P0 - Critical)

**Status:** Pending  
**Priority:** P0 - Critical  
**Estimated Effort:** 2-3 weeks  
**Dependencies:** All features complete (Week 8+)

#### User Journeys to Test

1. **Anonymous User Journey:**
   - Submit anonymous review
   - View review highlights
   - Unlock one review
   - Subscribe to platform

2. **Free User Journey:**
   - Register account
   - Submit review
   - Unlock one review
   - Browse schools/people (limited)

3. **Subscriber Journey:**
   - Purchase subscription
   - Browse schools/people (full access)
   - View full reviews
   - Follow schools/people
   - Complete surveys

4. **School Admin Journey:**
   - Claim school
   - Manage school profile
   - Reply to reviews
   - Create surveys

#### Requirements

1. **Complete user flows** - End-to-end
2. **Cross-feature testing** - Integration between features
3. **Error scenarios** - Network failures, API errors
4. **Performance testing** - Load times, responsiveness
5. **Security testing** - Authentication, authorization

#### E2E Tests Required

**File:** `mobile/integration_test/journeys/user_journeys_test.dart` (create new)

**Test Cases:**
1. ✅ Anonymous User - Complete Journey
2. ✅ Free User - Complete Journey
3. ✅ Subscriber - Complete Journey
4. ✅ School Admin - Complete Journey
5. ✅ Error Scenarios - Network Failures
6. ✅ Performance - Load Times
7. ✅ Security - Authentication Flows

**Test Execution:**
```bash
cd mobile
flutter test integration_test/journeys/user_journeys_test.dart
```

**Test Credentials:**
- Use `TestConfig.testEmail` and `TestConfig.testPassword` for user journey tests
- Use `TestConfig.adminEmail` and `TestConfig.adminPassword` for admin journey tests
- API URL: `TestConfig.apiBaseUrl` (already configured)

#### Acceptance Criteria

- [ ] All user journeys tested
- [ ] All E2E tests passing
- [ ] Performance verified
- [ ] Security verified
- [ ] Issues reported and tracked

---

### Task 8.5: Bug Triage & Fix Coordination (Ongoing)

**Status:** Pending  
**Priority:** P0 - Critical  
**Estimated Effort:** Ongoing  
**Dependencies:** All features

#### Tasks

1. **Bug Tracking:**
   - Document all bugs found
   - Prioritize bugs (P0, P1, P2)
   - Assign to appropriate workers

2. **Fix Coordination:**
   - Coordinate bug fixes
   - Verify fixes
   - Re-test after fixes

3. **Regression Testing:**
   - Run full test suite after each fix
   - Verify no new bugs introduced
   - Update test coverage

#### Acceptance Criteria

- [ ] All bugs tracked
- [ ] All P0 bugs fixed
- [ ] All P1 bugs fixed
- [ ] Regression tests passing
- [ ] Test coverage maintained

---

## 15. Progress Tracking

### Status Update Instructions

**Each worker must:**

1. **Update status immediately** when starting work: Change "Pending" → "Progress"
2. **Update status when complete**: Change "Progress" → "Review"
3. **Update status after review**: Change "Review" → "Testing"
4. **Update status after tests pass**: Change "Testing" → "Completed"
5. **Update status if blocked**: Change current status → "Blocked" (add note)

**How to Update Status:**

1. **Locate your task** in Section 15 (Progress Tracking) or in your worker section
2. **Update the Status column** with the new status
3. **Update the Last Updated column** with current date (YYYY-MM-DD)
4. **Add notes** in the Notes column if status is "Blocked" or if there are important details
5. **Commit the change** to your branch with message: `Update: Task [Task Name] status to [Status]`

**Example Status Update:**
```
| **Worker 1** | Task 1.1: Authentication APIs | Progress | 2025-01-15 | Started implementation |
```

**Status Update Frequency:**
- **Daily:** Update "Progress" tasks with current status
- **Immediately:** Update when status changes (Pending → Progress, Progress → Review, etc.)
- **Weekly:** Update during weekly planning meeting

### Progress Dashboard

| Worker | Task | Status | Last Updated | Notes | PR Link |
|--------|------|--------|--------------|-------|---------|
| **Worker 1** | Task 1.1: Authentication APIs | Pending | - | - | - |
| **Worker 1** | Task 1.2: Analytics APIs | Pending | - | - | - |
| **Worker 2** | Task 2.1: Schools APIs | Pending | - | - |
| **Worker 2** | Task 2.2: People APIs | Pending | - | - |
| **Worker 3** | Task 3.1: Reviews APIs | Pending | - | - |
| **Worker 3** | Task 3.2: Subscriptions APIs | Pending | - | - |
| **Worker 4** | Task 4.1: Notifications APIs | Pending | - | - |
| **Worker 4** | Task 4.2: Profile APIs | Pending | - | - |
| **Worker 4** | Task 4.3: Surveys APIs | Pending | - | - |
| **Worker 5** | Task 5.1: Search Module Architecture | Pending | - | - |
| **Worker 5** | Task 5.2: Following Module Architecture | Pending | - | - |
| **Worker 5** | Task 5.3: Code Review & Integration | Pending | - | - |
| **Worker 6** | Task 6.1: Review Highlights | Pending | - | - |
| **Worker 6** | Task 6.2: People Following Feature | Pending | - | - |
| **Worker 6** | Task 6.3: Integration Testing | Pending | - | - |
| **Worker 7** | Task 7.1: Survey Visualization | Pending | - | - |
| **Worker 7** | Task 7.2: Settings Screens | Pending | - | - |
| **Worker 7** | Task 7.3: Email Verification UI | Pending | - | - |
| **Worker 8** | Task 8.1: E2E Test Framework Setup | Pending | - | - |
| **Worker 8** | Task 8.2: API Integration Testing | Pending | - | - |
| **Worker 8** | Task 8.3: Frontend Integration Testing | Pending | - | - |
| **Worker 8** | Task 8.4: End-to-End User Journey Testing | Pending | - | - |
| **Worker 8** | Task 8.5: Bug Triage & Fix Coordination | Pending | - | - |

### Weekly Progress Report Template

**Week [X] Progress Report**

**Worker [ID]:** [Name]  
**Tasks This Week:**
- [Task Name] - [Status]
- [Task Name] - [Status]

**Completed:**
- [List completed tasks]

**In Progress:**
- [List in-progress tasks]

**Blocked:**
- [List blocked tasks with reasons]

**E2E Tests:**
- [Number] tests written
- [Number] tests passing
- [Number] tests failing

**Next Week:**
- [Planned tasks]

---

## 16. Quality Assurance Checklist

### Before Marking Task as "Review"

- [ ] **Code follows `.cursorrules`** - PRIMARY compliance check (MANDATORY)
  - [ ] Anonymous reviews properly implemented (if applicable)
  - [ ] Moderation workflow followed (if applicable)
  - [ ] No user-facing edit/delete endpoints (if applicable)
  - [ ] GDPR compliance verified (all data in UK)
  - [ ] Backend patterns followed (Workers 1-4): Rate limiting, validation, API routes
  - [ ] Mobile patterns followed (Workers 5-7): Clean Architecture, Repository pattern, Design System
  - [ ] Error handling uses Result/Either pattern
  - [ ] Security requirements met (encryption, validation, rate limiting)
- [ ] Code follows `srs.md` requirements
- [ ] Code follows `API_COLLECTION.md` specifications
- [ ] Code follows `modules.md` structure
- [ ] Code follows `architecture.md` patterns
- [ ] Code follows `backend.md` / `frontend.md` guidelines
- [ ] Code follows `Scoova_Design_System_Flutter_v2_5.md` tokens
- [ ] Code follows `WOW_REFLECTION_EXECUTOR.mdc` guidelines
- [ ] All automated E2E tests written
- [ ] All automated E2E tests passing
- [ ] Code reviewed by peer or Tech Lead
- [ ] Documentation updated
- [ ] No linter errors
- [ ] No security vulnerabilities

### Before Marking Task as "Completed"

- [ ] Code review approved
- [ ] All E2E tests passing
- [ ] Integration tests passing
- [ ] No regressions introduced
- [ ] Performance acceptable
- [ ] Documentation complete
- [ ] Status updated to "Completed"

---

## 17. Development Setup & Quick Reference

### 17.1 Backend Development Setup

**Prerequisites:**
- Python 3.9+
- PostgreSQL (or use production database for testing)
- Redis (for rate limiting - optional for local dev)

**Quick Setup:**
```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

**Environment Variables (`.env`):**
```bash
DATABASE_PUBLIC_URL=postgresql://postgres:password@host:port/dbname
FRONTEND_URL=https://scoova-pro.vercel.app
BACKEND_URL=https://scoovapro-production.up.railway.app
SECRET_KEY=your-secret-key
DEBUG=True
```

**Key Commands:**
```bash
# Create migration
python manage.py makemigrations

# Apply migrations
python manage.py migrate

# Create superuser
python manage.py createsuperuser

# Run tests
python manage.py test

# Check code style
flake8 .
black --check .
```

### 17.2 Frontend Development Setup

**Prerequisites:**
- Flutter SDK 3.16.0+
- Dart SDK 3.0.0+
- Xcode (iOS) or Android Studio (Android)

**Quick Setup:**
```bash
cd mobile
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

**Environment Variables (`.env`):**
```bash
API_BASE_URL=https://scoovapro-production.up.railway.app/api/v1
FIREBASE_PROJECT_ID=your-project-id
STRIPE_PUBLISHABLE_KEY=pk_test_...
GOOGLE_CLIENT_ID_IOS=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
GOOGLE_CLIENT_ID_ANDROID=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
```

**Key Commands:**
```bash
# Install dependencies
flutter pub get

# Generate code (DTOs, API services, DI)
flutter pub run build_runner build --delete-conflicting-outputs

# Run tests
flutter test

# Run integration tests
flutter test integration_test/

# Analyze code
flutter analyze

# Format code
dart format .

# Run app
flutter run
```

**iOS Setup:**
```bash
cd mobile/ios
pod install
cd ..
```

### 17.3 Git Workflow & Branch Strategy

**Branch Naming Convention:**
```
feature/worker-{N}-{feature-name}
fix/worker-{N}-{issue-description}
refactor/worker-{N}-{component-name}
```

**Examples:**
- `feature/worker-1-auth-login`
- `feature/worker-2-schools-search`
- `fix/worker-3-subscription-webhook`
- `refactor/worker-5-search-architecture`

**Commit Message Format:**
```
{Type}: {Description}

{Body (optional)}

{Footer (optional)}
```

**Types:**
- `Add:` - New feature
- `Fix:` - Bug fix
- `Update:` - Update existing feature
- `Refactor:` - Code refactoring
- `Docs:` - Documentation
- `Test:` - Tests
- `Chore:` - Maintenance

**Examples:**
```
Add: email/password login endpoint with JWT tokens
Fix: school search distance calculation using PostGIS
Update: review highlights API to include subscription status
Refactor: search module to follow Clean Architecture
```

**Workflow:**
1. **Create branch** from `main`: `git checkout -b feature/worker-1-auth-login`
2. **Make changes** and commit frequently
3. **Push branch**: `git push origin feature/worker-1-auth-login`
4. **Create Pull Request** when task is "Review" status
5. **Address review feedback** and update PR
6. **Merge** after approval and tests pass

**Before Committing:**
```bash
# Backend
flake8 .  # Check linting
black .   # Format code
python manage.py test  # Run tests

# Frontend
flutter analyze  # Check linting
dart format .    # Format code
flutter test     # Run tests
```

### 17.4 Common Pitfalls & Solutions

#### Backend Pitfalls

**❌ Pitfall 1: Missing Rate Limiting on Anonymous Endpoints**
```python
# ❌ WRONG
@api_view(['POST'])
@permission_classes([AllowAny])
def submit_anonymous_review(request):
    # No rate limiting
    ...

# ✅ CORRECT
@api_view(['POST'])
@permission_classes([AllowAny])
def submit_anonymous_review(request):
    device_id = request.data.get('device_id')
    client_ip = request.META.get('REMOTE_ADDR')
    
    if not rate_limit_anonymous_review(device_id, client_ip):
        return Response(
            {'error': 'Rate limit exceeded', 'message': 'You can only submit 5 reviews per hour.'},
            status=status.HTTP_429_TOO_MANY_REQUESTS
        )
    ...
```

**❌ Pitfall 2: Allowing People Reviews to Use Long Form**
```python
# ❌ WRONG
if data.get('person') and data.get('review_form') == 'long':
    # Allow it anyway
    ...

# ✅ CORRECT
if data.get('person') and data.get('review_form') == 'long':
    return Response(
        {'error': 'Validation error', 'message': 'People reviews can only use short form'},
        status=status.HTTP_400_BAD_REQUEST
    )
```

**❌ Pitfall 3: Missing Location Validation**
```python
# ❌ WRONG
latitude = float(request.GET.get('latitude'))
longitude = float(request.GET.get('longitude'))
# No validation

# ✅ CORRECT
try:
    latitude = float(request.GET.get('latitude'))
    longitude = float(request.GET.get('longitude'))
    
    if not (-90 <= latitude <= 90):
        return Response({'error': 'Invalid latitude'}, status=400)
    if not (-180 <= longitude <= 180):
        return Response({'error': 'Invalid longitude'}, status=400)
except (ValueError, TypeError):
    return Response({'error': 'Invalid coordinates'}, status=400)
```

**❌ Pitfall 4: Creating Reviews Without Pending Status**
```python
# ❌ WRONG
review = Review.objects.create(
    status='published',  # Should be 'pending'
    ...
)

# ✅ CORRECT
review = Review.objects.create(
    status='pending',  # All reviews start as pending
    is_anonymous=True,
    ...
)
```

#### Frontend Pitfalls

**❌ Pitfall 1: Direct API Calls from Presentation Layer**
```dart
// ❌ WRONG
class SchoolScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Direct API call
    final response = await apiClient.get('/schools/123');
    ...
  }
}

// ✅ CORRECT
class SchoolScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SchoolBloc, SchoolState>(
      builder: (context, state) {
        // BLoC handles API calls through use cases
        ...
      },
    );
  }
}
```

**❌ Pitfall 2: Inline Styling Instead of Design Tokens**
```dart
// ❌ WRONG
Container(
  padding: EdgeInsets.all(16),
  color: Colors.blue,
  borderRadius: BorderRadius.circular(8),
)

// ✅ CORRECT
Container(
  padding: EdgeInsets.all(AppSpacing.space_16),
  color: AppColors.primary500,
  borderRadius: BorderRadius.circular(AppRadius.radius_8),
)
```

**❌ Pitfall 3: Missing Validation for People Reviews**
```dart
// ❌ WRONG
if (reviewForm == 'long' && personId != null) {
  // Allow it anyway
  submitReview();
}

// ✅ CORRECT
if (reviewForm == 'long' && personId != null) {
  // Force short form
  reviewForm = 'short';
  // Or show error
  showError('People reviews can only use short form');
  return;
}
```

**❌ Pitfall 4: Not Using Repository Pattern**
```dart
// ❌ WRONG
class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final ReviewApiService apiService;  // Direct API service
  
  Future<void> submitReview() async {
    final result = await apiService.submitReview(...);
    ...
  }
}

// ✅ CORRECT
class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final SubmitReviewUseCase submitReviewUseCase;  // Use case
  
  Future<void> submitReview() async {
    final result = await submitReviewUseCase(...);
    ...
  }
}
```

### 17.5 Reference Implementations

**Good Examples to Follow:**

#### Backend: Anonymous Review Endpoint
**Location:** `backend/reviews/views_anonymous.py`
- ✅ Rate limiting implementation
- ✅ Validation (people reviews short form only)
- ✅ Auto-create school logic
- ✅ Error handling
- ✅ GDPR compliance

#### Backend: Location-Based Search
**Location:** `backend/schools/views_location.py`
- ✅ PostGIS distance calculation
- ✅ Coordinate validation
- ✅ Filtering by country/city
- ✅ Distance formatting

#### Frontend: Clean Architecture - Schools Feature
**Location:** `mobile/lib/features/schools/`
- ✅ Domain layer: Entities, Repository interfaces, Use cases
- ✅ Data layer: DTOs, Data sources, Repository implementations
- ✅ Presentation layer: BLoC, Screens
- ✅ Dependency injection

#### Frontend: Repository Pattern
**Location:** `mobile/lib/features/schools/data/repositories/school_repository_impl.dart`
- ✅ Implements domain repository interface
- ✅ Uses remote/local data sources
- ✅ Returns `Result<T>` for error handling
- ✅ Network-aware caching

#### Frontend: Use Case Pattern
**Location:** `mobile/lib/features/schools/domain/usecases/get_nearby_schools_usecase.dart`
- ✅ Input validation
- ✅ Business logic
- ✅ Error handling
- ✅ Returns `Result<T>`

#### Frontend: BLoC Pattern
**Location:** `mobile/lib/features/schools/presentation/bloc/school_bloc.dart`
- ✅ Uses use cases (not repositories directly)
- ✅ Proper state management
- ✅ Error handling
- ✅ Loading states

### 17.6 API Testing Tools

**For Backend Workers (1-4):**

**Option 1: Django Admin Interface**
```bash
# Access at: http://localhost:8000/admin/
# Use superuser credentials
python manage.py createsuperuser
```

**Option 2: Django REST Framework Browsable API**
```bash
# Access at: http://localhost:8000/api/v1/
# Interactive API browser
```

**Option 3: Postman/Insomnia**
```bash
# Import API_COLLECTION.md endpoints
# Use test credentials from TestConfig
# Test against production API
```

**Option 4: curl Commands**
```bash
# Example: Login
curl -X POST https://scoovapro-production.up.railway.app/api/v1/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{"email":"iamsyedzia@gmail.com","password":"Sadaat@81"}'

# Example: Get Schools
curl -X GET https://scoovapro-production.up.railway.app/api/v1/schools/ \
  -H "Authorization: Bearer {access_token}"
```

**Option 5: Python Requests**
```python
import requests

# Login
response = requests.post(
    'https://scoovapro-production.up.railway.app/api/v1/auth/login/',
    json={'email': 'iamsyedzia@gmail.com', 'password': 'Sadaat@81'}
)
token = response.json()['access']

# Get Schools
response = requests.get(
    'https://scoovapro-production.up.railway.app/api/v1/schools/',
    headers={'Authorization': f'Bearer {token}'}
)
```

### 17.7 Debugging Tips

#### Backend Debugging

**Django Debug Toolbar:**
```python
# settings.py
if DEBUG:
    INSTALLED_APPS += ['debug_toolbar']
    MIDDLEWARE += ['debug_toolbar.middleware.DebugToolbarMiddleware']
```

**Logging:**
```python
import logging
logger = logging.getLogger(__name__)

logger.debug('Debug message')
logger.info('Info message')
logger.warning('Warning message')
logger.error('Error message')
```

**Database Queries:**
```python
from django.db import connection

# Check queries executed
print(len(connection.queries))
for query in connection.queries:
    print(query['sql'])
```

#### Frontend Debugging

**Flutter DevTools:**
```bash
# Run app with DevTools
flutter run --debug

# Open DevTools
# Navigate to: http://localhost:9100
```

**Print Debugging:**
```dart
import 'package:flutter/foundation.dart';

debugPrint('Debug message');  // Only in debug mode
print('Always print');  // Always prints
```

**BLoC State Debugging:**
```dart
// Add to BLoC constructor
Bloc.observer = AppBlocObserver();  // Custom observer

// Log all state changes
class AppBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    debugPrint('${bloc.runtimeType} $change');
  }
}
```

**Network Debugging:**
```dart
// Enable Dio logging
final dio = Dio()
  ..interceptors.add(LogInterceptor(
    requestBody: true,
    responseBody: true,
    logPrint: (obj) => debugPrint(obj.toString()),
  ));
```

### 17.8 Performance Considerations

#### Backend Performance

**Database Optimization:**
- ✅ Use `select_related()` for foreign keys
- ✅ Use `prefetch_related()` for many-to-many
- ✅ Add database indexes for frequently queried fields
- ✅ Use `only()` or `defer()` to limit fields

**Caching:**
- ✅ Use Redis for rate limiting
- ✅ Cache frequently accessed data
- ✅ Use `@cache_page` decorator for views

**Query Optimization:**
```python
# ❌ N+1 Query Problem
for school in schools:
    print(school.owner.name)  # Queries database for each school

# ✅ Optimized
schools = School.objects.select_related('owner').all()
for school in schools:
    print(school.owner.name)  # Single query
```

#### Frontend Performance

**Image Optimization:**
- ✅ Use `cached_network_image` package
- ✅ Implement image caching
- ✅ Use appropriate image sizes

**List Optimization:**
- ✅ Use `ListView.builder` for long lists
- ✅ Implement pagination
- ✅ Use `const` constructors where possible

**State Management:**
- ✅ Avoid unnecessary rebuilds
- ✅ Use `BlocBuilder` with `buildWhen`
- ✅ Dispose resources properly

**Network Optimization:**
- ✅ Implement request cancellation
- ✅ Use connection pooling
- ✅ Cache API responses when appropriate

### 17.9 Quick Reference Commands

**Backend:**
```bash
# Start server
python manage.py runserver

# Create migration
python manage.py makemigrations {app_name}

# Apply migrations
python manage.py migrate

# Create superuser
python manage.py createsuperuser

# Run tests
python manage.py test {app_name}

# Shell
python manage.py shell

# Collect static files
python manage.py collectstatic
```

**Frontend:**
```bash
# Install dependencies
flutter pub get

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode (auto-regenerate)
flutter pub run build_runner watch --delete-conflicting-outputs

# Run tests
flutter test

# Run specific test
flutter test test/features/auth/presentation/bloc/auth_bloc_test.dart

# Run integration tests
flutter test integration_test/

# Analyze code
flutter analyze

# Format code
dart format .

# Clean build
flutter clean
flutter pub get

# Run app
flutter run

# Run on specific device
flutter run -d {device_id}

# Build APK
flutter build apk

# Build iOS
flutter build ios
```

**Git:**
```bash
# Create branch
git checkout -b feature/worker-1-auth-login

# Stage changes
git add .

# Commit
git commit -m "Add: email/password login endpoint"

# Push
git push origin feature/worker-1-auth-login

# Pull latest
git pull origin main

# Check status
git status

# View diff
git diff

# View log
git log --oneline
```

---

## 18. Communication & Coordination

### Daily Standups (15 minutes)

**Format:**
- What did you complete yesterday?
- What are you working on today?
- Any blockers?

### Weekly Planning (1 hour)

**Format:**
- Review progress from last week
- Plan tasks for next week
- Resolve dependencies
- Risk assessment

**Weekly Planning Agenda:**
1. **Progress Review (15 min):**
   - Each worker reports completed tasks
   - Review Progress Tracking table
   - Identify any delays or issues

2. **Dependency Check (15 min):**
   - Review critical dependencies
   - Confirm API contracts
   - Resolve blockers

3. **Next Week Planning (20 min):**
   - Assign tasks for next week
   - Estimate effort
   - Identify risks

4. **Q&A (10 min):**
   - Address questions
   - Clarify requirements
   - Share knowledge

**Weekly Report Submission:**
- **Due:** Every Friday by 5 PM
- **Format:** Use template in Section 15 (Progress Tracking)
- **Location:** Update Progress Tracking table in this document

### Code Review Process

1. **Worker completes task** → Status: "Review"
2. **Create Pull Request** → Link PR in Progress Tracking table
3. **Request Review** → Assign to Tech Lead or designated reviewer
4. **Reviewer provides feedback** → Comments in PR
5. **Worker addresses feedback** → Update code, push changes
6. **Re-review if needed** → Repeat until approved
7. **Status: "Testing"** → Write/execute E2E tests
8. **Status: "Completed"** → All tests passing, PR merged

**Pull Request Requirements:**
- **Title:** `[Worker {N}] {Type}: {Description}` (e.g., `[Worker 1] Add: email/password login endpoint`)
- **Description:** Include task number, acceptance criteria checklist, E2E test results
- **Labels:** Add appropriate labels (backend/frontend, feature/bug, etc.)
- **Reviewers:** Assign Tech Lead or designated reviewer
- **Linked Issues:** Reference task in FEATURE_ASSIGNMENTS_Apps.md

**PR Description Template:**
```markdown
## Task
[Task Number]: [Task Name]

## Changes
- [List of changes]

## Acceptance Criteria
- [ ] All acceptance criteria met
- [ ] E2E tests written
- [ ] E2E tests passing
- [ ] Code follows .cursorrules
- [ ] Documentation updated

## E2E Test Results
- [Number] tests written
- [Number] tests passing
- [Number] tests failing (if any)

## Screenshots (if applicable)
[Add screenshots for UI changes]

## Notes
[Any additional notes]
```

### Dependency Coordination

**Critical Dependencies:**
- **Authentication APIs** (Worker 1) → Blocks all other backend work
- **Schools APIs** (Worker 2) → Blocks frontend review highlights
- **People APIs** (Worker 2) → Blocks frontend people following
- **Reviews APIs** (Worker 3) → Blocks frontend review highlights
- **Subscriptions APIs** (Worker 3) → Blocks revenue features

**Coordination Rules:**
- Workers must communicate blockers immediately
- Use mock APIs for frontend development when backend not ready
- API contracts must be agreed upon before implementation
- Integration points must be tested together

**API Contract Coordination:**

**For Backend Workers (1-4):**
1. **Before Implementation:** Document API contract in PR description or shared doc
2. **Share Contract:** Notify dependent frontend workers of API contract
3. **Update API_COLLECTION.md:** If contract differs from API_COLLECTION.md, document why
4. **Version Changes:** If contract changes, notify all dependent workers immediately

**For Frontend Workers (5-7):**
1. **Review API Contract:** Check API_COLLECTION.md and backend worker's contract
2. **Request Clarification:** If contract is unclear, ask backend worker before implementation
3. **Use Mock Data:** If backend not ready, use mock data matching contract
4. **Test Integration:** Once backend ready, test integration immediately

**API Contract Template:**
```markdown
## Endpoint: [Method] [Path]

### Request
- Headers: [List headers]
- Body: [JSON schema or example]
- Query Params: [List params]

### Response
- Success (200): [JSON schema or example]
- Error (400/401/403/404/500): [Error format]

### Notes
- [Any special considerations]
```

**Handling Blockers:**

**If Blocked by Dependency:**
1. **Update Status:** Change to "Blocked" immediately
2. **Add Note:** Explain what dependency is missing
3. **Notify Dependent Worker:** Contact worker who owns the dependency
4. **Work on Alternative:** If possible, work on other tasks while waiting
5. **Escalate if Needed:** If blocker persists >2 days, escalate to Tech Lead

**If Blocked by Technical Issue:**
1. **Update Status:** Change to "Blocked" immediately
2. **Add Note:** Describe the technical issue
3. **Research Solution:** Spend 1-2 hours researching solution
4. **Ask for Help:** Post question in team channel or ask Tech Lead
5. **Document Solution:** Once resolved, document solution for future reference

**Escalation Process:**
1. **Level 1:** Ask teammate or Tech Lead (same day)
2. **Level 2:** If no resolution in 24 hours, escalate to Tech Lead with details
3. **Level 3:** If blocker persists >2 days, escalate to Project Manager

**Escalation Template:**
```markdown
## Blocker Escalation

**Worker:** [Worker ID]
**Task:** [Task Name]
**Blocker Type:** [Dependency/Technical/Other]
**Description:** [Detailed description]
**Impact:** [How this affects timeline]
**Attempted Solutions:** [What you've tried]
**Requested Help:** [What you need]
```

---

## 19. Success Criteria

### Project Completion Criteria

- [ ] All P0 tasks completed (Critical)
- [ ] All P1 tasks completed (High)
- [ ] All automated E2E tests passing
- [ ] Code coverage ≥ 70%
- [ ] All documentation updated
- [ ] No critical bugs (P0)
- [ ] Performance targets met
- [ ] Security requirements met
- [ ] GDPR compliance verified

### Individual Task Completion Criteria

- [ ] Task status: "Completed"
- [ ] All E2E tests passing
- [ ] Code reviewed and approved
- [ ] Documentation updated
- [ ] No regressions
- [ ] Performance acceptable

---

---

## Document Review & Improvements Summary

**Last Reviewed:** 2025-01-XX  
**Reviewer:** AI Assistant (Auto)  
**Status:** ✅ Complete

### Improvements Made

1. **Fixed Table of Contents:**
   - Removed duplicate section 5 (E2E Testing Requirements)
   - Fixed section numbering (16 → 17, 17 → 18, 18 → 19)
   - Updated all section references

2. **Enhanced Status Update Instructions:**
   - Added detailed "How to Update Status" section
   - Added status update examples
   - Added status update frequency guidelines

3. **Enhanced Code Review Process:**
   - Added Pull Request requirements
   - Added PR description template
   - Added PR title format guidelines
   - Clarified review workflow

4. **Enhanced Coordination Section:**
   - Added API Contract Coordination guidelines
   - Added API Contract Template
   - Added detailed blocker handling process
   - Added escalation process with template
   - Added weekly planning agenda

5. **Enhanced E2E Testing Requirements:**
   - Added device requirements
   - Added device setup instructions
   - Added commands for running tests on specific devices
   - Added guidance for when no device is available

6. **Enhanced Progress Tracking:**
   - Added PR Link column to Progress Dashboard
   - Clarified status update format
   - Added examples

### Additional Information for Workers

**Key Additions:**
- ✅ How to update status (with examples)
- ✅ Pull Request requirements and templates
- ✅ API contract coordination process
- ✅ Blocker handling and escalation process
- ✅ Device requirements for integration tests
- ✅ Weekly planning agenda
- ✅ Code review workflow clarification

**All workers should review:**
- Section 15: Progress Tracking (status update instructions)
- Section 18: Communication & Coordination (API contracts, blockers, escalation)
- Section 6: E2E Testing Requirements (device setup)
- Section 17: Development Setup & Quick Reference (quick commands)

---

**End of Feature Assignments Document**

**Last Updated:** 2025-01-XX  
**Next Review:** Weekly

