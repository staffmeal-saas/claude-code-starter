#!/usr/bin/env bash
# stop-notify.sh — Notif système quand Claude a fini de répondre.
#
# Hook event : Stop
# Comportement : silencieux si la plateforme ne supporte pas, exit 0 toujours.
# Doc          : https://docs.claude.com/claude-code/hooks
#
# Désactiver : retirer ce hook de settings.json, ou créer un fichier
#              ~/.claude/.no-notify (le script sortira immédiatement).

set -uo pipefail

# Échappatoire rapide
[ -f "$HOME/.claude/.no-notify" ] && exit 0

# Lit le contexte pour personnaliser le message (optionnel)
input=$(cat 2>/dev/null || echo "{}")
session=$(echo "$input" | jq -r '.session_id // ""' 2>/dev/null | head -c 8)

cwd=$(pwd)
project=$(basename "$cwd")
title="Claude Code — ${project}"
message="✅ Tâche terminée"

case "$OSTYPE" in
  darwin*)
    # macOS — utilise osascript (sound: Glass | Hero | Funk | Ping | Tink)
    osascript -e "display notification \"${message}\" with title \"${title}\" sound name \"Glass\"" 2>/dev/null || true
    ;;
  linux*)
    # Linux — notify-send (paquet libnotify-bin)
    if command -v notify-send >/dev/null 2>&1; then
      notify-send "$title" "$message" --icon=dialog-information 2>/dev/null || true
    fi
    ;;
  msys*|cygwin*)
    # Windows via Git Bash — utilise PowerShell BurntToast si dispo, sinon silencieux
    if command -v powershell.exe >/dev/null 2>&1; then
      powershell.exe -Command "
        Add-Type -AssemblyName System.Windows.Forms;
        \$n = New-Object System.Windows.Forms.NotifyIcon;
        \$n.Icon = [System.Drawing.SystemIcons]::Information;
        \$n.Visible = \$true;
        \$n.ShowBalloonTip(3000, '${title}', '${message}', 'Info');
      " 2>/dev/null || true
    fi
    ;;
esac

exit 0
