#!/bin/bash

# Coverage Report Script for Scoova Mobile App
# Generates test coverage report and highlights files below 70% threshold

set -e

echo "=========================================="
echo "Scoova Mobile - Test Coverage Report"
echo "=========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Coverage threshold (70%)
THRESHOLD=70

# Create coverage directory if it doesn't exist
mkdir -p coverage

# Run tests with coverage
echo "Running Flutter tests with coverage..."
flutter test --coverage

# Check if lcov is installed
if ! command -v lcov &> /dev/null; then
    echo -e "${YELLOW}Warning: lcov is not installed. Installing...${NC}"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        brew install lcov
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        sudo apt-get update && sudo apt-get install -y lcov
    fi
fi

# Generate HTML report
echo ""
echo "Generating HTML coverage report..."
lcov --remove coverage/lcov.info \
    'lib/**/*.g.dart' \
    'lib/**/*.freezed.dart' \
    'lib/**/*.mocks.dart' \
    'lib/**/*_test.dart' \
    'test/**' \
    'integration_test/**' \
    -o coverage/lcov_cleaned.info

genhtml coverage/lcov_cleaned.info -o coverage/html

echo ""
echo "=========================================="
echo "Coverage Report Generated"
echo "=========================================="
echo ""

# Parse coverage data and find files below threshold
echo "Checking files below ${THRESHOLD}% coverage threshold..."
echo ""

# Extract coverage percentage from lcov.info
UNDER_THRESHOLD=0
TOTAL_FILES=0

# Parse lcov.info to find files with low coverage
while IFS= read -r line; do
    if [[ $line == SF:* ]]; then
        FILE_PATH="${line#SF:}"
        TOTAL_FILES=$((TOTAL_FILES + 1))
    elif [[ $line == LF:* ]]; then
        LINES_FOUND="${line#LF:}"
    elif [[ $line == LH:* ]]; then
        LINES_HIT="${line#LH:}"
        
        if [ -n "$FILE_PATH" ] && [ -n "$LINES_FOUND" ] && [ "$LINES_FOUND" -gt 0 ]; then
            # Calculate coverage percentage
            COVERAGE=$(echo "scale=2; ($LINES_HIT * 100) / $LINES_FOUND" | bc)
            COVERAGE_INT=$(echo "$COVERAGE" | cut -d. -f1)
            
            # Check if below threshold
            if [ "$COVERAGE_INT" -lt "$THRESHOLD" ]; then
                UNDER_THRESHOLD=$((UNDER_THRESHOLD + 1))
                
                # Color code based on coverage
                if [ "$COVERAGE_INT" -lt 50 ]; then
                    COLOR=$RED
                elif [ "$COVERAGE_INT" -lt 70 ]; then
                    COLOR=$YELLOW
                else
                    COLOR=$GREEN
                fi
                
                echo -e "${COLOR}⚠️  ${FILE_PATH#lib/}${NC}"
                echo -e "   Coverage: ${COLOR}${COVERAGE}%${NC} (${LINES_HIT}/${LINES_FOUND} lines)"
                echo ""
            fi
        fi
        
        # Reset for next file
        FILE_PATH=""
        LINES_FOUND=""
        LINES_HIT=""
    fi
done < coverage/lcov_cleaned.info

# Calculate total coverage
TOTAL_COVERAGE=$(lcov --summary coverage/lcov_cleaned.info 2>&1 | grep "lines.*:" | awk '{print $2}' | sed 's/%//')

echo "=========================================="
echo "Summary"
echo "=========================================="
echo "Total Files Analyzed: $TOTAL_FILES"
echo "Files Below ${THRESHOLD}%: $UNDER_THRESHOLD"
echo ""

if [ -n "$TOTAL_COVERAGE" ]; then
    TOTAL_COVERAGE_INT=$(echo "$TOTAL_COVERAGE" | cut -d. -f1)
    
    if [ "$TOTAL_COVERAGE_INT" -ge "$THRESHOLD" ]; then
        echo -e "Overall Coverage: ${GREEN}${TOTAL_COVERAGE}%${NC} ✅"
else
        echo -e "Overall Coverage: ${RED}${TOTAL_COVERAGE}%${NC} ❌ (Below ${THRESHOLD}% threshold)"
    fi
else
    echo -e "${YELLOW}Could not calculate overall coverage${NC}"
fi

echo ""
echo "=========================================="
echo "Coverage Report Location"
echo "=========================================="
echo "HTML Report: coverage/html/index.html"
echo ""

# Open HTML report if on macOS
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Opening coverage report in browser..."
    open coverage/html/index.html
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "To view the report, run: xdg-open coverage/html/index.html"
fi

echo ""
echo "=========================================="
echo "Coverage Report Complete"
echo "=========================================="

# Exit with error if files are below threshold
if [ "$UNDER_THRESHOLD" -gt 0 ]; then
    echo ""
    echo -e "${YELLOW}Warning: $UNDER_THRESHOLD file(s) below ${THRESHOLD}% coverage threshold${NC}"
    exit 1
fi

exit 0
