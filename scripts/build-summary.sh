#!/usr/bin/env sh

GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
GRAY='\033[0;37m'
BOLD='\033[1m'
NC='\033[0m'

API_BUILD_ID=$(node packages/shared/scripts/get-build-id.cjs apps/api/package.json)
WEB_BUILD_ID=$(node packages/shared/scripts/get-build-id.cjs apps/web/package.json)

API_VERSION=$(node -e "const fs=require('fs');console.log(JSON.parse(fs.readFileSync('./apps/api/package.json','utf8')).version)")
WEB_VERSION=$(node -e "const fs=require('fs');console.log(JSON.parse(fs.readFileSync('./apps/web/package.json','utf8')).version)")

BUILD_TIME=$(date +"%H:%M:%S")
BUILD_DATE=$(date +"%Y-%m-%d")

DURATION_TEXT=""
if [ -n "$BUILD_DURATION_MINUTES" ] && [ -n "$BUILD_DURATION_SECONDS" ]; then
  if [ "$BUILD_DURATION_MINUTES" -gt 0 ]; then
    DURATION_TEXT="${BUILD_DURATION_MINUTES}m ${BUILD_DURATION_SECONDS}s"
  else
    DURATION_TEXT="${BUILD_DURATION_SECONDS}s"
  fi
fi

echo ""
echo "${BOLD}${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo "${BOLD}${GREEN}║${NC}                                                               ${BOLD}${GREEN}║${NC}"
echo "${BOLD}${GREEN}║${NC}  ${BOLD}${GREEN}✅  BUILD COMPLETED SUCCESSFULLY!${NC}                                 ${BOLD}${GREEN}║${NC}"
echo "${BOLD}${GREEN}║${NC}                                                               ${BOLD}${GREEN}║${NC}"
echo "${BOLD}${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo "${BOLD}${CYAN}📦 Build Artifacts & Versions${NC}"
echo ""

echo "  ${BOLD}Backend (API)${NC}"
echo "    ${BOLD}Version:${NC}  ${CYAN}${API_VERSION}${NC}"
echo "    ${BOLD}Build ID:${NC} ${GREEN}${API_BUILD_ID}${NC}"
echo ""

echo "  ${BOLD}Frontend (Web)${NC}"
echo "    ${BOLD}Version:${NC}  ${CYAN}${WEB_VERSION}${NC}"
echo "    ${BOLD}Build ID:${NC} ${GREEN}${WEB_BUILD_ID}${NC}"
echo ""

if [ -d "apps/web/.next" ]; then
  echo "${BOLD}${CYAN}📄 Generated Pages (Next.js)${NC}"
  echo ""

  PAGE_COUNT=0

  if [ -f "apps/web/.next/server/app/page.js" ] || [ -f "apps/web/.next/server/app/page.html" ]; then
    echo "  ${BOLD}/${NC}"
    echo "    ${BOLD}Type:${NC}   ${CYAN}Static${NC}"
    echo "    ${BOLD}Status:${NC} ${GREEN}✓ Generated${NC}"
    echo ""
    PAGE_COUNT=$((PAGE_COUNT + 1))
  fi

  if [ -f "apps/web/.next/server/app/not-found.js" ] || [ -f "apps/web/.next/server/app/not-found.html" ]; then
    echo "  ${BOLD}/_not-found${NC}"
    echo "    ${BOLD}Type:${NC}   ${CYAN}Static${NC}"
    echo "    ${BOLD}Status:${NC} ${GREEN}✓ Generated${NC}"
    echo ""
    PAGE_COUNT=$((PAGE_COUNT + 1))
  fi

  if [ -d "apps/web/.next/server/app" ]; then
    find apps/web/.next/server/app -name "page.js" -o -name "page.html" 2>/dev/null | while read -r page_file; do
      RELATIVE_PATH=$(echo "$page_file" | sed 's|apps/web/.next/server/app||' | sed 's|/page\.js$||' | sed 's|/page\.html$||' | sed 's|^/||')

      if [ -n "$RELATIVE_PATH" ] && [ "$RELATIVE_PATH" != "page" ] && [ "$RELATIVE_PATH" != "not-found" ]; then
        ROUTE="/${RELATIVE_PATH}"
        echo "  ${BOLD}${ROUTE}${NC}"
        echo "    ${BOLD}Type:${NC}   ${CYAN}Static${NC}"
        echo "    ${BOLD}Status:${NC} ${GREEN}✓ Generated${NC}"
        echo ""
        PAGE_COUNT=$((PAGE_COUNT + 1))
      fi
    done
  fi

  if [ $PAGE_COUNT -eq 0 ] && [ -f "apps/web/.next/BUILD_ID" ]; then
    echo "  ${BOLD}/${NC}"
    echo "    ${BOLD}Type:${NC}   ${CYAN}Static${NC}"
    echo "    ${BOLD}Status:${NC} ${GREEN}✓ Generated${NC}"
    echo ""
  fi
