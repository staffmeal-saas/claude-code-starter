#!/usr/bin/env bash
# Claude Code Starter Pack — Uninstaller
# Supprime les symlinks et restaure le backup le plus récent si présent.

set -euo pipefail

CLAUDE_DIR="${HOME}/.claude"
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info() { echo -e "${BLUE}ℹ${NC}  $*"; }
ok()   { echo -e "${GREEN}✓${NC}  $*"; }
warn() { echo -e "${YELLOW}⚠${NC}  $*"; }

info "Claude Code Starter Pack — Uninstaller"
echo

# Supprime tous les symlinks qui pointent vers notre repo
removed=0
for entry in "$CLAUDE_DIR"/* "$CLAUDE_DIR"/.[!.]*; do
  [ -e "$entry" ] || continue
  if [ -L "$entry" ]; then
    target=$(readlink "$entry")
    case "$target" in
      "$SOURCE_DIR"/*)
        rm "$entry"
        ok "Supprimé : $entry"
        removed=$((removed + 1))
        ;;
    esac
  fi
done

if [ "$removed" -eq 0 ]; then
  warn "Aucun symlink du starter pack trouvé dans $CLAUDE_DIR"
fi

# Restauration du backup le plus récent
latest_backup=$(ls -dt "$HOME"/.claude.backup.* 2>/dev/null | head -1 || true)
if [ -n "$latest_backup" ]; then
  echo
  read -rp "Restaurer le backup le plus récent ($latest_backup) ? [y/N] " answer
  if [[ "$answer" =~ ^[Yy]$ ]]; then
    cp -R "$latest_backup/." "$CLAUDE_DIR/"
    ok "Backup restauré depuis $latest_backup"
  fi
fi

echo
ok "Désinstallation terminée."
