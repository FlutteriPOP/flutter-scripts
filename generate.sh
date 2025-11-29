#!/bin/bash

# ============================================================
# 🔧 Flutter Code Generation Script
# ============================================================
# Runs build_runner and other code generators
# ============================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

WATCH_MODE=false
DELETE_CONFLICTING=true

show_help() {
  echo -e "${CYAN}Flutter Code Generation Script - Usage:${NC}"
  echo ""
  echo "  ./scripts/generate.sh [OPTIONS]"
  echo ""
  echo "Options:"
  echo "  --watch              Run in watch mode"
  echo "  --no-delete          Don't delete conflicting outputs"
  echo "  --help               Show this help message"
  echo ""
  exit 0
}

while [[ $# -gt 0 ]]; do
  case $1 in
    --watch)
      WATCH_MODE=true
      shift
      ;;
    --no-delete)
      DELETE_CONFLICTING=false
      shift
      ;;
    --help|-h)
      show_help
      ;;
    *)
      echo -e "${RED}❌ Unknown option: $1${NC}"
      exit 1
      ;;
  esac
done

echo -e "${CYAN}============================================================"
echo -e "          🔧 Running Code Generation"
echo -e "============================================================${NC}"

# Check if build_runner is in dependencies
if ! grep -q "build_runner:" pubspec.yaml; then
  echo -e "${YELLOW}⚠ build_runner not found in pubspec.yaml${NC}"
  echo -e "${YELLOW}Add it with: flutter pub add --dev build_runner${NC}"
  exit 1
fi

# Get packages
echo -e "${CYAN}📥 Getting packages...${NC}"
flutter pub get
echo ""

# Run build_runner
if [[ "$WATCH_MODE" == true ]]; then
  echo -e "${CYAN}👀 Running build_runner in watch mode...${NC}"
  echo -e "${YELLOW}Press Ctrl+C to stop${NC}"
  flutter pub run build_runner watch --delete-conflicting-outputs
else
  echo -e "${CYAN}🔧 Running build_runner...${NC}"
  
  CMD="flutter pub run build_runner build"
  
  if [[ "$DELETE_CONFLICTING" == true ]]; then
    CMD="$CMD --delete-conflicting-outputs"
  fi
  
  eval $CMD
  
  echo -e "${GREEN}✅ Code generation completed!${NC}"
fi
