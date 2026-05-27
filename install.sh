#!/usr/bin/env bash
# Claude Code Starter Pack — Installer
# Idempotent : peut être relancé sans risque.

set -euo pipefail

# ─── Config ──────────────────────────────────────────────────────────────────
CLAUDE_DIR="${HOME}/.claude"
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${HOME}/.claude.backup.$(date +%Y%m%d-%H%M%S)"

# Fichiers à symlinker depuis le repo vers ~/.claude/
FILES=(
  "settings.json"
  "CLAUDE.md"
  "keybindings.json"
)

# Dossiers à symlinker (le contenu entier)
DIRS=(
  "hooks"
  "agents"
  "commands"
)

# ─── Couleurs ────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

info()    { echo -e "${BLUE}ℹ${NC}  $*"; }
ok()      { echo -e "${GREEN}✓${NC}  $*"; }
warn()    { echo -e "${YELLOW}⚠${NC}  $*"; }
err()     { echo -e "${RED}✗${NC}  $*" >&2; }

# ─── Pré-flight checks ──────────────────────────────────────────────────────
info "Claude Code Starter Pack — Installer"
echo

# Check : jq (requis pour les hooks)
if ! command -v jq >/dev/null 2>&1; then
  err "jq est requis (utilisé par les hooks pour parser le contexte)."
  echo "    macOS  : brew install jq"
  echo "    Linux  : sudo apt-get install jq"
  exit 1
fi
ok "jq trouvé"

# Check : git (recommandé pour session-start)
if command -v git >/dev/null 2>&1; then
  ok "git trouvé"
else
  warn "git non trouvé — le hook session-start n'affichera pas le contexte git"
fi

# Check : optionnels
for tool in prettier ruff gofmt rustfmt; do
  if command -v "$tool" >/dev/null 2>&1; then
    ok "$tool trouvé (auto-format activé pour ce langage)"
  fi
done

# Check : Node.js (requis pour la statusline ccusage)
if command -v node >/dev/null 2>&1; then
  ok "node trouvé (statusline ccusage activée)"
else
  warn "node non trouvé — la statusline ccusage ne s'affichera pas (install via https://nodejs.org ou commente le bloc statusLine dans settings.json)"
fi

echo

# ─── Backup de l'existant ────────────────────────────────────────────────────
if [ -d "$CLAUDE_DIR" ] && [ "$(ls -A "$CLAUDE_DIR" 2>/dev/null)" ]; then
  info "Backup du ~/.claude/ existant → $BACKUP_DIR"
  mkdir -p "$BACKUP_DIR"
  cp -R "$CLAUDE_DIR/." "$BACKUP_DIR/"
  ok "Backup créé : $BACKUP_DIR"
fi

mkdir -p "$CLAUDE_DIR"

# ─── Symlinks fichiers ──────────────────────────────────────────────────────
echo
info "Installation des fichiers de config…"
for f in "${FILES[@]}"; do
  src="$SOURCE_DIR/$f"
  dst="$CLAUDE_DIR/$f"

  if [ ! -f "$src" ]; then
    warn "Source absente : $src (skip)"
    continue
  fi

  # Remplace l'existant
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    rm -f "$dst"
  fi

  ln -s "$src" "$dst"
  ok "$f → $dst"
done

# ─── Symlinks dossiers ──────────────────────────────────────────────────────
echo
info "Installation des dossiers (hooks, agents, commands)…"
for d in "${DIRS[@]}"; do
  src="$SOURCE_DIR/$d"
  dst="$CLAUDE_DIR/$d"

  if [ ! -d "$src" ]; then
    warn "Dossier source absent : $src (skip)"
    continue
  fi

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    rm -rf "$dst"
  fi

  ln -s "$src" "$dst"
  ok "$d/ → $dst"
done

# ─── Permissions exécutables sur les hooks ──────────────────────────────────
echo
info "Mise des hooks en exécutable…"
chmod +x "$SOURCE_DIR/hooks/"*.sh 2>/dev/null || true
ok "Hooks exécutables"

# ─── Done ───────────────────────────────────────────────────────────────────
echo
ok "Installation terminée."
echo
echo "  Prochaines étapes :"
echo "    1. Édite ton CLAUDE.md : \$EDITOR $CLAUDE_DIR/CLAUDE.md"
echo "    2. Lance Claude Code : claude"
echo "    3. Découvre les slash commands : tape /"
echo
echo "  Pour désinstaller : ./uninstall.sh"
echo
