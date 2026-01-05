#!/usr/bin/env sh

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
GRAY='\033[0;37m'
BOLD='\033[1m'
NC='\033[0m'

START_TIME=$(date +%s)

./scripts/build-start.sh

echo ""
echo "${BOLD}${BLUE}⚙️  Building...${NC}"
echo ""

BUILD_OUTPUT=$(mktemp)

BUILD_MODE=1 turbo build > "$BUILD_OUTPUT" 2>&1
BUILD_EXIT_CODE=$?

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
MINUTES=$((DURATION / 60))
SECONDS=$((DURATION % 60))

get_status_icon() {
  local status=$1
  if [ "$status" = "GREEN" ]; then
    echo "${GREEN}✓${NC}"
  elif [ "$status" = "YELLOW" ]; then
    echo "${YELLOW}✗${NC}"
  else
    echo "${GRAY}○${NC}"
  fi
}

echo "${BOLD}${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "${BOLD}${CYAN}📊 Build Summary${NC}"
echo ""

TASKS_INFO=$(grep -E "^\s*Tasks:" "$BUILD_OUTPUT" | tail -1 | sed 's/^[ \t]*//' | sed 's/Tasks:/Total tasks/')
CACHED_INFO=$(grep -E "^\s*Cached:" "$BUILD_OUTPUT" | tail -1 | sed 's/^[ \t]*//' | sed 's/Cached:/Cached tasks/')
TIME_INFO=$(grep -E "^\s*Time:" "$BUILD_OUTPUT" | tail -1 | sed 's/^[ \t]*//' | sed 's/Time:/Build time/')

SUCCESSFUL_TASKS=$(echo "$TASKS_INFO" | grep -oE "[0-9]+ successful" | grep -oE "[0-9]+" || echo "0")
TOTAL_TASKS=$(echo "$TASKS_INFO" | grep -oE "[0-9]+ total" | grep -oE "[0-9]+" || echo "0")
CACHED_COUNT=$(echo "$CACHED_INFO" | grep -oE "[0-9]+ cached" | grep -oE "[0-9]+" || echo "0")
EXECUTED_TASKS=$((TOTAL_TASKS - CACHED_COUNT))

echo "  ${BOLD}Total tasks:${NC} ${GREEN}${SUCCESSFUL_TASKS}${NC}/${CYAN}${TOTAL_TASKS}${NC} successful"
if [ -n "$CACHED_INFO" ] && [ "$TOTAL_TASKS" -gt 0 ]; then
  CACHE_PERCENTAGE=$((CACHED_COUNT * 100 / TOTAL_TASKS))
  echo "  ${BOLD}Cached:${NC} ${GREEN}${CACHED_COUNT}${NC} (${CYAN}${CACHE_PERCENTAGE}%${NC}), ${BOLD}Executed:${NC} ${GREEN}${EXECUTED_TASKS}${NC}"
fi
if [ -n "$TIME_INFO" ]; then
  echo "  ${BOLD}Build time:${NC} ${CYAN}$(echo "$TIME_INFO" | sed 's/Build time: //')${NC}"
fi

echo ""
echo "${BOLD}${CYAN}📋 Task Status${NC}"
echo ""

check_status() {
  local package=$1
  local task=$2
  local output_file=$3

  if grep -q "${package}:${task}.*success\|${package}:${task}.*successful\|${package}:${task}.*cache hit" "$output_file"; then
    echo "GREEN"
  elif grep -q "${package}:${task}.*exited.*1\|${package}:${task}.*ERROR\|${package}:${task}.*Failed" "$output_file"; then
    echo "YELLOW"
  else
    echo "GRAY"
  fi
}

SHARED_LINT=$(check_status "@sn/shared" "lint" "$BUILD_OUTPUT")
SHARED_TEST=$(check_status "@sn/shared" "test" "$BUILD_OUTPUT")
SHARED_BUILD=$(check_status "@sn/shared" "build" "$BUILD_OUTPUT")
if [ -d "packages/shared/src" ]; then
  SHARED_STATUS="GREEN"
else
  SHARED_STATUS="YELLOW"
fi

echo "  ${BOLD}@sn/shared${NC}"
echo "    ${BOLD}Lint:${NC}   $(get_status_icon "$SHARED_LINT")"
echo "    ${BOLD}Test:${NC}   $(get_status_icon "$SHARED_TEST")"
echo "    ${BOLD}Build:${NC}  $(get_status_icon "$SHARED_BUILD")"
echo "    ${BOLD}Status:${NC} $(get_status_icon "$SHARED_STATUS")"
echo ""

