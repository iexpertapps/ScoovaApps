#!/bin/bash

# Integration Tests Runner Script
# Runs all integration tests and generates reports

set -e

echo "=========================================="
echo "Scoova Mobile - Integration Tests"
echo "=========================================="
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if integration_test directory exists
if [ ! -d "integration_test" ]; then
    echo -e "${YELLOW}Warning: integration_test directory not found${NC}"
    exit 1
fi

# Run all integration tests
echo "Running integration tests..."
echo ""

# Run tests sequentially
flutter test integration_test/app_test.dart
flutter test integration_test/auth/login_flow_test.dart
flutter test integration_test/reviews/anonymous_review_flow_test.dart
flutter test integration_test/subscriptions/subscription_purchase_flow_test.dart
flutter test integration_test/surveys/survey_completion_flow_test.dart

echo ""
echo "=========================================="
echo "Running Smoke Tests"
echo "=========================================="
echo ""

flutter test integration_test/smoke_test/auth_smoke_test.dart
flutter test integration_test/smoke_test/review_smoke_test.dart
flutter test integration_test/smoke_test/subscription_smoke_test.dart
flutter test integration_test/smoke_test/survey_smoke_test.dart

echo ""
echo -e "${GREEN}✓ All integration tests completed${NC}"
echo ""

