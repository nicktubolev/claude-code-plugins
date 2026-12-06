#!/usr/bin/env bash
# SessionStart(compact) hook: if checkpoint-precompact.sh just saved notes, tell the agent where.
set -euo pipefail

input=$(cat)
session_id=$(jq -r '.session_id' <<<"$input")
cwd=$(jq -r '.cwd' <<<"$input")

for dir in "/private/tmp/claude-$(id -u)/$(tr '/' '-' <<<"$cwd")/$session_id/scratchpad" \
           "$HOME/.claude/checkpoints/$session_id"; do
  if [[ -f "$dir/.checkpoint-pending" ]]; then
    rm "$dir/.checkpoint-pending"
    jq -n --arg p "$dir/checkpoint.md" '{hookSpecificOutput: {hookEventName: "SessionStart",
      additionalContext: "Before compaction, checkpoint notes were saved to \($p). Read it before continuing the task."}}'
    exit 0
  fi
done
