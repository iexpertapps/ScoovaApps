# Environment Setup Instructions

## Quick Start

1. Copy the example environment file:
```bash
cp .env.example .env
```

2. Edit `.env` with your actual values (see below)

3. Run the setup script:
```bash
chmod +x scripts/setup_environment.sh
./scripts/setup_environment.sh
```

## Environment Variables

### Required Variables

```env
# API Configuration
API_BASE_URL=https://api.scoovapro.com/api/v1
```

### Optional Variables (for development)

```env
# Development API
DEV_API_BASE_URL=http://localhost:8000/api/v1

# Firebase (required for push notifications)
FIREBASE_PROJECT_ID=your-firebase-project-id
FIREBASE_API_KEY=your-firebase-api-key
FIREBASE_APP_ID_IOS=your-ios-app-id
FIREBASE_APP_ID_ANDROID=your-android-app-id

# Stripe (required for payments)
STRIPE_PUBLISHABLE_KEY=pk_test_your_publishable_key

# OAuth (required for social login)
GOOGLE_CLIENT_ID_IOS=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
GOOGLE_CLIENT_ID_ANDROID=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
APPLE_CLIENT_ID=com.scoova.app

# Environment
ENVIRONMENT=development
```

## Getting Your Configuration Values

### Firebase

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Go to Project Settings
4. Copy the configuration values

### Stripe

1. Go to [Stripe Dashboard](https://dashboard.stripe.com/)
2. Go to Developers → API keys
3. Copy the Publishable key (for testing, use test keys)

### Google OAuth

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create OAuth 2.0 credentials
3. Add iOS and Android client IDs

### Apple Sign In

1. Go to [Apple Developer Portal](https://developer.apple.com/)
2. Configure Sign in with Apple
3. Use your bundle ID as the client ID

## Notes

- Never commit `.env` file to version control
- Use different values for development, staging, and production
- Test keys are safe to use in development
- Production keys should be kept secure

