#!/bin/bash

# ============================================================
# 🚀 Flutter Run Development Script
# ============================================================
# Runs the app with various options
# ============================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Default options
DEVICE=""
FLAVOR=""
MODE="debug"
HOT_RELOAD=true

show_help() {
  echo -e "${CYAN}Flutter Run Script - Usage:${NC}"
  echo ""
  echo "  ./scripts/run-dev.sh [OPTIONS]"
  echo ""
  echo "Options:"
  echo "  -d, --device <id>    Run on specific device"
  echo "  -f, --flavor <name>  Run with flavor (dev/staging/prod)"
  echo "  --release            Run in release mode"
  echo "  --profile            Run in profile mode"
  echo "  --no-hot-reload      Disable hot reload"
  echo "  --help               Show this help message"
  echo ""
  echo "Examples:"
  echo "  ./scripts/run-dev.sh                    # Run on default device"
  echo "  ./scripts/run-dev.sh -d chrome          # Run on Chrome"
  echo "  ./scripts/run-dev.sh --profile          # Run in profile mode"
  exit 0
}

while [[ $# -gt 0 ]]; do
  case $1 in
    -d|--device)
      DEVICE="$2"
      shift 2
      ;;
    -f|--flavor)
      FLAVOR="$2"
      shift 2
      ;;
    --release)
      MODE="release"
      shift
      ;;
    --profile)
      MODE="profile"
      shift
      ;;
    --no-hot-reload)
      HOT_RELOAD=false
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
echo -e "          🚀 Running Flutter App"
echo -e "============================================================${NC}"

# Show available devices
echo -e "${CYAN}📱 Available devices:${NC}"
flutter devices
echo ""

# Build command
CMD="flutter run --$MODE"

if [[ -n "$DEVICE" ]]; then
  CMD="$CMD -d $DEVICE"
fi

if [[ -n "$FLAVOR" ]]; then
  CMD="$CMD --flavor $FLAVOR"
fi

if [[ "$HOT_RELOAD" == false ]]; then
  CMD="$CMD --no-hot"
fi

echo -e "${GREEN}🚀 Running: $CMD${NC}"
echo ""

# Run the app
eval $CMD
