# Scoova Mobile App

Flutter mobile application for iOS and Android.

## Architecture

This app follows Clean Architecture + MVVM pattern with feature-based modules.

**📖 For detailed development workflow, see [FLUTTER_WORKFLOW.md](./FLUTTER_WORKFLOW.md)**

## Project Structure

```
lib/
├── core/                    # Core infrastructure
│   ├── di/                  # Dependency injection
│   ├── network/             # API client
│   ├── storage/             # Local storage
│   ├── theme/               # App theming
│   ├── tokens/              # Token management
│   ├── error_handling/      # Error handling
│   └── router/              # Navigation
├── domain/                   # Domain models
│   └── models/              # Data models
├── data/                     # Data layer
│   └── api_services/        # API services
└── features/                # Feature modules
    ├── auth/                 # Authentication
    ├── dashboard/            # Dashboard
    ├── schools/              # Schools
    ├── people/               # People
    ├── surveys/              # Surveys
    ├── subscriptions/        # Subscriptions
    ├── admin/                # Admin
    └── profile/              # User profile
```

## Setup

1. Install Flutter dependencies:
```bash
flutter pub get
```

2. Generate code (models, API services):
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

3. Run the app:
```bash
flutter run
```

## Testing

Run tests:
```bash
flutter test
```

## Building

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## CI/CD

The project uses GitHub Actions for CI/CD and Fastlane for deployment.

### Fastlane

Build and upload iOS:
```bash
fastlane ios build_and_upload
```

Build and upload Android:
```bash
fastlane android build_and_upload
```

## Environment Variables

Create a `.env` file in the root directory:
```
API_BASE_URL=https://api.scoovapro.com/api/v1
```

## Dependencies

Key dependencies:
- `flutter_bloc` - State management
- `dio` - HTTP client
- `retrofit` - API client generation
- `go_router` - Navigation
- `flutter_secure_storage` - Secure storage
- `get_it` - Dependency injection

## License

Copyright © 2025 Scoova

