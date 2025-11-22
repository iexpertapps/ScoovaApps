#!/bin/bash

# Run Flutter app with environment variables
# Usage: ./scripts/run_with_env.sh [device]

# Load environment variables from .env file if it exists
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
fi

# Set defaults if not provided
API_BASE_URL=${API_BASE_URL:-"https://api.scoovapro.com/api/v1"}
STRIPE_PUBLISHABLE_KEY=${STRIPE_PUBLISHABLE_KEY:-""}
GOOGLE_CLIENT_ID=${GOOGLE_CLIENT_ID:-""}
APPLE_CLIENT_ID=${APPLE_CLIENT_ID:-"com.scoova.app"}

# Build dart-define arguments
DART_DEFINES="--dart-define=API_BASE_URL=$API_BASE_URL"

if [ ! -z "$STRIPE_PUBLISHABLE_KEY" ]; then
    DART_DEFINES="$DART_DEFINES --dart-define=STRIPE_PUBLISHABLE_KEY=$STRIPE_PUBLISHABLE_KEY"
fi

if [ ! -z "$GOOGLE_CLIENT_ID" ]; then
    DART_DEFINES="$DART_DEFINES --dart-define=GOOGLE_CLIENT_ID=$GOOGLE_CLIENT_ID"
fi

if [ ! -z "$APPLE_CLIENT_ID" ]; then
    DART_DEFINES="$DART_DEFINES --dart-define=APPLE_CLIENT_ID=$APPLE_CLIENT_ID"
fi

# Run Flutter
if [ -z "$1" ]; then
    echo "🚀 Running Flutter app with environment variables..."
    flutter run $DART_DEFINES
else
    echo "🚀 Running Flutter app on $1 with environment variables..."
    flutter run -d "$1" $DART_DEFINES
fi

