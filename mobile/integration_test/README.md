# Scoova Mobile - Integration Tests & Smoke Tests

## Overview

This directory contains **production-ready integration tests** and **smoke tests** for the Scoova mobile platform. All tests use **live APIs only** - no mocks or stubs.

## Test Structure

```
integration_test/
├── auth/
│   └── auth_flow_test.dart          # Complete auth flow tests
├── reviews/
│   └── anonymous_review_flow_test.dart  # Anonymous review submission tests
├── subscriptions/
│   └── subscription_purchase_flow_test.dart  # Stripe payment tests
├── surveys/
│   └── survey_completion_flow_test.dart  # Survey completion tests
├── smoke_test/
│   ├── auth_smoke_test.dart         # Minimal auth flow
│   ├── review_smoke_test.dart       # Minimal review flow
│   ├── subscription_smoke_test.dart  # Minimal subscription flow
│   └── survey_smoke_test.dart       # Minimal survey flow
├── test_config.dart                  # Test configuration & credentials
├── coverage_report.sh               # Coverage report script
└── README.md                        # This file
```

## Test Philosophy

### Integration Tests
- **Full end-to-end flows** simulating real user interactions
- **Live API calls** to production/staging backend
- **BLoC/ViewModel state verification** after API responses
- **Error handling** for network failures, invalid inputs, API errors
- **Async flow management** with proper `await` and `pumpAndSettle()`

### Smoke Tests
- **Minimal journeys** to confirm critical flows work
- **Quick validation** of core functionality
- **Fast execution** for CI/CD pipelines

## Running Tests

### Run All Integration Tests
```bash
flutter test integration_test/
```

### Run Specific Module Tests
```bash
# Auth tests
flutter test integration_test/auth/

# Review tests
flutter test integration_test/reviews/

# Subscription tests
flutter test integration_test/subscriptions/

# Survey tests
flutter test integration_test/surveys/
```

### Run Smoke Tests
```bash
flutter test integration_test/smoke_test/
```

### Run with Coverage
```bash
./integration_test/coverage_report.sh
```

## Test Configuration

Edit `test_config.dart` to configure:
- Test user credentials
- API base URLs
- Test data (school IDs, survey IDs, etc.)
- Timeout durations

## Critical Flows Tested

### 1. AuthModule (`auth/auth_flow_test.dart`)
- ✅ Email/Password Login (Success & Error)
- ✅ Google Sign-In (OAuth flow)
- ✅ Apple Sign-In (OAuth flow)
- ✅ Client-side validation
- ✅ Network error handling
- ✅ Token refresh flow

### 2. ReviewModule (`reviews/anonymous_review_flow_test.dart`)
- ✅ Anonymous review submission (Short Form)
- ✅ Anonymous review submission (Long Form)
- ✅ People reviews (only one form type)
- ✅ Rate limiting (5 reviews/hour)
- ✅ Auto-create school profile
- ✅ Network error handling

### 3. SubscriptionModule (`subscriptions/subscription_purchase_flow_test.dart`)
- ✅ Load subscription plans
- ✅ Plan selection (Monthly vs Yearly)
- ✅ Stripe payment integration
- ✅ Payment success flow
- ✅ Payment failure handling
- ✅ Network error handling

### 4. SurveyModule (`surveys/survey_completion_flow_test.dart`)
- ✅ Load survey via deep link
- ✅ Complete survey form (all field types)
- ✅ Submit survey response
- ✅ "Join Scoova" flow after submission
- ✅ Validation errors
- ✅ Network error handling

## Clean Architecture Compliance

All tests follow Clean Architecture principles:

1. **Trigger flows via BLoC/ViewModel** - Tests interact with UI, which triggers BLoC events
2. **Verify BLoC/ViewModel states** - Tests verify state changes after API calls
3. **No business logic in UI** - Tests don't directly call repositories or use cases
4. **API calls through UseCases/Repositories** - All API calls go through the domain layer

## Live API Requirements

### Base URL
- **Production**: `https://scoovapro-production.up.railway.app/api/v1`
- **Development**: `http://localhost:8000/api/v1`

### Required Endpoints
All tests use live endpoints from `API_COLLECTION.md`:
- `POST /auth/login/` - Email/Password login
- `POST /auth/oauth/google/` - Google OAuth
- `POST /auth/oauth/apple/` - Apple OAuth
- `POST /reviews/anonymous/` - Anonymous review submission
- `GET /subscriptions/tiers/` - Get subscription plans
- `POST /subscriptions/purchase/` - Purchase subscription
- `GET /surveys/{id}/` - Get survey
- `POST /surveys/{id}/submit-response/` - Submit survey

## Error Handling

Tests verify graceful error handling for:
- **Network failures** - Timeout, connection errors
- **Invalid inputs** - Client-side validation
- **API errors** - 400, 401, 403, 404, 500 responses
- **Rate limiting** - 429 Too Many Requests

## Async Flow Management

All tests use proper async handling:
```dart
// Wait for API response
await tester.pumpAndSettle(const Duration(seconds: 10));

// Verify BLoC state after API call
final state = authBloc.state;
expect(state, isA<AuthAuthenticated>());
```

## Coverage Report

Run the coverage report script:
```bash
./integration_test/coverage_report.sh
```

The script will:
1. Run `flutter test --coverage`
2. Generate HTML coverage report
3. Identify files with <70% coverage
4. Display summary statistics

## Best Practices

1. **Always use live APIs** - No mocks or stubs
2. **Verify BLoC states** - Check state after API calls
3. **Handle async properly** - Use `pumpAndSettle()` with appropriate timeouts
4. **Test error cases** - Network failures, invalid inputs, API errors
5. **Clean up after tests** - Logout, reset state in `tearDownAll()`
6. **Use TestConfig** - Centralize test credentials and configuration

## Troubleshooting

### Tests Fail with Network Errors
- Check internet connection
- Verify API base URL in `test_config.dart`
- Check if backend is running and accessible

### Tests Fail with Authentication Errors
- Update test credentials in `test_config.dart`
- Verify test user account exists and is active

### Tests Timeout
- Increase timeout duration in `test_config.dart`
- Check network latency
- Verify backend response times

### BLoC States Not Found
- Ensure BLoC is properly registered in dependency injection
- Check BLoC state class names match actual implementation
- Verify BLoC events are properly dispatched

## CI/CD Integration

These tests are designed to run in CI/CD pipelines:

```yaml
# Example GitHub Actions
- name: Run Integration Tests
  run: |
    flutter test integration_test/
    
- name: Generate Coverage Report
  run: |
    ./integration_test/coverage_report.sh
```

## Notes

- **No mocks/stubs** - All tests hit live endpoints
- **Deterministic** - Tests wait for async operations to complete
- **Safe** - Tests use test accounts and don't modify production data
- **Comprehensive** - Tests cover success, failure, and error scenarios

## Support

For issues or questions:
- Check test logs for detailed error messages
- Verify API endpoints are accessible
- Review `API_COLLECTION.md` for endpoint specifications
- Check BLoC/ViewModel implementations match test expectations
