#!/bin/bash

# Code generation script for Scoova Mobile App
# This script generates all .g.dart files using build_runner

echo "🚀 Starting code generation..."

# Clean previous generated files
echo "🧹 Cleaning previous generated files..."
flutter clean
flutter pub get

# Generate code
echo "📦 Generating code with build_runner..."
flutter pub run build_runner build --delete-conflicting-outputs

echo "✅ Code generation complete!"
echo ""
echo "Generated files:"
echo "  - *.g.dart files for models (JSON serialization)"
echo "  - *.g.dart files for API services (Retrofit)"
echo "  - injection.config.dart (Dependency injection)"
echo ""
echo "If you encounter any errors, check:"
echo "  1. All models have @JsonSerializable() annotation"
echo "  2. All API services have @RestApi() annotation"
echo "  3. All classes have proper part directives"

