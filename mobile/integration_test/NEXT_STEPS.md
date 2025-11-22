# Next Steps - Integration Tests Setup

## ✅ Completed

1. **Fixed All Lint Errors** - All test files now compile without errors
2. **Created Test Configuration** - `test_config.dart` for centralized credential management
3. **Updated Test Credentials** - Tests now use `TestConfig` for credentials
4. **Created Documentation** - Comprehensive setup and usage guides

## 📋 Remaining Steps

### 1. Update Test Credentials

**File:** `integration_test/test_config.dart`

Update with valid test account credentials:

```dart
static const String testEmail = 'your-test-email@example.com';
static const String testPassword = 'YourTestPassword123!';
```

See `TEST_CREDENTIALS_SETUP.md` for detailed instructions.

### 2. Run Tests (Requires Device/Emulator)

Integration tests require a connected device or emulator:

```bash
# Check available devices
flutter devices

# Start an emulator (if needed)
# iOS: Open Simulator from Xcode
# Android: Start Android Studio AVD Manager

# Run all integration tests
flutter test integration_test/

# Run specific test
flutter test integration_test/auth/login_flow_test.dart

# Run smoke tests
flutter test integration_test/smoke_test/
```

### 3. Generate Coverage Report

After running tests:

```bash
# Make script executable (if not already)
chmod +x scripts/coverage_report.sh

# Generate coverage report
./scripts/coverage_report.sh
```

The script will:
- Run tests with coverage
- Generate HTML coverage report
- Highlight files below 70% coverage
- Open report in browser (macOS)

## Test Files Status

### ✅ Integration Tests (All Fixed)
- `auth/login_flow_test.dart` - ✅ No lint errors
- `reviews/anonymous_review_flow_test.dart` - ✅ No lint errors
- `subscriptions/subscription_purchase_flow_test.dart` - ✅ No lint errors
- `surveys/survey_completion_flow_test.dart` - ✅ No lint errors

### ✅ Smoke Tests (All Fixed)
- `smoke_test/auth_smoke_test.dart` - ✅ No lint errors
- `smoke_test/review_smoke_test.dart` - ✅ No lint errors
- `smoke_test/subscription_smoke_test.dart` - ✅ No lint errors
- `smoke_test/survey_smoke_test.dart` - ✅ No lint errors

## Test Configuration

### Test Credentials
- **Location:** `integration_test/test_config.dart`
- **Status:** Ready - Update with valid test account credentials
- **Documentation:** `TEST_CREDENTIALS_SETUP.md`

### Coverage Script
- **Location:** `scripts/coverage_report.sh`
- **Status:** ✅ Created and executable
- **Features:**
  - Generates HTML coverage report
  - Highlights files below 70% threshold
  - Shows total coverage percentage

## Running Tests on CI/CD

For CI/CD pipelines, ensure:

1. **Device/Emulator Available:**
   ```yaml
   # Example GitHub Actions
   - name: Setup Android Emulator
     uses: reactivecircus/android-emulator-runner@v2
     with:
       api-level: 29
   ```

2. **Test Credentials:**
   - Use environment variables or secrets
   - Never commit real credentials

3. **Run Tests:**
   ```yaml
   - name: Run Integration Tests
     run: |
       flutter test integration_test/
   ```

## Verification Checklist

Before running tests:

- [ ] Test credentials updated in `test_config.dart`
- [ ] Device/emulator connected and running
- [ ] API endpoint accessible (test/staging environment)
- [ ] Network connectivity verified
- [ ] All dependencies installed (`flutter pub get`)

## Test Execution

### Quick Test (Smoke Tests)
```bash
flutter test integration_test/smoke_test/
```

### Full Integration Tests
```bash
flutter test integration_test/
```

### Coverage Report
```bash
./scripts/coverage_report.sh
```

## Troubleshooting

### No Devices Found
- Start iOS Simulator or Android Emulator
- Verify with `flutter devices`
- Ensure device is connected via USB (for physical devices)

### Test Failures
- Verify test credentials are correct
- Check API endpoint is accessible
- Ensure test environment is running
- Check network connectivity

### Coverage Report Issues
- Ensure `lcov` is installed: `brew install lcov` (macOS)
- Verify tests completed successfully
- Check `coverage/` directory exists

## Summary

✅ **All lint errors fixed**
✅ **Test configuration created**
✅ **Documentation complete**
✅ **Tests ready to run**

**Next:** Update test credentials and run tests on a device/emulator.

