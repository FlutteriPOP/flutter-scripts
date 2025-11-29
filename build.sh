#!/bin/bash

# ============================================================
# 🚀 Flutter Build Script — Enhanced Version
# ============================================================
# Usage: ./scripts/build.sh [OPTIONS]
# Options:
#   --apk          Build APK only (default)
#   --aab          Build AAB (App Bundle)
#   --both         Build both APK and AAB
#   --ios          Build iOS IPA (macOS only)
#   --all          Build all platforms
#   --skip-clean   Skip flutter clean
#   --skip-upgrade Skip package upgrade
#   --debug        Build debug version
#   --profile      Build profile version
#   --help         Show this help message
# ============================================================

set -e  # Stop execution on any error
set -o pipefail  # Catch errors in pipes

# Colors
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default options
BUILD_APK=true
BUILD_AAB=false
BUILD_IOS=false
SKIP_CLEAN=false
SKIP_UPGRADE=false
BUILD_MODE="release"

START_TIME=$(date +%s)

# ------------------------------------------------------------
# 📌 Parse command line arguments
# ------------------------------------------------------------

show_help() {
  echo -e "${CYAN}Flutter Build Script - Usage:${NC}"
  echo ""
  echo "  ./scripts/build.sh [OPTIONS]"
  echo ""
  echo "Options:"
  echo "  --apk          Build APK only (default)"
  echo "  --aab          Build AAB (App Bundle)"
  echo "  --both         Build both APK and AAB"
  echo "  --ios          Build iOS IPA (macOS only)"
  echo "  --all          Build all platforms"
  echo "  --skip-clean   Skip flutter clean"
  echo "  --skip-upgrade Skip package upgrade"
  echo "  --debug        Build debug version"
  echo "  --profile      Build profile version"
  echo "  --help         Show this help message"
  echo ""
  echo "Examples:"
  echo "  ./scripts/build.sh                    # Build release APK"
  echo "  ./scripts/build.sh --both             # Build APK and AAB"
  echo "  ./scripts/build.sh --aab --profile    # Build profile AAB"
  echo "  ./scripts/build.sh --all              # Build everything"
  exit 0
}

while [[ $# -gt 0 ]]; do
  case $1 in
    --apk)
      BUILD_APK=true
      BUILD_AAB=false
      shift
      ;;
    --aab)
      BUILD_APK=false
      BUILD_AAB=true
      shift
      ;;
    --both)
      BUILD_APK=true
      BUILD_AAB=true
      shift
      ;;
    --ios)
      BUILD_IOS=true
      shift
      ;;
    --all)
      BUILD_APK=true
      BUILD_AAB=true
      BUILD_IOS=true
      shift
      ;;
    --skip-clean)
      SKIP_CLEAN=true
      shift
      ;;
    --skip-upgrade)
      SKIP_UPGRADE=true
      shift
      ;;
    --debug)
      BUILD_MODE="debug"
      shift
      ;;
    --profile)
      BUILD_MODE="profile"
      shift
      ;;
    --help|-h)
      show_help
      ;;
    *)
      echo -e "${RED}❌ Unknown option: $1${NC}"
      echo "Use --help for usage information"
      exit 1
      ;;
  esac
done

echo -e "${CYAN}============================================================"
echo -e "          🚀 Flutter Build Script Started"
echo -e "============================================================${NC}"

# ------------------------------------------------------------
# 📌 Validate environment
# ------------------------------------------------------------

if ! command -v flutter &> /dev/null; then
  echo -e "${RED}❌ Flutter not found. Please install Flutter first.${NC}"
  exit 1
fi

FLUTTER_VERSION=$(flutter --version | head -n 1)
echo -e "${BLUE}📱 Flutter: ${FLUTTER_VERSION}${NC}"
echo ""

# ------------------------------------------------------------
# 📌 Read app name & version from pubspec.yaml
# ------------------------------------------------------------

if [[ ! -f "pubspec.yaml" ]]; then
  echo -e "${RED}❌ pubspec.yaml not found. Run this script from project root.${NC}"
  exit 1
fi

APP_NAME=$(grep '^name:' pubspec.yaml | awk '{print $2}')
VERSION=$(grep '^version:' pubspec.yaml | awk '{print $2}' | cut -d'+' -f1)
BUILD_NUMBER=$(grep '^version:' pubspec.yaml | awk '{print $2}' | cut -d'+' -f2)

