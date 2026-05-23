#!/usr/bin/env bash
# .claude/hooks/block-dangerous.sh
# PreToolUse hook for Bash. Blocks destructive or secret-leaking commands.
# Reads tool input JSON from stdin, emits {"decision":"approve"|"block","reason":"..."}.

set -euo pipefail

INPUT=$(cat)
COMMAND=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null || true)

if [ -z "${COMMAND:-}" ]; then
  printf '{"decision":"approve"}\n'
  exit 0
fi

emit_block() {
  reason="$1"
  # Escape double quotes in the reason for JSON safety.
  esc=$(printf '%s' "$reason" | sed 's/"/\\"/g')
  printf '{"decision":"block","reason":"%s"}\n' "$esc"
  exit 0
}

# Always-blocked destructive patterns (case-insensitive).
declare -a BLOCKED=(
  'rm[[:space:]]+-rf?[[:space:]]+/'
  'rm[[:space:]]+-rf?[[:space:]]+~'
  'rm[[:space:]]+-rf?[[:space:]]+\\\$HOME'
  'rm[[:space:]]+-rf?[[:space:]]+\*'
  'rm[[:space:]]+-fr?[[:space:]]+/'
  'git[[:space:]]+push[[:space:]]+.*--force'
  'git[[:space:]]+push[[:space:]]+-f([[:space:]]|$)'
  'git[[:space:]]+push[[:space:]]+origin[[:space:]]+main'
  'git[[:space:]]+push[[:space:]]+origin[[:space:]]+master'
  'git[[:space:]]+reset[[:space:]]+--hard[[:space:]]+origin'
  'git[[:space:]]+clean[[:space:]]+-fd?'
  'git[[:space:]]+branch[[:space:]]+-D'
  'DROP[[:space:]]+TABLE'
  'DROP[[:space:]]+DATABASE'
  'TRUNCATE[[:space:]]+TABLE'
  'DELETE[[:space:]]+FROM[[:space:]]+(trades|positions|audit_events|equity_curve|orders|fills)'
  'curl[[:space:]]+.*\|[[:space:]]*(bash|sh)'
  'wget[[:space:]]+.*\|[[:space:]]*(bash|sh)'
  ':(){:\|:&};:'
  'mkfs\.'
  'dd[[:space:]]+if='
  'chmod[[:space:]]+777[[:space:]]+/'
)

for pattern in "${BLOCKED[@]}"; do
  if printf '%s' "$COMMAND" | grep -qiE "$pattern"; then
    emit_block "Blocked dangerous pattern: $pattern. If intentional, run manually outside Claude Code with operator approval."
  fi
done

# Block any cat/less/more/head/tail/cp/mv touching .env files (.env.example is fine).
if printf '%s' "$COMMAND" | grep -qE '(cat|less|more|head|tail|cp|mv)[[:space:]]+.*\.env([^.]|$)'; then
  if ! printf '%s' "$COMMAND" | grep -qE '\.env\.example'; then
    emit_block "Blocked: command accesses .env. Use .env.example or Pydantic Settings loader instead."
  fi
fi

# Block any command that would print/echo secrets directly.
if printf '%s' "$COMMAND" | grep -qiE '(echo|printf|cat|export)[[:space:]]+.*(API[_-]?KEY|SECRET[_-]?KEY|ACCESS[_-]?TOKEN|ANTHROPIC[_-]?API[_-]?KEY|OPENAI[_-]?API[_-]?KEY|ALPACA[_-]?.*KEY)'; then
  emit_block "Blocked: command may expose secrets. Use Pydantic Settings loader via src/trading_bot/config.py."
fi

# Warn (do not block) on edits to risk module (Bash side — covers sed/awk/perl edits).
if printf '%s' "$COMMAND" | grep -qE '(sed|awk|perl|sd)[[:space:]]+.*src/trading_bot/risk/'; then
  emit_block "Blocked: shell-edit of risk module. Risk constants require a code change + commit with rationale, not in-place sed."
fi

printf '{"decision":"approve"}\n'
