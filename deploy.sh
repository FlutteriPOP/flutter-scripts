#!/bin/bash

# ============================================================
# 🚀 Flutter Deployment Script
# ============================================================
# Builds and prepares app for deployment
# ============================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

ENVIRONMENT="production"

show_help() {
  echo -e "${CYAN}Flutter Deployment Script - Usage:${NC}"
  echo ""
  echo "  ./scripts/deploy.sh [ENVIRONMENT]"
  echo ""
  echo "Environments:"
  echo "  dev          Development environment"
  echo "  staging      Staging environment"
  echo "  production   Production environment [default]"
  echo ""
  exit 0
}

if [[ $# -gt 0 ]]; then
  case $1 in
    dev|staging|production)
      ENVIRONMENT=$1
      ;;
    --help|-h)
      show_help
      ;;
    *)
      echo -e "${RED}❌ Invalid environment: $1${NC}"
      exit 1
      ;;
  esac
fi

echo -e "${CYAN}============================================================"
echo -e "          🚀 Deploying to $ENVIRONMENT"
echo -e "============================================================${NC}"

# Run tests
echo -e "${CYAN}🧪 Running tests...${NC}"
./scripts/test.sh

# Run analysis
echo -e "${CYAN}🔍 Running analysis...${NC}"
./scripts/analyze.sh

# Build
echo -e "${CYAN}📦 Building release...${NC}"
./scripts/build.sh --both

echo -e "${GREEN}✅ Deployment package ready!${NC}"
