#!/usr/bin/env bash
#
# Health check script for the Client Timesheet App.
# Tests all critical endpoints and reports pass/fail for each.
#
# Usage:
#   ./scripts/health-check.sh [BASE_URL]
#
# Defaults to http://localhost if no URL is provided.
# Exit codes:
#   0 — all checks passed
#   1 — one or more checks failed

set -euo pipefail

BASE_URL="${1:-http://localhost}"
# Strip trailing slash
BASE_URL="${BASE_URL%/}"

PASS=0
FAIL=0
TOTAL=0

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

check() {
  local name="$1"
  local method="$2"
  local url="$3"
  local expected_status="$4"
  local body="${5:-}"
  local extra_headers="${6:-}"

  TOTAL=$((TOTAL + 1))

  local curl_args=(-s -o /tmp/health_check_body -w "%{http_code}" --max-time 10)
  curl_args+=(-X "$method")

  if [ -n "$body" ]; then
    curl_args+=(-H "Content-Type: application/json" -d "$body")
  fi

  if [ -n "$extra_headers" ]; then
    curl_args+=(-H "$extra_headers")
  fi

  local actual_status
  if actual_status=$(curl "${curl_args[@]}" "$url" 2>/dev/null); then
    if [ "$actual_status" = "$expected_status" ]; then
      echo -e "  ${GREEN}PASS${NC}  $name (HTTP $actual_status)"
      PASS=$((PASS + 1))
      return 0
    else
      echo -e "  ${RED}FAIL${NC}  $name — expected HTTP $expected_status, got HTTP $actual_status"
      FAIL=$((FAIL + 1))
      return 1
    fi
  else
    echo -e "  ${RED}FAIL${NC}  $name — connection failed or timed out"
    FAIL=$((FAIL + 1))
    return 1
  fi
}

echo ""
echo "============================================"
echo " Client Timesheet App — Health Check"
echo " Target: $BASE_URL"
echo " Time:   $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
echo "============================================"
echo ""

# -------------------------------------------------------------------
# 1. Core health endpoint
# -------------------------------------------------------------------
echo "--- Core ---"
check "GET /health" \
  GET "$BASE_URL/health" 200

# Validate JSON response body
if [ -f /tmp/health_check_body ]; then
  if grep -q '"status"' /tmp/health_check_body 2>/dev/null; then
    echo -e "  ${GREEN}PASS${NC}  /health response contains status field"
    PASS=$((PASS + 1))
  else
    echo -e "  ${RED}FAIL${NC}  /health response missing status field"
    FAIL=$((FAIL + 1))
  fi
  TOTAL=$((TOTAL + 1))
fi

echo ""

# -------------------------------------------------------------------
# 2. API auth endpoints
# -------------------------------------------------------------------
echo "--- Auth API ---"
check "POST /api/auth/login (valid email)" \
  POST "$BASE_URL/api/auth/login" 200 \
  '{"email":"healthcheck@test.local"}'

# Capture token for authenticated requests
TOKEN=""
if [ -f /tmp/health_check_body ]; then
  TOKEN=$(grep -o '"token":"[^"]*"' /tmp/health_check_body 2>/dev/null | head -1 | cut -d'"' -f4 || true)
fi

check "POST /api/auth/login (invalid body)" \
  POST "$BASE_URL/api/auth/login" 400 \
  '{"email":"not-an-email"}'

check "GET /api/auth/me (no token)" \
  GET "$BASE_URL/api/auth/me" 401

if [ -n "$TOKEN" ]; then
  check "GET /api/auth/me (valid token)" \
    GET "$BASE_URL/api/auth/me" 200 \
    "" "Authorization: Bearer $TOKEN"
fi

echo ""

# -------------------------------------------------------------------
# 3. API clients endpoints
# -------------------------------------------------------------------
echo "--- Clients API ---"
check "GET /api/clients (no auth)" \
  GET "$BASE_URL/api/clients" 401

if [ -n "$TOKEN" ]; then
  check "GET /api/clients (authenticated)" \
    GET "$BASE_URL/api/clients" 200 \
    "" "Authorization: Bearer $TOKEN"

  check "POST /api/clients (create)" \
    POST "$BASE_URL/api/clients" 201 \
    '{"name":"Health Check Test Client","description":"Created by health check script"}' \
    "Authorization: Bearer $TOKEN"

  # Capture client ID for cleanup
  CLIENT_ID=""
  if [ -f /tmp/health_check_body ]; then
    CLIENT_ID=$(grep -o '"id":[0-9]*' /tmp/health_check_body 2>/dev/null | head -1 | cut -d: -f2 || true)
    # Also try string IDs (Lambda/DynamoDB uses UUIDs)
    if [ -z "$CLIENT_ID" ]; then
      CLIENT_ID=$(grep -o '"id":"[^"]*"' /tmp/health_check_body 2>/dev/null | head -1 | cut -d'"' -f4 || true)
    fi
  fi
fi

echo ""

# -------------------------------------------------------------------
# 4. API work entries endpoints
# -------------------------------------------------------------------
echo "--- Work Entries API ---"
check "GET /api/work-entries (no auth)" \
  GET "$BASE_URL/api/work-entries" 401

if [ -n "$TOKEN" ]; then
  check "GET /api/work-entries (authenticated)" \
    GET "$BASE_URL/api/work-entries" 200 \
    "" "Authorization: Bearer $TOKEN"
fi

echo ""

# -------------------------------------------------------------------
# 5. API reports endpoint
# -------------------------------------------------------------------
echo "--- Reports API ---"
check "GET /api/reports (no auth)" \
  GET "$BASE_URL/api/reports" 401

echo ""

# -------------------------------------------------------------------
# 6. Static frontend (production only)
# -------------------------------------------------------------------
echo "--- Frontend ---"
FRONTEND_STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "$BASE_URL/" 2>/dev/null || echo "000")
TOTAL=$((TOTAL + 1))
if [ "$FRONTEND_STATUS" = "200" ] || [ "$FRONTEND_STATUS" = "304" ]; then
  echo -e "  ${GREEN}PASS${NC}  GET / (frontend, HTTP $FRONTEND_STATUS)"
  PASS=$((PASS + 1))
elif [ "$FRONTEND_STATUS" = "404" ]; then
  echo -e "  ${YELLOW}SKIP${NC}  GET / (frontend not served — likely dev mode)"
  TOTAL=$((TOTAL - 1))
else
  echo -e "  ${RED}FAIL${NC}  GET / (frontend, HTTP $FRONTEND_STATUS)"
  FAIL=$((FAIL + 1))
fi

echo ""

# -------------------------------------------------------------------
# 7. Cleanup test data
# -------------------------------------------------------------------
if [ -n "${CLIENT_ID:-}" ] && [ -n "${TOKEN:-}" ]; then
  curl -s -X DELETE "$BASE_URL/api/clients/$CLIENT_ID" \
    -H "Authorization: Bearer $TOKEN" --max-time 10 >/dev/null 2>&1 || true
fi

# -------------------------------------------------------------------
# Summary
# -------------------------------------------------------------------
echo "============================================"
echo " Results: $PASS passed, $FAIL failed, $TOTAL total"
echo "============================================"
echo ""

# Clean up temp file
rm -f /tmp/health_check_body

if [ "$FAIL" -gt 0 ]; then
  echo -e "${RED}HEALTH CHECK FAILED${NC}"
  exit 1
else
  echo -e "${GREEN}ALL CHECKS PASSED${NC}"
  exit 0
fi
