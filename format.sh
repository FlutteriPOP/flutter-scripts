#!/bin/bash

# ============================================================
# 📝 Flutter Code Formatter
# ============================================================
# Formats all Dart code in the project
# ============================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${CYAN}============================================================"
echo -e "          📝 Formatting Dart Code"
echo -e "============================================================${NC}"

# Count files before formatting
DART_FILES=$(find lib test -name "*.dart" 2>/dev/null | wc -l | tr -d ' ')
echo -e "${CYAN}📊 Found $DART_FILES Dart files${NC}"
echo ""

# Format code
echo -e "${CYAN}✨ Formatting code...${NC}"
dart format .

echo -e "${GREEN}============================================================"
echo -e "✅ Code formatting completed!"
echo -e "============================================================${NC}"
