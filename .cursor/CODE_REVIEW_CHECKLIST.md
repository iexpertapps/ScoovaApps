# Code Review Checklist - .cursorrules Compliance

This checklist ensures all code changes comply with `.cursorrules` requirements. Use this during code reviews to verify compliance.

## Key Principles Compliance

### Anonymous Reviews
- [ ] Reviews are completely anonymous (no user tracking)
- [ ] Anonymous review endpoint uses `@permission_classes([AllowAny])`
- [ ] Reviews created with `is_anonymous=True` flag
- [ ] No user account linkage in review creation
- [ ] Rate limiting implemented (5 reviews/hour per device/IP)

### Moderation Required
- [ ] All reviews start with `status='pending'`
- [ ] UI informs users about moderation requirement
- [ ] Admin moderation workflow exists
- [ ] Moderation SLA mentioned (2 days)

### No Edit/Delete for Users
- [ ] No `updateReview()` or `deleteReview()` methods in user-facing repository interfaces
- [ ] No edit/delete UI components for regular users
- [ ] No user-facing edit/delete endpoints in API routes
- [ ] Admin-only endpoints clearly documented

### Subscription-Based
- [ ] Subscription system supports individual and institution tiers
- [ ] Subscription plans support monthly and yearly billing
- [ ] Review content properly gated for non-subscribers
- [ ] Subscription CTA components for locked content

### GDPR Compliance
- [ ] No sensitive data stored client-side unnecessarily
- [ ] Backend infrastructure in UK region
- [ ] Privacy considerations in anonymous review flow

## Common Patterns Compliance

### Anonymous Reviews
- [ ] No authentication required for anonymous endpoint
- [ ] Rate limiting: 5 reviews/hour per device/IP
- [ ] Rate limit error returns 429 status code
- [ ] Clear error message for rate limit exceeded

### People Reviews
- [ ] People reviews can only use short form (validated)
- [ ] Backend validation prevents long form for people reviews
- [ ] Frontend validation in multiple layers (validator, use case, UI)
- [ ] UI forces 'short' form for people reviews
- [ ] Error message: "People reviews can only use short form"

### School Subscriptions
- [ ] Separate "Institution" tier from "Individual" tier
- [ ] Subscription plans have `type: 'institution'` or `type: 'individual'`
- [ ] Backend handles institution tier separately

### Review Moderation
- [ ] All reviews start as `status='pending'`
- [ ] Review entity defaults to `status: 'pending'`
- [ ] Admin can approve/reject/remove reviews
- [ ] Moderation actions logged for audit

### Location Search
- [ ] Location search requires latitude and longitude
- [ ] Coordinates validated (lat: -90 to 90, lon: -180 to 180)
- [ ] Distance returned in response (`distance_km`, `distance_miles`)
- [ ] PostGIS used for accurate distance calculation
- [ ] Distance displayed in formatted string

## Backend-Specific Checks

### Django REST Framework
- [ ] Use `@api_view(['POST'])` decorator
- [ ] Proper permission classes (`AllowAny` for anonymous endpoints)
- [ ] Consistent response format: `{'success': true, 'message': ..., 'data': ...}`
- [ ] Proper HTTP status codes
- [ ] Error responses follow standard format

### Rate Limiting
- [ ] Rate limiting implemented using Django cache
- [ ] Rate limit key format: `anonymous_review_limit:{identifier}`
- [ ] Rate limit window: 1 hour (3600 seconds)
- [ ] Rate limit: 5 reviews per hour
- [ ] Returns 429 status code when exceeded

### Validation
- [ ] Serializer validation for input data
- [ ] View-level validation for business rules (e.g., people reviews)
- [ ] People reviews validation: reject if `person` and `review_form == 'long'`
- [ ] Clear error messages for validation failures

### API Routes
- [ ] No user-facing edit/delete endpoints in `urls_mobile.py`
- [ ] Admin-only endpoints clearly marked in documentation
- [ ] RESTful URL patterns followed
- [ ] Proper HTTP verbs used (GET, POST, PATCH, DELETE)

## Mobile-Specific Checks

### Clean Architecture
- [ ] Domain layer has no external dependencies
- [ ] Repository interfaces in domain layer
- [ ] Use cases in domain layer (pure business logic)
- [ ] Data layer implements domain interfaces
- [ ] Presentation layer depends on domain layer

### Review Validation
- [ ] `ReviewValidator` class exists and validates people reviews
- [ ] Use case validates people reviews cannot use long form
- [ ] UI enforces short form for people reviews
- [ ] Multiple validation layers (defense-in-depth)

### Repository Pattern
- [ ] Repository interface in domain layer
- [ ] No `updateReview()` or `deleteReview()` in user-facing repositories
- [ ] Repository implementation in data layer
- [ ] Proper error handling (Result/Either pattern)

### API Service
- [ ] Retrofit/Chopper API service definitions
- [ ] Anonymous review endpoint: `POST /reviews/anonymous/`
- [ ] API service may have update/delete, but repository should not expose them
- [ ] Proper error handling and response parsing

### Location Search
- [ ] Use case validates coordinates
- [ ] Distance displayed in formatted string
- [ ] Proper error handling for invalid coordinates
- [ ] Distance calculation uses backend response

### Design System
- [ ] Uses Scoova Design System v2.5 tokens
- [ ] No inline styling (colors, spacing, typography)
- [ ] Component-driven architecture
- [ ] Proper use of design tokens

### Subscription System
- [ ] Subscription entities support individual and institution types
- [ ] Monthly and yearly billing cycles supported
- [ ] Stripe integration for payments
- [ ] Subscription status properly checked

## Documentation Checks

### API Documentation
- [ ] Admin-only endpoints clearly marked
- [ ] Edit/delete endpoints documented as admin-only
- [ ] Anonymous review endpoint properly documented
- [ ] Rate limiting documented
- [ ] People review validation documented

### Code Comments
- [ ] Comments reference `.cursorrules` where applicable
- [ ] Business rules explained in code
- [ ] Validation logic documented
- [ ] Rate limiting logic documented

## Testing Checks

### Unit Tests
- [ ] Unit tests for business logic (use cases, validators)
- [ ] Test people review validation (reject long form)
- [ ] Test rate limiting logic
- [ ] Test location search validation

### Integration Tests
- [ ] Integration tests for anonymous review flow
- [ ] Test rate limiting behavior
- [ ] Test people review validation in API
- [ ] Test location search with coordinates

## Security Checks

- [ ] Input validation on all user inputs
- [ ] Rate limiting for anonymous endpoints
- [ ] No sensitive data in client-side storage
- [ ] Proper authentication/authorization checks
- [ ] GDPR compliance considerations

## Error Handling Checks

- [ ] Consistent error response format
- [ ] Proper HTTP status codes
- [ ] User-friendly error messages
- [ ] Error handling in all layers (UI, use case, repository, API)

## Quick Reference

**Critical Rules:**
1. ✅ Anonymous reviews: No auth, rate limited, no user tracking
2. ✅ People reviews: Short form only (validate in backend and frontend)
3. ✅ No edit/delete for users (only admin)
4. ✅ All reviews start as pending
5. ✅ Location search requires lat/long

**Files to Check:**
- Backend: `backend/reviews/views_anonymous.py`, `backend/reviews/utils.py`
- Mobile: `mobile/lib/core/validation/review_validator.dart`, `mobile/lib/features/reviews/`
- API Docs: `API_COLLECTION.md`
- Rules: `.cursorrules`

---

**Last Updated:** 2025-01-XX  
**Reviewer:** Use this checklist for all code reviews to ensure `.cursorrules` compliance

