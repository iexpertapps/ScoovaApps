# Google Authentication Configuration

## Google OAuth Client ID

**Current Client ID:**
```
536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
```

## Configuration

The Google Client ID is configured via the `GOOGLE_CLIENT_ID` environment variable, which is passed as a Dart define during build/run.

### Usage in Code

The client ID is accessed via `AppConfig.googleClientId` in:
- `lib/core/config/app_config.dart`
- `lib/features/auth/data/datasources/auth_remote_datasource.dart`

### Setting the Client ID

**For Flutter Run:**
```bash
flutter run --dart-define=GOOGLE_CLIENT_ID=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
```

**For Flutter Build:**
```bash
flutter build apk --dart-define=GOOGLE_CLIENT_ID=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
```

**Using Environment Variable:**
```bash
export GOOGLE_CLIENT_ID="536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com"
flutter run
```

**Using Scripts:**
```bash
# The setup script includes this client ID
./scripts/setup_environment.sh

# Run with environment
./scripts/run_with_env.sh
```

## Platform-Specific Notes

### Android
- The same client ID can be used for Android
- Ensure the SHA-1 fingerprint is added to the OAuth client in Google Cloud Console
- See `SHA1_FINGERPRINT_GUIDE.md` for instructions on getting the SHA-1 fingerprint

### iOS
- The same client ID can be used for iOS if configured in Google Cloud Console
- Alternatively, create a separate iOS OAuth client if needed
- Configure in Xcode if using separate client IDs

## Verification

To verify the client ID is being used:

1. Check `AppConfig.googleClientId` value at runtime
2. Test Google Sign-In functionality
3. Verify in Google Cloud Console that the client ID matches

## Important Notes

- The client ID is passed at build/run time, not hardcoded in the app
- Different client IDs can be used for development, staging, and production
- Never commit actual client IDs to version control (use environment variables)
- The client ID must be registered in Google Cloud Console with the correct package name/bundle ID

---

**Last Updated:** Configuration updated with production client ID

