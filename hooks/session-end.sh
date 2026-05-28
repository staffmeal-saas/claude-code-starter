#!/usr/bin/env bash
# session-end.sh — Append silencieusement un résumé de session dans ~/notes/daily/YYYY-MM-DD.md
#
# Hook event : SessionEnd
# Doc        : https://docs.claude.com/claude-code/hooks
#
# Config : par défaut écrit dans ~/notes/. Override avec CLAUDE_NOTES_DIR dans settings.json → env.
# Désactiver : crée le fichier ~/.claude/.no-session-log, ou retire le hook de settings.json.

set -uo pipefail

# Échappatoire
[ -f "$HOME/.claude/.no-session-log" ] && exit 0

NOTES_DIR="${CLAUDE_NOTES_DIR:-$HOME/notes}"
DAILY_DIR="$NOTES_DIR/daily"
mkdir -p "$DAILY_DIR" 2>/dev/null || exit 0

today=$(date +%Y-%m-%d)
now=$(date +%H:%M)
daily_file="$DAILY_DIR/$today.md"

input=$(cat 2>/dev/null || echo "{}")
session_id=$(echo "$input" | jq -r '.session_id // "unknown"' 2>/dev/null | head -c 8)
transcript=$(echo "$input" | jq -r '.transcript_path // ""' 2>/dev/null)
reason=$(echo "$input" | jq -r '.reason // "end"' 2>/dev/null)
cwd=$(pwd)
project=$(basename "$cwd")

# Tente d'extraire le premier prompt utilisateur du transcript JSONL
first_prompt=""
tool_calls=0
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
  first_prompt=$(jq -r 'select(.type == "user") | .message.content // ""' "$transcript" 2>/dev/null | \
                 grep -vE '^<|^\[' | head -1 | tr '\n' ' ' | head -c 140 || echo "")
  tool_calls=$(jq -r 'select(.type == "assistant") | .message.content[]? | select(.type == "tool_use") | .name' "$transcript" 2>/dev/null | wc -l | tr -d ' ')
fi

# Header du fichier si nouveau
if [ ! -f "$daily_file" ]; then
  {
    echo "# $today"
    echo ""
  } > "$daily_file"
fi

# Append le bloc de session
{
  echo "## $now — \`$project\` *(session \`$session_id\`, $reason)*"
  [ -n "$first_prompt" ] && echo "- **Prompt initial :** $first_prompt"
  [ "$tool_calls" -gt 0 ] && echo "- **Tool calls :** $tool_calls"
  echo "- **CWD :** \`$cwd\`"
  echo ""
} >> "$daily_file"

exit 0
