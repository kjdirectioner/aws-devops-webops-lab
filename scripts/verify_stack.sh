#!/bin/bash

set -euo pipefail

TARGET_URL="http://$1"
MAX_RETRIES=12

for (( i=1; i<=MAX_RETRIES; i++ )); do
  STATUS_CODE=$(curl -sS -o /dev/null -w "%{http_code}" -m 5 "$TARGET_URL" || true)

  if [[ "$STATUS_CODE" -eq 200 ]]; then
    break
  fi

  echo "No luck, attempt $i failed ($STATUS_CODE)"
  if (( i < MAX_RETRIES )); then
    sleep 5
  fi
done

if [[ "$STATUS_CODE" -ne 200 ]]; then
  echo "No luck after $MAX_RETRIES attempts, server returned $STATUS_CODE" >&2
  exit 1
fi

BODY=$(curl -sS -m 5 "$TARGET_URL")
if echo "$BODY" | grep -q "Successfully Deployed on AWS EC2 Ubuntu! with Nginx"; then
  echo "OK: Got a 200 and found the expected text. All good!"
else
  echo "ERROR: Got 200, but expected text is missing" >&2
  exit 1
fi