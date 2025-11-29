#!/bin/bash

# ============================================================
# 🔢 Version Bump Script
# ============================================================
# Increments version number in pubspec.yaml
# ============================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

BUMP_TYPE="patch"

show_help() {
  echo -e "${CYAN}Version Bump Script - Usage:${NC}"
  echo ""
  echo "  ./scripts/version-bump.sh [TYPE]"
  echo ""
  echo "Types:"
  echo "  major    Bump major version (1.0.0 -> 2.0.0)"
  echo "  minor    Bump minor version (1.0.0 -> 1.1.0)"
  echo "  patch    Bump patch version (1.0.0 -> 1.0.1) [default]"
  echo "  build    Bump build number only (1.0.0+1 -> 1.0.0+2)"
  echo ""
  exit 0
}

if [[ $# -gt 0 ]]; then
  case $1 in
    major|minor|patch|build)
      BUMP_TYPE=$1
      ;;
    --help|-h)
      show_help
      ;;
    *)
      echo -e "${RED}❌ Invalid bump type: $1${NC}"
      show_help
      ;;
  esac
fi

echo -e "${CYAN}============================================================"
echo -e "          🔢 Version Bump ($BUMP_TYPE)"
echo -e "============================================================${NC}"

# Read current version
CURRENT_VERSION=$(grep '^version:' pubspec.yaml | awk '{print $2}')
VERSION_NUMBER=$(echo $CURRENT_VERSION | cut -d'+' -f1)
BUILD_NUMBER=$(echo $CURRENT_VERSION | cut -d'+' -f2)

MAJOR=$(echo $VERSION_NUMBER | cut -d'.' -f1)
MINOR=$(echo $VERSION_NUMBER | cut -d'.' -f2)
PATCH=$(echo $VERSION_NUMBER | cut -d'.' -f3)

echo -e "${CYAN}Current version: ${YELLOW}$CURRENT_VERSION${NC}"

# Calculate new version
case $BUMP_TYPE in
  major)
    MAJOR=$((MAJOR + 1))
    MINOR=0
    PATCH=0
    BUILD_NUMBER=1
    ;;
  minor)
    MINOR=$((MINOR + 1))
    PATCH=0
    BUILD_NUMBER=1
    ;;
  patch)
    PATCH=$((PATCH + 1))
    BUILD_NUMBER=1
    ;;
  build)
    BUILD_NUMBER=$((BUILD_NUMBER + 1))
    ;;
esac

NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}+${BUILD_NUMBER}"

echo -e "${GREEN}New version:     ${YELLOW}$NEW_VERSION${NC}"
echo ""

# Update pubspec.yaml
if [[ "$OSTYPE" == "darwin"* ]]; then
  # macOS
  sed -i '' "s/^version: .*/version: $NEW_VERSION/" pubspec.yaml
else
  # Linux
  sed -i "s/^version: .*/version: $NEW_VERSION/" pubspec.yaml
fi

echo -e "${GREEN}✅ Version updated in pubspec.yaml${NC}"
echo ""
echo -e "${CYAN}Next steps:${NC}"
echo -e "  1. Review changes: ${YELLOW}git diff pubspec.yaml${NC}"
echo -e "  2. Commit: ${YELLOW}git commit -am 'Bump version to $NEW_VERSION'${NC}"
echo -e "  3. Tag: ${YELLOW}git tag v$NEW_VERSION${NC}"