API_LINT=$(check_status "api" "lint" "$BUILD_OUTPUT")
API_TEST=$(check_status "api" "test" "$BUILD_OUTPUT")
API_BUILD=$(check_status "api" "build" "$BUILD_OUTPUT")
if [ -f "apps/api/dist/app.js" ]; then
  API_STATUS="GREEN"
else
  API_STATUS="YELLOW"
fi

echo "  ${BOLD}api (backend)${NC}"
echo "    ${BOLD}Lint:${NC}   $(get_status_icon "$API_LINT")"
echo "    ${BOLD}Test:${NC}   $(get_status_icon "$API_TEST")"
echo "    ${BOLD}Build:${NC}  $(get_status_icon "$API_BUILD")"
echo "    ${BOLD}Status:${NC} $(get_status_icon "$API_STATUS")"
echo ""

WEB_LINT=$(check_status "web" "lint" "$BUILD_OUTPUT")
WEB_TEST=$(check_status "web" "test" "$BUILD_OUTPUT")
WEB_BUILD=$(check_status "web" "build" "$BUILD_OUTPUT")
if [ -d "apps/web/.next" ]; then
  WEB_STATUS="GREEN"
else
  WEB_STATUS="YELLOW"
fi

echo "  ${BOLD}web (frontend)${NC}"
echo "    ${BOLD}Lint:${NC}   $(get_status_icon "$WEB_LINT")"
echo "    ${BOLD}Test:${NC}   $(get_status_icon "$WEB_TEST")"
echo "    ${BOLD}Build:${NC}  $(get_status_icon "$WEB_BUILD")"
echo "    ${BOLD}Status:${NC} $(get_status_icon "$WEB_STATUS")"
echo ""

echo "${BOLD}${CYAN}📈 Test Statistics${NC}"
echo ""

SHARED_TEST_LINE=$(grep -E "@sn/shared:test.*Test Files.*passed" "$BUILD_OUTPUT" | tail -1)
SHARED_TEST_FILES="0"
SHARED_TEST_COUNT="0"
SHARED_TEST_STATUS="SKIPPED"
if [ -n "$SHARED_TEST_LINE" ]; then
  SHARED_TEST_FILES=$(echo "$SHARED_TEST_LINE" | grep -oE "[0-9]+ passed" | head -1 | sed 's/ passed//' || echo "0")
  SHARED_TEST_COUNT=$(echo "$SHARED_TEST_LINE" | grep -oE "Tests.*[0-9]+ passed" | grep -oE "[0-9]+ passed" | head -1 | sed 's/ passed//' || echo "0")
  if [ -n "$SHARED_TEST_FILES" ] && [ "$SHARED_TEST_FILES" != "0" ]; then
    SHARED_TEST_STATUS="PASSED"
  fi
fi
if grep -q "@sn/shared:test.*exited.*1" "$BUILD_OUTPUT"; then
  SHARED_TEST_STATUS="FAILED"
fi

echo "  ${BOLD}@sn/shared${NC}"
echo "    ${BOLD}Test files:${NC} ${CYAN}${SHARED_TEST_FILES}${NC}"
echo "    ${BOLD}Tests:${NC}     ${CYAN}${SHARED_TEST_COUNT}${NC}"
echo "    ${BOLD}Status:${NC}    $(get_status_icon "$(echo "$SHARED_TEST_STATUS" | tr '[:upper:]' '[:lower:]' | sed 's/passed/GREEN/; s/failed/YELLOW/; s/skipped/GRAY/')")"
echo ""

API_TEST_LINE=$(grep -E "api:test.*Test Files.*passed" "$BUILD_OUTPUT" | tail -1)
API_TEST_FILES="0"
API_TEST_COUNT="0"
API_TEST_STATUS="SKIPPED"
if [ -n "$API_TEST_LINE" ]; then
  API_TEST_FILES=$(echo "$API_TEST_LINE" | grep -oE "[0-9]+ passed" | head -1 | sed 's/ passed//' || echo "0")
  API_TEST_COUNT=$(echo "$API_TEST_LINE" | grep -oE "Tests.*[0-9]+ passed" | grep -oE "[0-9]+ passed" | head -1 | sed 's/ passed//' || echo "0")
  if [ -n "$API_TEST_FILES" ] && [ "$API_TEST_FILES" != "0" ]; then
    API_TEST_STATUS="PASSED"
  fi
