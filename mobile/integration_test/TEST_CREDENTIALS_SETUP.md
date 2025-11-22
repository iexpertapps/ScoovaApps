# Test Credentials Setup

## Overview

Integration tests use live APIs and require valid test account credentials. Update the test credentials in `test_config.dart` before running tests.

## Configuration File

**Location:** `integration_test/test_config.dart`

## Required Credentials

### 1. Test User Account (for Login Tests)

```dart
static const String testEmail = 'your-test-email@example.com';
static const String testPassword = 'YourTestPassword123!';
```

**Requirements:**
- Valid account in test/staging environment
- Account should have appropriate permissions
- Password must meet security requirements

### 2. Invalid Credentials (for Error Testing)

```dart
static const String invalidEmail = 'invalid@example.com';
static const String invalidPassword = 'WrongPassword123!';
```

These are used to test error handling - they should NOT be valid credentials.

## Setup Instructions

1. **Create Test Account:**
   - Register a test account in your test/staging environment
   - Ensure the account has necessary permissions

2. **Update TestConfig:**
   - Open `integration_test/test_config.dart`
   - Update `testEmail` and `testPassword` with your test account credentials
   - Save the file

3. **Verify API Endpoint:**
   - Ensure `apiBaseUrl` points to the correct environment
   - Production: `https://api.scoovapro.com/api/v1`
   - Development: `http://localhost:8000/api/v1`

## Security Notes

⚠️ **IMPORTANT:**
- Never commit real production credentials to version control
- Use test/staging environment credentials only
- Consider using environment variables for sensitive credentials
- Add `test_config.dart` to `.gitignore` if it contains sensitive data

## Environment Variables (Alternative)

For CI/CD or more secure setups, you can use environment variables:

```dart
static String get testEmail => 
    const String.fromEnvironment('TEST_EMAIL', defaultValue: 'test@example.com');

static String get testPassword => 
    const String.fromEnvironment('TEST_PASSWORD', defaultValue: 'TestPassword123!');
```

Then run tests with:
```bash
flutter test integration_test/ --dart-define=TEST_EMAIL=your-email@example.com --dart-define=TEST_PASSWORD=YourPassword123!
```

## Test Data

### Test School Data
- `testSchoolName`: Name of a test school for review submission tests
- `testSchoolId`: Will be populated from API response (can be left empty)

### Test Survey Data
- `testSurveyId`: Survey ID for survey completion tests
- `testSurveyToken`: Survey invitation token (from deep link)

## Running Tests

After updating credentials:

```bash
# Run all integration tests
flutter test integration_test/

# Run specific test
flutter test integration_test/auth/login_flow_test.dart

# Run smoke tests
flutter test integration_test/smoke_test/
```

## Troubleshooting

### Authentication Failures
- Verify test account credentials are correct
- Check if account is active in test environment
- Ensure API endpoint is accessible

### Rate Limiting
- Review submission tests may hit rate limits (5 reviews/hour)
- Use different device IDs for multiple test runs
- Consider using test accounts with higher rate limits

### Network Errors
- Verify API endpoint is accessible
- Check network connectivity
- Ensure test environment is running

