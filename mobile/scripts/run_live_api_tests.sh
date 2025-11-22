#!/bin/bash

# Run Flutter tests against live APIs
# Usage: ./scripts/run_live_api_tests.sh [test_file_or_directory]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🧪 Running Flutter tests against live APIs...${NC}"
echo ""

# Change to mobile directory if not already there
cd "$(dirname "$0")/.." || exit

# Check if Flutter is available
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter is not installed or not in PATH${NC}"
    exit 1
fi

# Get dependencies
echo -e "${YELLOW}📦 Getting Flutter dependencies...${NC}"
flutter pub get

# Set API base URL to live API (default)
API_BASE_URL=${API_BASE_URL:-"https://api.scoovapro.com/api/v1"}

echo -e "${YELLOW}🌐 Using API Base URL: ${API_BASE_URL}${NC}"
echo ""

# Build dart-define arguments for live API
DART_DEFINES="--dart-define=API_BASE_URL=$API_BASE_URL"

# Load additional environment variables from .env if it exists
if [ -f .env ]; then
    echo -e "${YELLOW}📝 Loading environment variables from .env file...${NC}"
    export $(cat .env | grep -v '^#' | xargs)
    
    if [ ! -z "$STRIPE_PUBLISHABLE_KEY" ]; then
        DART_DEFINES="$DART_DEFINES --dart-define=STRIPE_PUBLISHABLE_KEY=$STRIPE_PUBLISHABLE_KEY"
    fi
    
    if [ ! -z "$GOOGLE_CLIENT_ID" ]; then
        DART_DEFINES="$DART_DEFINES --dart-define=GOOGLE_CLIENT_ID=$GOOGLE_CLIENT_ID"
    fi
    
    if [ ! -z "$APPLE_CLIENT_ID" ]; then
        DART_DEFINES="$DART_DEFINES --dart-define=APPLE_CLIENT_ID=$APPLE_CLIENT_ID"
    fi
fi

# Run tests
if [ -z "$1" ]; then
    echo -e "${GREEN}🚀 Running all tests against live APIs...${NC}"
    echo ""
    flutter test $DART_DEFINES
else
    echo -e "${GREEN}🚀 Running specific test: $1${NC}"
    echo ""
    flutter test $DART_DEFINES "$1"
fi

echo ""
echo -e "${GREEN}✅ Tests completed!${NC}"

