#!/bin/bash

# ============================================================
# 🛠️ Flutter Project Setup Script
# ============================================================
# Sets up the project for first-time development
# ============================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${CYAN}============================================================"
echo -e "          🛠️ Setting Up Flutter Project"
echo -e "============================================================${NC}"

# Check Flutter installation
echo -e "${CYAN}🔍 Checking Flutter installation...${NC}"
if ! command -v flutter &> /dev/null; then
  echo -e "${RED}❌ Flutter not found. Please install Flutter first.${NC}"
  echo -e "${BLUE}Visit: https://flutter.dev/docs/get-started/install${NC}"
  exit 1
fi

FLUTTER_VERSION=$(flutter --version | head -n 1)
echo -e "${GREEN}✅ $FLUTTER_VERSION${NC}"
echo ""

# Check Dart installation
echo -e "${CYAN}🔍 Checking Dart installation...${NC}"
if ! command -v dart &> /dev/null; then
  echo -e "${RED}❌ Dart not found${NC}"
  exit 1
fi

DART_VERSION=$(dart --version 2>&1 | head -n 1)
echo -e "${GREEN}✅ $DART_VERSION${NC}"
echo ""

# Flutter doctor
echo -e "${CYAN}🏥 Running Flutter doctor...${NC}"
flutter doctor
echo ""

# Check for .env file
echo -e "${CYAN}🔍 Checking environment configuration...${NC}"
if [[ ! -f ".env" ]]; then
  echo -e "${YELLOW}⚠ .env file not found${NC}"
  if [[ -f ".env.example" ]]; then
    echo -e "${CYAN}📝 Creating .env from .env.example...${NC}"
    cp .env.example .env
    echo -e "${GREEN}✅ Created .env file${NC}"
    echo -e "${YELLOW}⚠ Please update .env with your configuration${NC}"
  else
    echo -e "${YELLOW}⚠ Please create .env file with required variables${NC}"
  fi
else
  echo -e "${GREEN}✅ .env file exists${NC}"
fi
echo ""

# Get packages
echo -e "${CYAN}📥 Getting Flutter packages...${NC}"
flutter pub get
echo ""

# iOS setup (macOS only)
if [[ "$OSTYPE" == "darwin"* ]] && [[ -d "ios" ]]; then
  echo -e "${CYAN}🍏 Setting up iOS...${NC}"
  
  # Check for CocoaPods
  if ! command -v pod &> /dev/null; then
    echo -e "${YELLOW}⚠ CocoaPods not found. Installing...${NC}"
    sudo gem install cocoapods
  fi
  
  echo -e "${CYAN}📦 Installing iOS pods...${NC}"
  cd ios
  pod install --repo-update
  cd ..
  echo -e "${GREEN}✅ iOS setup complete${NC}"
else
  echo -e "${YELLOW}⏭ Skipping iOS setup (not on macOS or no ios folder)${NC}"
fi
echo ""

# Android setup
if [[ -d "android" ]]; then
  echo -e "${CYAN}🤖 Android setup...${NC}"
  echo -e "${GREEN}✅ Android folder exists${NC}"
  echo -e "${BLUE}ℹ️  Make sure Android SDK is installed${NC}"
else
  echo -e "${YELLOW}⚠ No android folder found${NC}"
fi
echo ""

# Make scripts executable
echo -e "${CYAN}🔧 Making scripts executable...${NC}"
if [[ -d "scripts" ]]; then
  chmod +x scripts/*.sh
  echo -e "${GREEN}✅ Scripts are now executable${NC}"
fi
echo ""

# Create necessary directories
echo -e "${CYAN}📁 Creating project directories...${NC}"
mkdir -p apk
mkdir -p coverage
echo -e "${GREEN}✅ Directories created${NC}"
echo ""

# Summary
echo -e "${CYAN}============================================================"
echo -e "${GREEN}✅ Setup Complete!${NC}"
echo -e "${CYAN}============================================================${NC}"
echo ""
echo -e "${BLUE}📋 Next steps:${NC}"
echo -e "  1. Update .env file with your configuration"
echo -e "  2. Run the app: ${YELLOW}./scripts/run-dev.sh${NC}"
echo -e "  3. Build APK: ${YELLOW}./scripts/build.sh${NC}"
echo ""
echo -e "${BLUE}📚 Available scripts:${NC}"
echo -e "  • ${YELLOW}./scripts/run-dev.sh${NC}      - Run the app"
echo -e "  • ${YELLOW}./scripts/build.sh${NC}        - Build APK/AAB"
echo -e "  • ${YELLOW}./scripts/test.sh${NC}         - Run tests"
echo -e "  • ${YELLOW}./scripts/analyze.sh${NC}      - Analyze code"
echo -e "  • ${YELLOW}./scripts/format.sh${NC}       - Format code"
echo -e "  • ${YELLOW}./scripts/clean.sh${NC}        - Deep clean"
echo ""
