#!/bin/bash

# ============================================================
# 🧹 Flutter Deep Clean Script
# ============================================================
# Performs a thorough cleanup of Flutter project
# ============================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${CYAN}============================================================"
echo -e "          🧹 Deep Cleaning Flutter Project"
echo -e "============================================================${NC}"

# Flutter clean
echo -e "${CYAN}🧹 Running flutter clean...${NC}"
flutter clean

# Remove build directories
echo -e "${CYAN}🗑️  Removing build directories...${NC}"
rm -rf build/
rm -rf .dart_tool/
rm -rf .flutter-plugins
rm -rf .flutter-plugins-dependencies
rm -rf .packages

# Remove iOS build artifacts
if [[ -d "ios" ]]; then
  echo -e "${CYAN}🍏 Cleaning iOS...${NC}"
  rm -rf ios/Pods/
  rm -rf ios/.symlinks/
  rm -rf ios/Flutter/Flutter.framework
  rm -rf ios/Flutter/Flutter.podspec
  rm -rf ios/Podfile.lock
  rm -rf ios/.generated/
fi

# Remove Android build artifacts
if [[ -d "android" ]]; then
  echo -e "${CYAN}🤖 Cleaning Android...${NC}"
  rm -rf android/.gradle/
  rm -rf android/.idea/
  rm -rf android/app/build/
  rm -rf android/build/
  rm -rf android/local.properties
fi

# Remove macOS build artifacts
if [[ -d "macos" ]]; then
  echo -e "${CYAN}💻 Cleaning macOS...${NC}"
  rm -rf macos/Pods/
  rm -rf macos/Podfile.lock
fi

# Remove generated files
echo -e "${CYAN}🔧 Removing generated files...${NC}"
find . -name "*.g.dart" -type f -delete
find . -name "*.freezed.dart" -type f -delete
find . -name "*.gr.dart" -type f -delete

# Clean pub cache (optional - uncomment if needed)
# echo -e "${CYAN}📦 Cleaning pub cache...${NC}"
# flutter pub cache clean

# Get packages
echo -e "${CYAN}📥 Getting packages...${NC}"
flutter pub get

# iOS pod install
if [[ -d "ios" ]] && [[ "$OSTYPE" == "darwin"* ]]; then
  echo -e "${CYAN}🍏 Installing iOS pods...${NC}"
  cd ios
  pod install --repo-update
  cd ..
fi

echo -e "${GREEN}============================================================"
echo -e "✅ Deep clean completed successfully!"
echo -e "============================================================${NC}"
