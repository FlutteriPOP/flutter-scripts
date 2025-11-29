#!/bin/bash

# ============================================================
# 🌟 Flutter Splash Screen Generator
# ============================================================
# Generates splash screens from source image
# ============================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${CYAN}============================================================"
echo -e "          🌟 Generating Splash Screens"
echo -e "============================================================${NC}"

# Check if flutter_native_splash is in dev_dependencies
if ! grep -q "flutter_native_splash:" pubspec.yaml; then
  echo -e "${YELLOW}⚠ flutter_native_splash not found${NC}"
  echo -e "${CYAN}Adding flutter_native_splash...${NC}"
  flutter pub add --dev flutter_native_splash
fi

# Run splash generator
echo -e "${CYAN}🌟 Generating splash screens...${NC}"
flutter pub get
flutter pub run flutter_native_splash:create

echo -e "${GREEN}✅ Splash screens generated successfully!${NC}"
