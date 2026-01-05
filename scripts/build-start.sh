#!/usr/bin/env sh

# Цвета для терминала
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m' # No Color

BUILD_TIME=$(date +"%H:%M:%S")
BUILD_DATE=$(date +"%Y-%m-%d")

echo ""
echo "${BOLD}${BLUE}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo "${BOLD}${BLUE}║${NC}                                                               ${BOLD}${BLUE}║${NC}"
echo "${BOLD}${BLUE}║${NC}  ${BOLD}${MAGENTA}🚀  STARTING BUILD PROCESS${NC}                                    ${BOLD}${BLUE}║${NC}"
echo "${BOLD}${BLUE}║${NC}                                                               ${BOLD}${BLUE}║${NC}"
echo "${BOLD}${BLUE}║${NC}  ${BOLD}Started at:${NC} ${CYAN}${BUILD_TIME}${NC} ${BOLD}on${NC} ${CYAN}${BUILD_DATE}${NC}                          ${BOLD}${BLUE}║${NC}"
echo "${BOLD}${BLUE}║${NC}                                                               ${BOLD}${BLUE}║${NC}"
echo "${BOLD}${BLUE}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "${BOLD}${CYAN}📋 Build Tasks:${NC}"
echo "  ${BOLD}•${NC} Linting code..."
echo "  ${BOLD}•${NC} Running tests..."
echo "  ${BOLD}•${NC} Type checking..."
echo "  ${BOLD}•${NC} Building applications..."
echo ""