if [[ -z "$APP_NAME" ]]; then
  echo -e "${YELLOW}⚠ WARNING: App name not found in pubspec.yaml${NC}"
  APP_NAME="flutterapp"
fi

if [[ -z "$VERSION" ]]; then
  echo -e "${YELLOW}⚠ WARNING: Version not found, defaulting to 1.0.0${NC}"
  VERSION="1.0.0"
fi

if [[ -z "$BUILD_NUMBER" ]]; then
  BUILD_NUMBER="1"
fi

# Build timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
FILE_TAG="${APP_NAME}_v${VERSION}_${BUILD_MODE}"

echo -e "📛 App Name:     ${GREEN}$APP_NAME${NC}"
echo -e "🏷 Version:       ${GREEN}$VERSION${NC}"
echo -e "🔢 Build Number: ${GREEN}$BUILD_NUMBER${NC}"
echo -e "🎯 Build Mode:   ${GREEN}$BUILD_MODE${NC}"
echo -e "📦 Output Tag:   ${GREEN}$FILE_TAG${NC}"
echo ""

# ------------------------------------------------------------
# 📌 Pre-build steps
# ------------------------------------------------------------

if [[ "$SKIP_CLEAN" == false ]]; then
  echo -e "${CYAN}🧹 Cleaning project...${NC}"
  flutter clean
else
  echo -e "${YELLOW}⏭ Skipping flutter clean${NC}"
fi

echo -e "${CYAN}�  Getting packages...${NC}"
flutter pub get

if [[ "$SKIP_UPGRADE" == false ]]; then
  echo -e "${CYAN}📦 Upgrading packages...${NC}"
  flutter pub upgrade
else
  echo -e "${YELLOW}⏭ Skipping package upgrade${NC}"
fi

# Check for build_runner
if grep -q "build_runner:" pubspec.yaml; then
  echo -e "${CYAN}🔧 Running code generation...${NC}"
  flutter pub run build_runner build --delete-conflicting-outputs
fi

# Run analyzer
echo -e "${CYAN}🔍 Running static analysis...${NC}"
if flutter analyze --no-fatal-infos; then
  echo -e "${GREEN}✅ Analysis passed${NC}"
else
  echo -e "${YELLOW}⚠ Analysis found issues (continuing anyway)${NC}"
fi

echo ""

# ------------------------------------------------------------
# 📌 Build Android
# ------------------------------------------------------------

OUTPUT_DIR="apk"
mkdir -p "$OUTPUT_DIR"

BUILT_FILES=()

if [[ "$BUILD_APK" == true ]]; then
  echo -e "${CYAN}============================================================"
  echo "📱 Building Android APK (${BUILD_MODE})..."
  echo -e "============================================================${NC}"
  
  flutter build apk --${BUILD_MODE}
  
  APK_SOURCE="build/app/outputs/flutter-apk/app-${BUILD_MODE}.apk"
  APK_OUTPUT="$OUTPUT_DIR/${FILE_TAG}.apk"
  
  if [[ -f "$APK_SOURCE" ]]; then
    echo -e "${GREEN}📦 Moving APK → $APK_OUTPUT${NC}"
    cp "$APK_SOURCE" "$APK_OUTPUT"
    BUILT_FILES+=("$APK_OUTPUT")
    
    # Get APK size
    APK_SIZE=$(du -h "$APK_OUTPUT" | cut -f1)
    echo -e "${BLUE}📊 APK Size: $APK_SIZE${NC}"
  else
    echo -e "${RED}❌ APK not found at $APK_SOURCE${NC}"
  fi
  echo ""
fi

