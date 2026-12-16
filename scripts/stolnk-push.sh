#!/usr/bin/env bash
set -euo pipefail

# stolnk-push.sh — Push a file from terminal or AI agent to a Stolnk iPhone inbox.
# Usage:
#   STOLNK_INBOX=ryan ./stolnk-push.sh ./report.html
#   ./stolnk-push.sh ./report.html ryan.stolnk.com

usage() {
  cat >&2 <<'EOF'
Usage: stolnk-push.sh <file> [inbox]

Arguments:
  file   Path to the file to send (max 95 MiB via terminal route)
  inbox  Optional Stolnk name or URL (e.g. "ryan" or "https://ryan.stolnk.com").
         Falls back to $STOLNK_INBOX if omitted.

Environment:
  STOLNK_INBOX     Default inbox name or full URL
  STOLNK_PASSWORD  Optional inbox password (if password-protected)
EOF
  exit 1
}

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  usage
fi

FILE_PATH="$1"
INBOX_RAW="${2:-${STOLNK_INBOX:-}}"

if [[ -z "$INBOX_RAW" ]]; then
  echo "Error: No inbox specified. Pass [inbox] or set STOLNK_INBOX." >&2
  exit 1
fi

if [[ ! -f "$FILE_PATH" ]]; then
  echo "Error: File not found: $FILE_PATH" >&2
  exit 1
fi

# Prefer local stolnk-cli when available (supports E2EE, LAN/P2P, and files up to 20 GB).
if command -v stolnk-cli >/dev/null 2>&1; then
  CLI_ARGS=(send "$FILE_PATH" --to "$INBOX_RAW")
  if [[ -n "${STOLNK_PASSWORD:-}" ]]; then
    CLI_ARGS+=(--password "$STOLNK_PASSWORD")
  fi
  exec stolnk-cli "${CLI_ARGS[@]}"
fi

# Fallback: Check 95 MiB limit (99,614,720 bytes) for anonymous curl route.
MAX_BYTES=$((95 * 1024 * 1024))
FILE_SIZE=$(wc -c < "$FILE_PATH" | tr -d ' ')
if [[ "$FILE_SIZE" -gt "$MAX_BYTES" ]]; then
  echo "Error: File is $((FILE_SIZE / 1024 / 1024)) MiB, exceeding the 95 MiB terminal limit." >&2
  echo "Tip: Install stolnk-cli or open the inbox URL in a browser to send larger files (up to 20 GB)." >&2
  exit 1
fi

# Normalize inbox URL
if [[ "$INBOX_RAW" == http://* || "$INBOX_RAW" == https://* ]]; then
  INBOX_URL="${INBOX_RAW%/}"
elif [[ "$INBOX_RAW" == *.* ]]; then
  INBOX_URL="https://${INBOX_RAW%/}"
else
  INBOX_URL="https://${INBOX_RAW}.stolnk.com"
fi

# Escape backslashes and double quotes so curl -F handles filenames containing ';' or ','.
ESCAPED_PATH="${FILE_PATH//\\/\\\\}"
ESCAPED_PATH="${ESCAPED_PATH//\"/\\\"}"

CURL_ARGS=(-sS)
if curl --help all 2>/dev/null | grep -q -- '--fail-with-body'; then
  CURL_ARGS+=(--fail-with-body)
else
  CURL_ARGS+=(-f)
fi
if [[ -n "${STOLNK_PASSWORD:-}" ]]; then
  CURL_ARGS+=(--form-string "password=${STOLNK_PASSWORD}")
fi
CURL_ARGS+=(-F "file=@\"${ESCAPED_PATH}\"" "$INBOX_URL")

curl "${CURL_ARGS[@]}"
echo