fi

echo "${BOLD}${CYAN}📊 Build Artifacts${NC}"
echo ""

if [ -f "apps/api/dist/app.js" ]; then
  FILE_SIZE=$(ls -lh apps/api/dist/app.js 2>/dev/null | awk '{print $5}')
  if [ -z "$FILE_SIZE" ]; then
    FILE_SIZE="N/A"
  fi
  FILE_COUNT=$(find apps/api/dist -type f 2>/dev/null | wc -l | tr -d ' ')
  echo "  ${BOLD}Backend (API)${NC}"
  echo "    ${BOLD}Status:${NC}   ${GREEN}✓ Built${NC}"
  echo "    ${BOLD}Output:${NC}   ${CYAN}dist/app.js${NC} (${FILE_SIZE})"
  if [ "$FILE_COUNT" -gt 1 ]; then
    echo "    ${BOLD}Files:${NC}    ${CYAN}${FILE_COUNT}${NC} total files"
  fi
else
  echo "  ${BOLD}Backend (API)${NC}"
  echo "    ${BOLD}Status:${NC}   ${YELLOW}✗ Failed${NC}"
  echo "    ${BOLD}Output:${NC}   ${GRAY}-${NC}"
fi
echo ""

if [ -d "apps/web/.next" ]; then
  NEXT_SIZE=$(du -sh apps/web/.next 2>/dev/null | awk '{print $1}')
  if [ -z "$NEXT_SIZE" ]; then
    NEXT_SIZE="N/A"
  fi
  echo "  ${BOLD}Frontend (Web)${NC}"
  echo "    ${BOLD}Status:${NC}   ${GREEN}✓ Built${NC}"
  echo "    ${BOLD}Output:${NC}   ${CYAN}.next/${NC} (${NEXT_SIZE})"
  if [ -d "apps/web/.next/static" ]; then
    STATIC_SIZE=$(du -sh apps/web/.next/static 2>/dev/null | awk '{print $1}')
    echo "    ${BOLD}Static:${NC}   ${CYAN}${STATIC_SIZE}${NC}"
  fi
else
  echo "  ${BOLD}Frontend (Web)${NC}"
  echo "    ${BOLD}Status:${NC}   ${YELLOW}✗ Failed${NC}"
  echo "    ${BOLD}Output:${NC}   ${GRAY}-${NC}"
fi
echo ""

if [ -d "packages/shared/src" ]; then
  SOURCE_FILES=$(find packages/shared/src -type f -name "*.ts" 2>/dev/null | wc -l | tr -d ' ')
  echo "  ${BOLD}Shared Package${NC}"
  echo "    ${BOLD}Status:${NC}   ${GREEN}✓ Ready${NC}"
  echo "    ${BOLD}Source:${NC}   ${CYAN}${SOURCE_FILES}${NC} TypeScript files"
else
  echo "  ${BOLD}Shared Package${NC}"
  echo "    ${BOLD}Status:${NC}   ${YELLOW}✗ Missing${NC}"
  echo "    ${BOLD}Source:${NC}   ${GRAY}-${NC}"
fi
echo ""

NODE_VERSION=$(node --version 2>/dev/null || echo "N/A")
PNPM_VERSION=$(pnpm --version 2>/dev/null || echo "N/A")

echo "${BOLD}${CYAN}🔧 Build Environment${NC}"
echo ""
echo "  ${BOLD}Node.js:${NC} ${GREEN}${NODE_VERSION}${NC}"
echo "  ${BOLD}pnpm:${NC}   ${GREEN}${PNPM_VERSION}${NC}"
echo ""

echo "${BOLD}${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
if [ -n "$DURATION_TEXT" ]; then
  echo "${BOLD}  Build finished at ${GREEN}${BUILD_TIME}${NC} ${BOLD}on ${GREEN}${BUILD_DATE}${NC} ${BOLD}(Duration: ${CYAN}${DURATION_TEXT}${NC}${BOLD})${NC}"
else
  echo "${BOLD}  Build finished at ${GREEN}${BUILD_TIME}${NC} ${BOLD}on ${GREEN}${BUILD_DATE}${NC}"
fi
echo "${BOLD}${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
