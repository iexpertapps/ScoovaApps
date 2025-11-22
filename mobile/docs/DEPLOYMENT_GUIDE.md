# Scoova Mobile App - Deployment Guide

**Version:** 1.0.0  
**Last Updated:** 2025-01-XX

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Environment Setup](#environment-setup)
3. [Build Configuration](#build-configuration)
4. [iOS Deployment](#ios-deployment)
5. [Android Deployment](#android-deployment)
6. [Environment Variables](#environment-variables)
7. [Build Variants](#build-variants)
8. [Release Process](#release-process)
9. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### Required Tools
- Flutter SDK (>=3.0.0)
- Xcode (for iOS builds)
- Android Studio (for Android builds)
- CocoaPods (for iOS dependencies)
- Git

### Required Accounts
- Apple Developer Account (for iOS)
- Google Play Console Account (for Android)
- Firebase Project (for push notifications)
- Stripe Account (for payments)

---

## Environment Setup

### 1. Clone Repository
```bash
git clone <repository-url>
cd ScoovaApps/mobile
```

### 2. Install Dependencies
```bash
flutter pub get
cd ios && pod install && cd ..
```

### 3. Configure Environment Variables

Create environment-specific configuration files:

**`.env.development`**
```
API_BASE_URL=http://localhost:8000/api/v1
FIREBASE_PROJECT_ID=your-dev-project-id
STRIPE_PUBLISHABLE_KEY=pk_test_...
GOOGLE_CLIENT_ID=your-dev-client-id
APPLE_CLIENT_ID=your-dev-client-id
```

**`.env.staging`**
```
API_BASE_URL=https://staging-api.scoovapro.com/api/v1
FIREBASE_PROJECT_ID=your-staging-project-id
STRIPE_PUBLISHABLE_KEY=pk_test_...
GOOGLE_CLIENT_ID=your-staging-client-id
APPLE_CLIENT_ID=your-staging-client-id
```

**`.env.production`**
```
API_BASE_URL=https://api.scoovapro.com/api/v1
FIREBASE_PROJECT_ID=your-prod-project-id
STRIPE_PUBLISHABLE_KEY=pk_live_...
GOOGLE_CLIENT_ID=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
APPLE_CLIENT_ID=com.scoova.app
```

---

## Build Configuration

### Build Variants

The app supports three build variants:

1. **Development** - For local development and testing
2. **Staging** - For pre-production testing
3. **Production** - For app store releases

### Flutter Build Commands

**Development Build**
```bash
flutter build apk --debug --dart-define=ENV=development
flutter build ios --debug --dart-define=ENV=development
```

**Staging Build**
```bash
flutter build apk --release --dart-define=ENV=staging
flutter build ios --release --dart-define=ENV=staging
```

**Production Build**
```bash
flutter build apk --release --dart-define=ENV=production
flutter build ios --release --dart-define=ENV=production
```

---

## iOS Deployment

### 1. Configure Xcode

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select the Runner target
3. Go to **Signing & Capabilities**
4. Select your development team
5. Configure bundle identifier: `com.scoova.app`

### 2. Configure App Icons and Launch Screen

1. Add app icons to `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
2. Configure launch screen in `ios/Runner/Base.lproj/LaunchScreen.storyboard`

### 3. Build for App Store

```bash
flutter build ipa --release --dart-define=ENV=production
```

### 4. Archive and Upload

1. Open Xcode
2. Select **Product > Archive**
3. Wait for archive to complete
4. Click **Distribute App**
5. Select **App Store Connect**
6. Follow the upload wizard

### 5. App Store Connect

1. Log in to [App Store Connect](https://appstoreconnect.apple.com)
2. Create new app version
3. Upload build
4. Fill in app metadata
5. Submit for review

---

## Android Deployment

### 1. Configure Signing

Create `android/key.properties`:
```properties
storePassword=your-store-password
keyPassword=your-key-password
keyAlias=scoova
storeFile=../keystore/scoova-release.jks
```

### 2. Generate Keystore

```bash
keytool -genkey -v -keystore keystore/scoova-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias scoova
```

### 3. Build APK/AAB

**APK (for testing)**
```bash
flutter build apk --release --dart-define=ENV=production
```

**AAB (for Play Store)**
```bash
flutter build appbundle --release --dart-define=ENV=production
```

### 4. Upload to Play Store

1. Log in to [Google Play Console](https://play.google.com/console)
2. Create new app or select existing
3. Go to **Production > Create new release**
4. Upload AAB file
5. Fill in release notes
6. Submit for review

---

## Environment Variables

### Required Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `API_BASE_URL` | Backend API base URL | `https://api.scoovapro.com/api/v1` |
| `FIREBASE_PROJECT_ID` | Firebase project ID | `scoova-prod` |
| `STRIPE_PUBLISHABLE_KEY` | Stripe publishable key | `pk_live_...` |
| `GOOGLE_CLIENT_ID` | Google OAuth client ID | `536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com` |
| `APPLE_CLIENT_ID` | Apple OAuth client ID | `com.scoova.app` |

### Setting Variables

**For Flutter builds:**
```bash
flutter build apk --dart-define=API_BASE_URL=https://api.scoovapro.com/api/v1
```

**For Xcode:**
Add to `ios/Runner.xcconfig`:
```
API_BASE_URL=https://api.scoovapro.com/api/v1
```

**For Android:**
Add to `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        resValue "string", "api_base_url", "https://api.scoovapro.com/api/v1"
    }
}
```

---

## Build Variants

### Development
- Debug mode enabled
- Development API endpoint
- Logging enabled
- Hot reload available

### Staging
- Release mode
- Staging API endpoint
- Logging enabled
- TestFlight/Internal testing

### Production
- Release mode
- Production API endpoint
- Logging disabled
- App Store/Play Store

---

## Release Process

### Pre-Release Checklist

- [ ] All tests passing
- [ ] Version number updated in `pubspec.yaml`
- [ ] Changelog updated
- [ ] Environment variables configured
- [ ] App icons and screenshots ready
- [ ] Privacy policy updated
- [ ] Terms of service updated

### Release Steps

1. **Update Version**
   ```bash
   # Update version in pubspec.yaml
   version: 1.0.1+2
   ```

2. **Run Tests**
   ```bash
   flutter test
   ```

3. **Build Release**
   ```bash
   # iOS
   flutter build ipa --release
   
   # Android
   flutter build appbundle --release
   ```

4. **Upload to Stores**
   - iOS: App Store Connect
   - Android: Google Play Console

5. **Monitor Release**
   - Check crash reports
   - Monitor analytics
   - Review user feedback

---

## Troubleshooting

### Common Issues

**Build Failures**
- Clean build: `flutter clean && flutter pub get`
- Reinstall pods: `cd ios && pod install && cd ..`
- Check environment variables

**Signing Issues (iOS)**
- Verify team selection in Xcode
- Check bundle identifier matches
- Ensure certificates are valid

**Signing Issues (Android)**
- Verify keystore file exists
- Check key.properties configuration
- Ensure keystore password is correct

**API Connection Issues**
- Verify API_BASE_URL is set correctly
- Check network connectivity
- Verify SSL certificates

---

## Additional Resources

- [Flutter Deployment Documentation](https://docs.flutter.dev/deployment)
- [iOS App Store Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Google Play Policies](https://play.google.com/about/developer-content-policy/)

---

**End of Deployment Guide**

