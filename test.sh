#!/bin/bash

# ============================================================
# 🧪 Flutter Test Script
# ============================================================
# Usage: ./scripts/test.sh [OPTIONS]
# Options:
#   --unit         Run unit tests only
#   --widget       Run widget tests only
#   --integration  Run integration tests only
#   --coverage     Generate coverage report
#   --watch        Run tests in watch mode
#   --help         Show this help message
# ============================================================

set -e

# Colors
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Default options
RUN_UNIT=true
RUN_WIDGET=true
RUN_INTEGRATION=false
GENERATE_COVERAGE=false
WATCH_MODE=false

show_help() {
  echo -e "${CYAN}Flutter Test Script - Usage:${NC}"
  echo ""
  echo "  ./scripts/test.sh [OPTIONS]"
  echo ""
  echo "Options:"
  echo "  --unit         Run unit tests only"
  echo "  --widget       Run widget tests only"
  echo "  --integration  Run integration tests only"
  echo "  --coverage     Generate coverage report"
  echo "  --watch        Run tests in watch mode"
  echo "  --help         Show this help message"
  echo ""
  exit 0
}

while [[ $# -gt 0 ]]; do
  case $1 in
    --unit)
      RUN_UNIT=true
      RUN_WIDGET=false
      RUN_INTEGRATION=false
      shift
      ;;
    --widget)
      RUN_UNIT=false
      RUN_WIDGET=true
      RUN_INTEGRATION=false
      shift
      ;;
    --integration)
      RUN_UNIT=false
      RUN_WIDGET=false
      RUN_INTEGRATION=true
      shift
      ;;
    --coverage)
      GENERATE_COVERAGE=true
      shift
      ;;
    --watch)
      WATCH_MODE=true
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
echo -e "          🧪 Running Flutter Tests"
echo -e "============================================================${NC}"

# Get packages
echo -e "${CYAN}📥 Getting packages...${NC}"
flutter pub get

# Run tests
if [[ "$WATCH_MODE" == true ]]; then
  echo -e "${CYAN}👀 Running tests in watch mode...${NC}"
  flutter test --watch
elif [[ "$GENERATE_COVERAGE" == true ]]; then
  echo -e "${CYAN}📊 Running tests with coverage...${NC}"
  flutter test --coverage
  
  if command -v lcov &> /dev/null; then
    echo -e "${CYAN}📈 Generating HTML coverage report...${NC}"
    genhtml coverage/lcov.info -o coverage/html
    echo -e "${GREEN}✅ Coverage report: coverage/html/index.html${NC}"
  else
    echo -e "${YELLOW}⚠ Install lcov to generate HTML reports: brew install lcov${NC}"
  fi
else
  if [[ "$RUN_UNIT" == true ]]; then
    echo -e "${CYAN}🧪 Running unit tests...${NC}"
    flutter test test/
  fi
  
  if [[ "$RUN_WIDGET" == true ]]; then
    echo -e "${CYAN}🎨 Running widget tests...${NC}"
    flutter test test/
  fi
  
  if [[ "$RUN_INTEGRATION" == true ]]; then
    echo -e "${CYAN}🔗 Running integration tests...${NC}"
    flutter test integration_test/
  fi
fi

echo -e "${GREEN}✅ Tests completed!${NC}"
