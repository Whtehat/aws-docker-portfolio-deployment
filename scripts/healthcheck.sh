#!/usr/bin/env bash
# healthcheck.sh - Check that /health.txt returns HTTP 200 and log the result.
# Exit 0 if the site is healthy, exit 1 otherwise.
# Optional: HEALTH_URL=http://localhost:8080/health.txt ./scripts/healthcheck.sh

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
URL="${HEALTH_URL:-http://localhost/health.txt}"
LOG_FILE="${HEALTH_LOG:-$PROJECT_DIR/logs/healthcheck.log}"
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"

if ! command -v curl >/dev/null 2>&1; then
  echo "Error: curl is not installed." >&2
  exit 1
fi

mkdir -p "$(dirname "$LOG_FILE")" || {
  echo "Error: could not create log folder." >&2
  exit 1
}

HTTP_CODE="$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$URL")"
CURL_EXIT=$?

if [ "$CURL_EXIT" -ne 0 ]; then
  echo "$TIMESTAMP FAIL $URL curl-error-$CURL_EXIT" >> "$LOG_FILE"
  echo "Health check failed: could not reach $URL (curl error $CURL_EXIT)" >&2
  exit 1
fi

if [ "$HTTP_CODE" = "200" ]; then
  echo "$TIMESTAMP OK $URL HTTP 200" >> "$LOG_FILE"
  echo "Health check OK: $URL returned HTTP 200"
  exit 0
else
  echo "$TIMESTAMP FAIL $URL HTTP $HTTP_CODE" >> "$LOG_FILE"
  echo "Health check failed: $URL returned HTTP $HTTP_CODE" >&2
  exit 1
fi
