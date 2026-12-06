#!/usr/bin/env bash
# PreCompact hook. Runs only on `/compact checkpoint [focus...]`; plain /compact is untouched.
# A headless claude reads the transcript tail and decides whether anything is worth saving;
# if so, notes go to the session scratchpad (fallback ~/.claude/checkpoints/).
# checkpoint-sessionstart.sh then points the post-compact agent at the file.
set -euo pipefail

input=$(cat)
instructions=$(jq -r '.custom_instructions // ""' <<<"$input")
[[ "$instructions" =~ ^[[:space:]]*checkpoint ]] || exit 0

session_id=$(jq -r '.session_id' <<<"$input")
transcript=$(jq -r '.transcript_path' <<<"$input")
cwd=$(jq -r '.cwd' <<<"$input")
focus=${instructions#*checkpoint}

scratchpad="/private/tmp/claude-$(id -u)/$(tr '/' '-' <<<"$cwd")/$session_id/scratchpad"
[[ -d "$scratchpad" ]] || scratchpad="$HOME/.claude/checkpoints/$session_id"
mkdir -p "$scratchpad"
out="$scratchpad/checkpoint.md"

# Text + tool calls only (no thinking, tool results truncated), last ~150k chars.
conversation=$(jq -r '
  select(.type == "user" or .type == "assistant") | .type as $role | .message.content |
  if type == "string" then "\($role): \(.)"
  else .[] |
    if .type == "text" then "\($role): \(.text)"
    elif .type == "tool_use" then "\($role) tool \(.name): \(.input | tojson | .[0:400])"
    elif .type == "tool_result" then "result: \(.content | tostring | .[0:400])"
    else empty end
  end' "$transcript" | tail -c 150000)

prompt="You are checkpointing a coding session before its context is compacted. Below is the transcript tail.
Write notes that would be lost or blurred by a summary: decisions and their reasons, exact IDs/paths/commands/numbers,
open threads, what was tried and failed, next steps. Terse markdown, no preamble, no code fence around the whole answer.
If nothing is worth saving beyond what a normal summary keeps, output exactly: NOTHING
${focus:+Extra focus from user: $focus}

<transcript>
$conversation
</transcript>"

notes=$(cd "$cwd" && claude -p --model sonnet --tools "" --no-session-persistence --setting-sources "" <<<"$prompt")

if [[ "$notes" == "NOTHING" || -z "$notes" ]]; then
  echo '{"systemMessage": "checkpoint: nothing worth saving"}'
  exit 0
fi

{ printf '\n## Checkpoint %s\n\n' "$(date '+%Y-%m-%d %H:%M')"; printf '%s\n' "$notes"; } >>"$out"
touch "$scratchpad/.checkpoint-pending"
jq -n --arg p "$out" '{systemMessage: "checkpoint saved to \($p)"}'