if [[ "$BUILD_AAB" == true ]]; then
  echo -e "${CYAN}============================================================"
  echo "📱 Building Android AAB (${BUILD_MODE})..."
  echo -e "============================================================${NC}"
  
  flutter build appbundle --${BUILD_MODE}
  
  AAB_SOURCE="build/app/outputs/bundle/${BUILD_MODE}/app-${BUILD_MODE}.aab"
  AAB_OUTPUT="$OUTPUT_DIR/${FILE_TAG}.aab"
  
  if [[ -f "$AAB_SOURCE" ]]; then
    echo -e "${GREEN}📦 Moving AAB → $AAB_OUTPUT${NC}"
    cp "$AAB_SOURCE" "$AAB_OUTPUT"
    BUILT_FILES+=("$AAB_OUTPUT")
    
    # Get AAB size
    AAB_SIZE=$(du -h "$AAB_OUTPUT" | cut -f1)
    echo -e "${BLUE}📊 AAB Size: $AAB_SIZE${NC}"
  else
    echo -e "${RED}❌ AAB not found at $AAB_SOURCE${NC}"
  fi
  echo ""
fi

# ------------------------------------------------------------
# 📌 Build iOS
# ------------------------------------------------------------

if [[ "$BUILD_IOS" == true ]]; then
  echo -e "${CYAN}============================================================"
  echo "🍏 Building iOS IPA (${BUILD_MODE})..."
  echo -e "============================================================${NC}"
  
  if [[ "$OSTYPE" == "darwin"* ]]; then
    flutter build ipa --${BUILD_MODE}
    
    IPA_SOURCE="build/ios/ipa/*.ipa"
    if ls $IPA_SOURCE 1> /dev/null 2>&1; then
      IPA_OUTPUT="$OUTPUT_DIR/${FILE_TAG}.ipa"
      echo -e "${GREEN}📦 Moving IPA → $IPA_OUTPUT${NC}"
      cp $IPA_SOURCE "$IPA_OUTPUT"
      BUILT_FILES+=("$IPA_OUTPUT")
      
      # Get IPA size
      IPA_SIZE=$(du -h "$IPA_OUTPUT" | cut -f1)
      echo -e "${BLUE}📊 IPA Size: $IPA_SIZE${NC}"
    else
      echo -e "${YELLOW}⚠ IPA not found${NC}"
    fi
  else
    echo -e "${YELLOW}⚠ Skipping iOS build — not running on macOS${NC}"
  fi
  echo ""
fi

# ------------------------------------------------------------
# 📌 Build Summary
# ------------------------------------------------------------

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

echo -e "${CYAN}============================================================"
echo -e "${GREEN}🎉 Build Completed Successfully!${NC}"
echo -e "${CYAN}============================================================${NC}"

if [[ ${#BUILT_FILES[@]} -eq 0 ]]; then
  echo -e "${YELLOW}⚠ No files were built${NC}"
else
  echo -e "${GREEN}📁 Output Files (${#BUILT_FILES[@]}):${NC}"
  for file in "${BUILT_FILES[@]}"; do
    FILE_SIZE=$(du -h "$file" | cut -f1)
    echo -e "   ${BLUE}•${NC} $file ${BLUE}($FILE_SIZE)${NC}"
  done
fi

echo ""
echo -e "${BLUE}⏱ Time Taken: $((DURATION / 60)) min $((DURATION % 60)) sec${NC}"
echo -e "${BLUE}📅 Build Date: $(date '+%Y-%m-%d %H:%M:%S')${NC}"
echo -e "${CYAN}============================================================${NC}"

# Create build info file
BUILD_INFO="$OUTPUT_DIR/build_info.txt"
{
  echo "Build Information"
  echo "================="
  echo "App Name: $APP_NAME"
  echo "Version: $VERSION"
  echo "Build Number: $BUILD_NUMBER"
  echo "Build Mode: $BUILD_MODE"
  echo "Build Date: $(date '+%Y-%m-%d %H:%M:%S')"
  echo "Flutter Version: $FLUTTER_VERSION"
  echo "Duration: $((DURATION / 60))m $((DURATION % 60))s"
  echo ""
  echo "Built Files:"
  for file in "${BUILT_FILES[@]}"; do
    FILE_SIZE=$(du -h "$file" | cut -f1)
    echo "  - $(basename "$file") ($FILE_SIZE)"
  done
} > "$BUILD_INFO"

echo -e "${GREEN}📝 Build info saved to: $BUILD_INFO${NC}"
echo ""

# Success sound (optional - only on macOS)
if [[ "$OSTYPE" == "darwin"* ]]; then
  afplay /System/Library/Sounds/Glass.aiff 2>/dev/null || true
fi