fi
if grep -q "api:test.*exited.*1" "$BUILD_OUTPUT"; then
  API_TEST_STATUS="FAILED"
fi

echo "  ${BOLD}api${NC}"
echo "    ${BOLD}Test files:${NC} ${CYAN}${API_TEST_FILES}${NC}"
echo "    ${BOLD}Tests:${NC}     ${CYAN}${API_TEST_COUNT}${NC}"
echo "    ${BOLD}Status:${NC}    $(get_status_icon "$(echo "$API_TEST_STATUS" | tr '[:upper:]' '[:lower:]' | sed 's/passed/GREEN/; s/failed/YELLOW/; s/skipped/GRAY/')")"
echo ""

WEB_TEST_LINE=$(grep -E "web:test.*Test Files.*passed" "$BUILD_OUTPUT" | tail -1)
WEB_TEST_FILES="0"
WEB_TEST_COUNT="0"
WEB_TEST_STATUS="SKIPPED"
if [ -n "$WEB_TEST_LINE" ]; then
  WEB_TEST_FILES=$(echo "$WEB_TEST_LINE" | grep -oE "[0-9]+ passed" | head -1 | sed 's/ passed//' || echo "0")
  WEB_TEST_COUNT=$(echo "$WEB_TEST_LINE" | grep -oE "Tests.*[0-9]+ passed" | grep -oE "[0-9]+ passed" | head -1 | sed 's/ passed//' || echo "0")
  if [ -n "$WEB_TEST_FILES" ] && [ "$WEB_TEST_FILES" != "0" ]; then
    WEB_TEST_STATUS="PASSED"
  fi
fi
if grep -q "web:test.*exited.*1" "$BUILD_OUTPUT"; then
  WEB_TEST_STATUS="FAILED"
fi

echo "  ${BOLD}web${NC}"
echo "    ${BOLD}Test files:${NC} ${CYAN}${WEB_TEST_FILES}${NC}"
echo "    ${BOLD}Tests:${NC}     ${CYAN}${WEB_TEST_COUNT}${NC}"
echo "    ${BOLD}Status:${NC}    $(get_status_icon "$(echo "$WEB_TEST_STATUS" | tr '[:upper:]' '[:lower:]' | sed 's/passed/GREEN/; s/failed/YELLOW/; s/skipped/GRAY/')")"
echo ""

