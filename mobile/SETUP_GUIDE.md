# Scoova Mobile App - Setup Guide

Complete setup guide for the Scoova mobile application.

## Prerequisites

- Flutter SDK 3.16.0 or higher
- Dart SDK 3.0.0 or higher
- Xcode (for iOS development)
- Android Studio (for Android development)
- Firebase account
- Stripe account (for payments)

## 1. Code Generation

### Generate .g.dart Files

Run the code generation script:

```bash
# Make script executable
chmod +x scripts/generate_code.sh

# Run code generation
./scripts/generate_code.sh
```

Or manually:

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate:
- `*.g.dart` files for models (JSON serialization)
- `*.g.dart` files for API services (Retrofit)
- `injection.config.dart` (Dependency injection)

## 2. Environment Configuration

### Create .env File

```bash
# Copy example file
cp .env.example .env

# Edit .env with your configuration
nano .env  # or use your preferred editor
```

### Required Environment Variables

```env
# API Configuration
API_BASE_URL=https://api.scoovapro.com/api/v1

# Firebase Configuration
FIREBASE_PROJECT_ID=your-firebase-project-id
FIREBASE_API_KEY=your-firebase-api-key

# Stripe Configuration
STRIPE_PUBLISHABLE_KEY=pk_test_your_key

# OAuth Configuration
GOOGLE_CLIENT_ID_IOS=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
GOOGLE_CLIENT_ID_ANDROID=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
```

## 3. Firebase Setup

### iOS Configuration

1. Download `GoogleService-Info.plist` from Firebase Console
2. Place it in `ios/Runner/GoogleService-Info.plist`
3. Add to Xcode project (if not automatically added)

### Android Configuration

1. Download `google-services.json` from Firebase Console
2. Place it in `android/app/google-services.json`
3. Ensure `google-services` plugin is in `android/build.gradle`

### Firebase Console Setup

1. Create a new Firebase project
2. Add iOS app (Bundle ID: `com.scoova.app`)
3. Add Android app (Package name: `com.scoova.app`)
4. Enable Cloud Messaging (FCM)
5. Download configuration files

## 4. iOS Platform Setup

### Deep Linking

Deep linking is already configured in `Info.plist`:
- URL Schemes: `scoova`, `scoovapro`
- Universal Links: `app.scoovapro.com`, `www.scoovapro.com`

### Push Notifications (APNS)

1. Generate APNS certificate in Apple Developer Portal
2. Upload to Firebase Console
3. Configure in Xcode:
   - Enable Push Notifications capability
   - Enable Background Modes → Remote notifications

### Sign in with Apple

1. Enable Sign in with Apple in Xcode
2. Configure in Apple Developer Portal
3. Add capability in Xcode

### Location Services

Location permissions are configured in `Info.plist`:
- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysAndWhenInUseUsageDescription`

## 5. Android Platform Setup

### Deep Linking

Deep linking is configured in `AndroidManifest.xml`:
- URL Schemes: `scoova`, `scoovapro`
- App Links: `app.scoovapro.com`, `www.scoovapro.com`

### Push Notifications (FCM)

1. Add `google-services.json` (see Firebase Setup)
2. FCM is automatically configured via Firebase SDK

### Google Sign-In

1. Create OAuth 2.0 credentials in Google Cloud Console
2. Add SHA-1 fingerprint to Firebase Console
3. Configure in `AndroidManifest.xml` (if needed)

### Location Services

Location permissions are configured in `AndroidManifest.xml`:
- `ACCESS_FINE_LOCATION`
- `ACCESS_COARSE_LOCATION`

## 6. Backend API Setup

### Required Endpoints

The following endpoints must be implemented in the backend:

1. **Push Notification Device Registration** (4 endpoints)
   - `POST /notifications/devices/register/`
   - `PATCH /notifications/devices/{device_id}/`
   - `DELETE /notifications/devices/{device_id}/unregister/`
   - `GET /notifications/devices/`

2. **Anonymous Review Submission** (1 endpoint)
   - `POST /reviews/anonymous/`

3. **Location-Based Search** (2 endpoints)
   - `GET /schools/nearby/`
   - `GET /schools/` (enhanced with location)

4. **Deep Linking** (2 endpoints)
   - `GET /app/deep-link/validate/`
   - `POST /app/deep-link/process/`

See `BACKEND_API_UPDATES.md` for detailed specifications.

### Backend Implementation

Backend code has been created in:
- `backend/notifications/` - Device registration
- `backend/reviews/` - Anonymous reviews
- `backend/schools/` - Location-based search
- `backend/app_deep_linking/` - Deep linking

## 7. Running the App

### Development

```bash
# Get dependencies
flutter pub get

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Run on iOS
flutter run -d ios

# Run on Android
flutter run -d android
```

### Build for Production

```bash
# iOS
flutter build ios --release

# Android
flutter build apk --release
# or
flutter build appbundle --release
```

## 8. Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/domain/models/user_model_test.dart
```

## 9. Troubleshooting

### Code Generation Issues

If build_runner fails:
1. Clean build: `flutter clean`
2. Get dependencies: `flutter pub get`
3. Delete generated files: `find . -name "*.g.dart" -delete`
4. Regenerate: `flutter pub run build_runner build --delete-conflicting-outputs`

### Firebase Issues

- Ensure configuration files are in correct locations
- Check Firebase project settings
- Verify package name / bundle ID matches Firebase

### Deep Linking Issues

- Test with: `adb shell am start -W -a android.intent.action.VIEW -d "scoova://school/123" com.scoova.app`
- Check URL schemes in Info.plist / AndroidManifest.xml
- Verify universal links domain verification

### Location Issues

- Check permissions in Info.plist / AndroidManifest.xml
- Test on physical device (simulator may not support location)
- Verify location services are enabled on device

## 10. Next Steps

1. ✅ Code generation complete
2. ✅ Environment configured
3. ✅ Firebase setup
4. ✅ Platform configuration
5. ⏳ Backend APIs implementation
6. ⏳ Testing
7. ⏳ Deployment

## Support

For issues or questions:
- Check `IMPLEMENTATION_SUMMARY.md`
- Review `BACKEND_API_UPDATES.md`
- See project documentation in root directory

