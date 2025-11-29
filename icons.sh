#!/bin/bash

# ============================================================
# 🎨 Flutter Icon Generator
# ============================================================
# Generates app icons from source image
# ============================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${CYAN}============================================================"
echo -e "          🎨 Generating App Icons"
echo -e "============================================================${NC}"

# Check if flutter_launcher_icons is in dev_dependencies
if ! grep -q "flutter_launcher_icons:" pubspec.yaml; then
  echo -e "${YELLOW}⚠ flutter_launcher_icons not found${NC}"
  echo -e "${CYAN}Adding flutter_launcher_icons...${NC}"
  flutter pub add --dev flutter_launcher_icons
fi

# Run icon generator
echo -e "${CYAN}🎨 Generating icons...${NC}"
flutter pub get
flutter pub run flutter_launcher_icons

echo -e "${GREEN}✅ Icons generated successfully!${NC}"
