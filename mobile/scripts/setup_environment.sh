#!/bin/bash

# Environment setup script for Scoova Mobile App
# This script helps set up the development environment

echo "🔧 Setting up Scoova Mobile App environment..."

# Check if .env.example exists, create it if not
if [ ! -f .env.example ]; then
    echo "📝 Creating .env.example file..."
    cat > .env.example << 'ENVEOF'
# API Configuration
API_BASE_URL=https://api.scoovapro.com/api/v1
DEV_API_BASE_URL=http://localhost:8000/api/v1

# Firebase Configuration
FIREBASE_PROJECT_ID=your-firebase-project-id
FIREBASE_API_KEY=your-firebase-api-key
FIREBASE_APP_ID_IOS=your-ios-app-id
FIREBASE_APP_ID_ANDROID=your-android-app-id

# Stripe Configuration
STRIPE_PUBLISHABLE_KEY=pk_test_your_publishable_key
STRIPE_SECRET_KEY=sk_test_your_secret_key

# OAuth Configuration
GOOGLE_CLIENT_ID_IOS=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
GOOGLE_CLIENT_ID_ANDROID=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com
APPLE_CLIENT_ID=com.scoova.app

# Environment
ENVIRONMENT=development
# Options: development, staging, production
ENVEOF
    echo "✅ .env.example file created."
fi

# Check if .env file exists
if [ ! -f .env ]; then
    echo "📝 Creating .env file from .env.example..."
    cp .env.example .env
    echo "✅ .env file created. Please update it with your configuration."
else
    echo "✅ .env file already exists."
fi

# Check Flutter installation
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first."
    exit 1
fi

echo "✅ Flutter is installed: $(flutter --version | head -n 1)"

# Get dependencies
echo "📦 Installing Flutter dependencies..."
flutter pub get

# Check if Firebase is configured
if [ ! -f "ios/Runner/GoogleService-Info.plist" ]; then
    echo "⚠️  iOS Firebase configuration not found. Please add GoogleService-Info.plist to ios/Runner/"
fi

if [ ! -f "android/app/google-services.json" ]; then
    echo "⚠️  Android Firebase configuration not found. Please add google-services.json to android/app/"
fi

echo ""
echo "✅ Environment setup complete!"
echo ""
echo "Next steps:"
echo "  1. Update .env file with your configuration"
echo "  2. Add Firebase configuration files (iOS and Android)"
echo "  3. Run: flutter pub run build_runner build --delete-conflicting-outputs"
echo "  4. Run: flutter run"

