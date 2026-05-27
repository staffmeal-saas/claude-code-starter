#!/usr/bin/env bash
# pre-bash-guard.sh — Bloque les commandes shell dangereuses AVANT exécution.
#
# Hook event : PreToolUse (matcher: Bash)
# Comportement : exit 2 → Claude reçoit le message d'erreur et ne lance pas la commande.
# Doc          : https://docs.claude.com/claude-code/hooks
#
# Patterns bloqués :
#   - rm -rf /, rm -rf ~, rm -rf $HOME
#   - fork bombs
#   - mkfs / dd vers disque
#   - chmod/chown récursifs sur /
#   - git push --force sur main/master
#   - git reset --hard sur des refs publiques
#   - curl | bash / wget | sh
#   - shutdown / reboot / halt
#   - DROP DATABASE / DROP TABLE sans WHERE

set -uo pipefail

# Lit le JSON envoyé par Claude Code sur stdin
input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command // ""' 2>/dev/null)

# Si pas de commande, on laisse passer
[ -z "$command" ] && exit 0

# ─── Patterns dangereux ──────────────────────────────────────────────────────
declare -a DANGEROUS_PATTERNS=(
  # Effacement massif
  'rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f?[[:space:]]+/([[:space:]]|$)'
  'rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f?[[:space:]]+/\*'
  'rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f?[[:space:]]+~([[:space:]/]|$)'
  'rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f?[[:space:]]+\$HOME'

  # Fork bomb
  ':\(\)[[:space:]]*\{[[:space:]]*:\|:'

  # Disque
  'mkfs\.'
  'dd[[:space:]]+.*of=/dev/(sd|hd|nvme|disk)'
  '>[[:space:]]*/dev/(sd|hd|nvme|disk)'

  # Permissions catastrophiques
  'chmod[[:space:]]+-R[[:space:]]+[0-7]+[[:space:]]+/([[:space:]]|$)'
  'chown[[:space:]]+-R[[:space:]]+[^[:space:]]+[[:space:]]+/([[:space:]]|$)'

  # Git destructif
  'git[[:space:]]+push.*--force.*(main|master)([[:space:]]|$)'
  'git[[:space:]]+push.*-f[[:space:]]+.*(main|master)([[:space:]]|$)'
  'git[[:space:]]+reset[[:space:]]+--hard[[:space:]]+origin/(main|master)'
  'git[[:space:]]+update-ref[[:space:]]+-d[[:space:]]+refs/heads/(main|master)'

  # Pipe-to-shell (supply chain)
  'curl[[:space:]]+[^|]*\|[[:space:]]*(bash|sh|zsh)([[:space:]]|$)'
  'wget[[:space:]]+[^|]*\|[[:space:]]*(bash|sh|zsh)([[:space:]]|$)'

  # Système
  '(shutdown|reboot|halt|poweroff)([[:space:]]|$)'

  # SQL destructif sans WHERE
  'DROP[[:space:]]+DATABASE'
  'DROP[[:space:]]+TABLE'
  'TRUNCATE[[:space:]]+TABLE'
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$command" | grep -qE "$pattern"; then
    cat >&2 <<EOF
🛑 BLOCKED by pre-bash-guard hook

Command  : $command
Pattern  : $pattern

Cette commande correspond à un pattern dangereux et a été bloquée par le hook
de sécurité ~/.claude/hooks/pre-bash-guard.sh.

Si tu veux vraiment l'exécuter :
  1. Vérifie qu'elle fait ce que tu crois
  2. Lance-la manuellement dans un terminal séparé
  3. Ou édite le hook pour retirer/affiner le pattern
EOF
    exit 2
  fi
done

# ─── Heuristiques douces (warning seulement, n'arrête pas) ──────────────────
# Exemple : prévenir sur sudo sans le bloquer
if echo "$command" | grep -qE '^[[:space:]]*sudo[[:space:]]'; then
  echo "⚠️  pre-bash-guard: commande sudo détectée (non bloquée mais à surveiller)" >&2
fi

exit 0
