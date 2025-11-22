# Test Credentials Updated

## ✅ Configuration Complete

Test credentials and API URLs have been updated with production values.

## Updated Configuration

### API URLs
- **Backend URL:** `https://scoovapro-production.up.railway.app/api/v1`
- **Frontend URL:** `https://scoova-pro.vercel.app/`

### Test Credentials

#### User Account
- **Email:** `iamsyedzia@gmail.com`
- **Password:** `Sadaat@81`

#### Admin Account
- **Email:** `admin@scoovapro.com`
- **Password:** `admin123`

## Files Updated

1. ✅ `integration_test/test_config.dart` - Test credentials and API URLs
2. ✅ `lib/core/di/injection.dart` - Dio base URL
3. ✅ `lib/core/network/api_client.dart` - API client base URL
4. ✅ `lib/core/config/app_config.dart` - App config default API URL
5. ✅ `lib/core/constants/app_constants.dart` - Constants base URL

## Ready to Run Tests

All tests are now configured with production credentials and backend URL.

### Run Tests

```bash
# Ensure device/emulator is connected
flutter devices

# Run all integration tests
flutter test integration_test/

# Run specific test
flutter test integration_test/auth/login_flow_test.dart

# Run smoke tests
flutter test integration_test/smoke_test/
```

## Important Notes

⚠️ **Production Environment:**
- Tests will hit the **production backend** at `https://scoovapro-production.up.railway.app/api/v1`
- Use test accounts carefully to avoid affecting production data
- Review submissions may be rate-limited (5 reviews/hour per device)

⚠️ **Security:**
- Credentials are stored in `test_config.dart`
- Consider using environment variables for CI/CD
- Never commit sensitive credentials to version control

## Test Account Usage

### User Account (`iamsyedzia@gmail.com`)
- Used for: Login tests, review submission tests, subscription tests
- Permissions: Standard user permissions

### Admin Account (`admin@scoovapro.com`)
- Used for: Admin-specific tests (if needed)
- Permissions: Admin permissions

## Next Steps

1. ✅ Credentials updated
2. ✅ API URLs configured
3. ⏭️ Connect device/emulator
4. ⏭️ Run tests: `flutter test integration_test/`
5. ⏭️ Generate coverage: `./scripts/coverage_report.sh`

