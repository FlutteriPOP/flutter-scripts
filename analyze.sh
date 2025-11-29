#!/bin/bash

# ============================================================
# 🔍 Flutter Code Analysis Script
# ============================================================
# Runs static analysis and checks code quality
# ============================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${CYAN}============================================================"
echo -e "          🔍 Running Code Analysis"
echo -e "============================================================${NC}"

# Get packages
echo -e "${CYAN}📥 Getting packages...${NC}"
flutter pub get
echo ""

# Run flutter analyze
echo -e "${CYAN}🔍 Running flutter analyze...${NC}"
if flutter analyze; then
  echo -e "${GREEN}✅ No analysis issues found!${NC}"
  ANALYZE_PASSED=true
else
  echo -e "${RED}❌ Analysis found issues${NC}"
  ANALYZE_PASSED=false
fi
echo ""

# Check formatting
echo -e "${CYAN}📝 Checking code formatting...${NC}"
if dart format --set-exit-if-changed --output=none .; then
  echo -e "${GREEN}✅ Code is properly formatted!${NC}"
  FORMAT_PASSED=true
else
  echo -e "${YELLOW}⚠ Code needs formatting. Run: dart format .${NC}"
  FORMAT_PASSED=false
fi
echo ""

# Check for unused files
echo -e "${CYAN}🗑️  Checking for unused imports...${NC}"
if command -v dart &> /dev/null; then
  # This is a simple check - you can enhance it
  echo -e "${BLUE}ℹ️  Run 'flutter pub run dart_code_metrics:metrics analyze lib' for detailed metrics${NC}"
fi
echo ""

# Count lines of code
echo -e "${CYAN}📊 Code Statistics:${NC}"
DART_FILES=$(find lib -name "*.dart" | wc -l | tr -d ' ')
TOTAL_LINES=$(find lib -name "*.dart" -exec wc -l {} + | tail -1 | awk '{print $1}')
echo -e "${BLUE}  • Dart files: $DART_FILES${NC}"
echo -e "${BLUE}  • Total lines: $TOTAL_LINES${NC}"
echo ""

# Summary
echo -e "${CYAN}============================================================"
echo -e "          📋 Analysis Summary"
echo -e "============================================================${NC}"

if [[ "$ANALYZE_PASSED" == true ]] && [[ "$FORMAT_PASSED" == true ]]; then
  echo -e "${GREEN}✅ All checks passed!${NC}"
  exit 0
else
  echo -e "${YELLOW}⚠ Some checks failed:${NC}"
  [[ "$ANALYZE_PASSED" == false ]] && echo -e "${RED}  • Analysis issues found${NC}"
  [[ "$FORMAT_PASSED" == false ]] && echo -e "${YELLOW}  • Code needs formatting${NC}"
  exit 1
fi
