#!/usr/bin/env bash
# .claude/hooks/check-secrets.sh
# PreToolUse hook for Write|Edit. Blocks commits of secret patterns and .env edits.
# Reads tool input JSON from stdin, emits {"decision":"approve"|"block","reason":"..."}.

set -euo pipefail

INPUT=$(cat)
FILE_PATH=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null || true)
CONTENT=$(printf '%s' "$INPUT" | jq -r '.tool_input.content // .tool_input.new_string // empty' 2>/dev/null || true)

emit_block() {
  reason="$1"
  esc=$(printf '%s' "$reason" | sed 's/"/\\"/g')
  printf '{"decision":"block","reason":"%s"}\n' "$esc"
  exit 0
}

# Block writes to .env files (.env.example is allowed).
if [ -n "${FILE_PATH:-}" ]; then
  base=$(basename "$FILE_PATH")
  case "$base" in
    .env|.env.local|.env.production|.env.staging|.env.dev|.env.live)
      emit_block "Blocked: cannot write to $base. Use .env.example template; operator manages real .env locally."
      ;;
  esac
  case "$FILE_PATH" in
    *secrets/*|*credentials/*|*keys/*)
      emit_block "Blocked: write into secrets/credentials/keys directory."
      ;;
    *.key|*.pem|*.p12)
      emit_block "Blocked: write to key/cert file."
      ;;
  esac
fi

if [ -z "${CONTENT:-}" ]; then
  printf '{"decision":"approve"}\n'
  exit 0
fi

# Scan content for common secret patterns.
declare -a PATTERNS=(
  'sk-ant-[a-zA-Z0-9_-]{40,}'           # Anthropic API key
  'sk-[a-zA-Z0-9]{40,}'                  # OpenAI API key
  'AKIA[0-9A-Z]{16}'                     # AWS access key ID
  'aws_secret_access_key[[:space:]]*=[[:space:]]*["]?[A-Za-z0-9/+=]{30,}'
  'ghp_[a-zA-Z0-9]{36}'                  # GitHub PAT (classic)
  'github_pat_[a-zA-Z0-9_]{60,}'         # GitHub fine-grained PAT
  'gho_[a-zA-Z0-9]{36}'                  # GitHub OAuth
  'AIzaSy[a-zA-Z0-9_-]{33}'              # Google API key
  'xox[baprs]-[a-zA-Z0-9-]{10,}'         # Slack
  'PK[A-Z0-9]{18}'                       # Alpaca key prefix
  'BEGIN[[:space:]]+(RSA|OPENSSH|EC|DSA|PGP)[[:space:]]+PRIVATE[[:space:]]+KEY'
  'TELEGRAM[_-]?BOT[_-]?TOKEN[[:space:]]*=[[:space:]]*["]?[0-9]{9,}:[A-Za-z0-9_-]{30,}'
)

for pattern in "${PATTERNS[@]}"; do
  if printf '%s' "$CONTENT" | grep -qE "$pattern"; then
    emit_block "Detected secret pattern matching: $pattern. NEVER hardcode secrets. Use .env via Pydantic Settings."
  fi
done

printf '{"decision":"approve"}\n'
