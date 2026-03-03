#!/usr/bin/env bash
# Generate a markdown link for a Jira issue using jira-cli.
# Usage: jira-md-link.sh [--format bare|key|full] ISSUE-KEY
# Formats: bare = URL only; key = [KEY](URL); full = [KEY Summary](URL) (default)

set -e

FORMAT=full
while [[ $# -gt 0 ]]; do
  case "$1" in
    --format)
      FORMAT="${2:-full}"
      if [[ "$FORMAT" != "bare" && "$FORMAT" != "key" && "$FORMAT" != "full" ]]; then
        echo "Invalid --format: $FORMAT (must be bare, key, or full)" >&2
        exit 1
      fi
      shift 2
      ;;
    -*)
      echo "Unknown option: $1" >&2
      echo "Usage: $(basename "$0") [--format bare|key|full] ISSUE-KEY" >&2
      exit 1
      ;;
    *)
      KEY="$1"
      shift
      break
      ;;
  esac
done

if [[ -z "${KEY:-}" ]]; then
  echo "Usage: $(basename "$0") [--format bare|key|full] ISSUE-KEY" >&2
  echo "Example: $(basename "$0") CHANGE-12345" >&2
  echo "Example: $(basename "$0") --format key CHANGE-12345" >&2
  exit 1
fi
RAW=$(jira issue view "$KEY" --raw 2>/dev/null) || {
  echo "Failed to fetch issue $KEY (is jira-cli configured and KEY valid?)" >&2
  exit 1
}

# Parse JSON: key, fields.summary, and base URL from self (e.g. https://change.atlassian.net/rest/api/3/issue/12345)
# Requires jq
if ! command -v jq &>/dev/null; then
  echo "jq is required. Install with: brew install jq" >&2
  exit 1
fi

SUMMARY=$(echo "$RAW" | jq -r '.fields.summary // empty')
if [[ -z "$SUMMARY" ]]; then
  SUMMARY="$KEY"
fi

# Derive base URL from API self link (e.g. https://change.atlassian.net/rest/api/3/issue/12345 -> https://change.atlassian.net)
SELF=$(echo "$RAW" | jq -r '.self // empty')
if [[ -n "$SELF" ]]; then
  BASE_URL=$(echo "$SELF" | sed -E 's|(https?://[^/]+).*|\1|')
else
  # Fallback: read from jira-cli config if present
  CONFIG="${JIRA_CONFIG_FILE:-$HOME/.config/.jira/.config.yml}"
  if [[ -f "$CONFIG" ]]; then
    BASE_URL=$(grep -E '^server:' "$CONFIG" 2>/dev/null | head -1 | sed 's/^server:[[:space:]]*//')
  fi
  if [[ -z "$BASE_URL" ]]; then
    echo "Could not determine Jira base URL." >&2
    exit 1
  fi
fi

# Escape ] in summary for markdown link text (so ] in summary doesn't break the link)
SUMMARY_ESCAPED="${SUMMARY//\]/\\\]}"

URL="${BASE_URL}/browse/${KEY}"
case "$FORMAT" in
  bare)  echo "$URL" ;;
  key)   echo "[${KEY}](${URL})" ;;
  full)  echo "[[${KEY}] ${SUMMARY_ESCAPED}](${URL})" ;;
  *)     echo "[[${KEY}] ${SUMMARY_ESCAPED}](${URL})" ;;
esac
