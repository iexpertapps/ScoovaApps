#!/bin/bash

# Coverage Report Script for Scoova Mobile App
# Generates coverage report and identifies files with <70% coverage

set -e

echo "=========================================="
echo "Scoova Mobile - Coverage Report"
echo "=========================================="
echo ""

# Colors for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Run Flutter tests with coverage
echo "Running Flutter tests with coverage..."
flutter test --coverage

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Tests failed. Please fix test errors before generating coverage report.${NC}"
    exit 1
fi

echo ""
echo "Analyzing coverage data..."

# Check if lcov is installed
if ! command -v lcov &> /dev/null; then
    echo -e "${YELLOW}⚠️  lcov is not installed. Installing...${NC}"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        brew install lcov
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        sudo apt-get install lcov
    else
        echo -e "${RED}❌ Please install lcov manually for your OS.${NC}"
        exit 1
    fi
fi

# Generate HTML report
echo "Generating HTML coverage report..."
genhtml coverage/lcov.info -o coverage/html

# Parse coverage data and find files with <70% coverage
echo ""
echo "=========================================="
echo "Files with <70% Coverage:"
echo "=========================================="
echo ""

# Use lcov to extract coverage percentages
FILES_BELOW_THRESHOLD=0

# Parse lcov.info file
while IFS= read -r line; do
    if [[ $line == SF:* ]]; then
        FILE_PATH="${line#SF:}"
    elif [[ $line == LF:* ]]; then
        LINES_FOUND="${line#LF:}"
    elif [[ $line == LH:* ]]; then
        LINES_HIT="${line#LH:}"
        
        if [ -n "$FILE_PATH" ] && [ -n "$LINES_FOUND" ] && [ "$LINES_FOUND" -gt 0 ]; then
            # Calculate coverage percentage
            COVERAGE=$(echo "scale=2; $LINES_HIT * 100 / $LINES_FOUND" | bc)
            COVERAGE_INT=$(echo "$COVERAGE" | cut -d. -f1)
            
            # Check if coverage is below 70%
            if [ "$COVERAGE_INT" -lt 70 ]; then
                FILES_BELOW_THRESHOLD=$((FILES_BELOW_THRESHOLD + 1))
                
                if [ "$COVERAGE_INT" -lt 50 ]; then
                    COLOR=$RED
                else
                    COLOR=$YELLOW
                fi
                
                echo -e "${COLOR}${FILE_PATH}${NC}"
                echo -e "  Coverage: ${COLOR}${COVERAGE}%${NC} (${LINES_HIT}/${LINES_FOUND} lines)"
                echo ""
            fi
        fi
        
        # Reset for next file
        FILE_PATH=""
        LINES_FOUND=""
        LINES_HIT=""
    fi
done < coverage/lcov.info

# Summary
echo "=========================================="
echo "Coverage Summary:"
echo "=========================================="
echo ""

# Get overall coverage
OVERALL_COVERAGE=$(lcov --summary coverage/lcov.info 2>&1 | grep "lines.*:" | awk '{print $2}' | sed 's/%//')

if [ -z "$OVERALL_COVERAGE" ]; then
    echo -e "${YELLOW}⚠️  Could not calculate overall coverage.${NC}"
else
    OVERALL_INT=$(echo "$OVERALL_COVERAGE" | cut -d. -f1)
    
    if [ "$OVERALL_INT" -ge 70 ]; then
        echo -e "${GREEN}✅ Overall Coverage: ${OVERALL_COVERAGE}%${NC}"
    else
        echo -e "${YELLOW}⚠️  Overall Coverage: ${OVERALL_COVERAGE}% (Target: 70%)${NC}"
    fi
fi

echo ""
echo -e "Files below 70% coverage: ${FILES_BELOW_THRESHOLD}"
echo ""

# Open HTML report if on macOS
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Opening HTML coverage report..."
    open coverage/html/index.html
fi

echo ""
echo "=========================================="
echo "Coverage report generated successfully!"
echo "HTML report: coverage/html/index.html"
echo "=========================================="