if [ $BUILD_EXIT_CODE -ne 0 ]; then
  echo "${BOLD}${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo "${BOLD}${YELLOW}⚠️  Build Errors${NC}"
  echo ""

  ERROR_COUNT=0

  if grep -q "@sn/shared.*exited.*1\|@sn/shared.*ERROR\|@sn/shared.*Failed\|@sn/shared.*error:" "$BUILD_OUTPUT"; then
    ERROR_COUNT=$((ERROR_COUNT + 1))
    echo "  ${BOLD}${YELLOW}[@sn/shared]${NC}"
    grep "@sn/shared" "$BUILD_OUTPUT" | grep -E "ERROR|Error|error:|Failed|failed|exited.*1|ELIFECYCLE" | head -5 | while read -r line; do
      CLEAN_LINE=$(echo "$line" | sed 's/^[^:]*://' | sed 's/^[ \t]*//' | head -c 70)
      if [ -n "$CLEAN_LINE" ]; then
        echo "    ${YELLOW}•${NC} $CLEAN_LINE"
      fi
    done
    echo ""
  fi

  if grep -q "api.*exited.*1\|api.*ERROR\|api.*Failed\|api.*error:\|api.*ELIFECYCLE" "$BUILD_OUTPUT"; then
    ERROR_COUNT=$((ERROR_COUNT + 1))
    echo "  ${BOLD}${YELLOW}[api]${NC}"
    grep "^api:" "$BUILD_OUTPUT" | grep -E "ERROR|Error|error:|Failed|failed|exited.*1|ELIFECYCLE|ReferenceError|TypeError" | head -8 | while read -r line; do
      CLEAN_LINE=$(echo "$line" | sed 's/^api://' | sed 's/^[ \t]*//' | head -c 70)
      if [ -n "$CLEAN_LINE" ]; then
        echo "    ${YELLOW}•${NC} $CLEAN_LINE"
      fi
    done
    if ! grep -q "^api:" "$BUILD_OUTPUT" | grep -E "ERROR|Error|error:"; then
      grep -E "api.*build.*ERROR|api.*build.*Error|api.*build.*error|api.*build.*Failed|api.*build.*exited.*1" "$BUILD_OUTPUT" | head -5 | while read -r line; do
        CLEAN_LINE=$(echo "$line" | sed 's/^[^:]*://' | sed 's/^[ \t]*//' | head -c 70)
        if [ -n "$CLEAN_LINE" ]; then
          echo "    ${YELLOW}•${NC} $CLEAN_LINE"
        fi
      done
    fi
    echo ""
  fi

  if grep -q "web.*exited.*1\|web.*ERROR\|web.*Failed\|web.*error:\|web.*Failed to compile\|web.*ELIFECYCLE" "$BUILD_OUTPUT"; then
    ERROR_COUNT=$((ERROR_COUNT + 1))
    echo "  ${BOLD}${YELLOW}[web]${NC}"
    grep "^web:" "$BUILD_OUTPUT" | grep -E "ERROR|Error|error:|Failed|failed|exited.*1|ELIFECYCLE|Failed to compile|Type error" | head -8 | while read -r line; do
      CLEAN_LINE=$(echo "$line" | sed 's/^web://' | sed 's/^[ \t]*//' | head -c 70)
      if [ -n "$CLEAN_LINE" ]; then
        echo "    ${YELLOW}•${NC} $CLEAN_LINE"
      fi
    done
    if ! grep -q "^web:" "$BUILD_OUTPUT" | grep -E "ERROR|Error|error:"; then
      grep -E "web.*build.*ERROR|web.*build.*Error|web.*build.*error|web.*build.*Failed|web.*Failed to compile" "$BUILD_OUTPUT" | head -5 | while read -r line; do
        CLEAN_LINE=$(echo "$line" | sed 's/^[^:]*://' | sed 's/^[ \t]*//' | head -c 70)
        if [ -n "$CLEAN_LINE" ]; then
          echo "    ${YELLOW}•${NC} $CLEAN_LINE"
        fi
      done
    fi
    echo ""
  fi

  if [ $ERROR_COUNT -eq 0 ]; then
    echo "  ${BOLD}${YELLOW}General Errors:${NC}"
    grep -E "ERROR|Error|error:|Failed|failed|ELIFECYCLE|ReferenceError|TypeError|SyntaxError" "$BUILD_OUTPUT" | tail -10 | while read -r line; do
      CLEAN_LINE=$(echo "$line" | sed 's/^[^:]*:[^:]*://' | sed 's/^[ \t]*//' | head -c 70)
      if [ -n "$CLEAN_LINE" ]; then
        echo "    ${YELLOW}•${NC} $CLEAN_LINE"
      fi
    done
    echo ""
  fi

  echo "${BOLD}${CYAN}📋 Last Build Output (for debugging)${NC}"
  echo ""
  tail -25 "$BUILD_OUTPUT" | while read -r line; do
    if echo "$line" | grep -qE "ERROR|Error|error:|Failed|failed|exited.*1"; then
      echo "  ${YELLOW}${line}${NC}"
    else
      echo "  ${GRAY}${line}${NC}"
    fi
  done
  echo ""
fi

echo "${BOLD}${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

rm -f "$BUILD_OUTPUT"

if [ $BUILD_EXIT_CODE -eq 0 ]; then
  export BUILD_DURATION_MINUTES=$MINUTES
  export BUILD_DURATION_SECONDS=$SECONDS
  ./scripts/build-summary.sh
else
  RED='\033[0;31m'

  echo ""
  echo "${BOLD}${RED}╔═══════════════════════════════════════════════════════════════╗${NC}"
  echo "${BOLD}${RED}║${NC}                                                               ${BOLD}${RED}║${NC}"
  echo "${BOLD}${RED}║${NC}  ${BOLD}${RED}❌  BUILD FAILED${NC}                                                   ${BOLD}${RED}║${NC}"
  echo "${BOLD}${RED}║${NC}                                                               ${BOLD}${RED}║${NC}"
  echo "${BOLD}${RED}╚═══════════════════════════════════════════════════════════════╝${NC}"
  echo ""
fi

exit $BUILD_EXIT_CODE
