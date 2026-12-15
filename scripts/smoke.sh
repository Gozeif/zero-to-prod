#!/usr/bin/env bash
# Poke a running instance from the outside, the way a user would.
# Usage: ./scripts/smoke.sh [base_url]
set -euo pipefail

BASE="${1:-http://127.0.0.1:8000}"

echo "1) Health check"
curl -fsS "$BASE/health"; echo

echo "2) Shorten a link"
RESPONSE="$(curl -fsS -X POST "$BASE/links" \
  -H 'Content-Type: application/json' \
  -d '{"url": "https://roadmap.sh/devops"}')"
echo "$RESPONSE"
CODE="$(echo "$RESPONSE" | sed -E 's/.*"code":"([^"]+)".*/\1/')"

echo "3) Follow it (expect a 307 redirect)"
curl -sS -o /dev/null -w "status=%{http_code} location=%{redirect_url}\n" "$BASE/$CODE"

echo "4) Check the hit counter"
curl -fsS "$BASE/links/$CODE"; echo

echo "Smoke test passed."
