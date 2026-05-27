#!/usr/bin/env bash
# session-start.sh — Affiche le contexte du projet au démarrage de Claude Code.
#
# Hook event : SessionStart (matcher: startup)
# Doc        : https://docs.claude.com/claude-code/hooks

set -uo pipefail

# Couleurs (uniquement si la sortie est un terminal)
if [ -t 1 ]; then
  BOLD='\033[1m'
  DIM='\033[2m'
  CYAN='\033[0;36m'
  YELLOW='\033[0;33m'
  GREEN='\033[0;32m'
  RED='\033[0;31m'
  NC='\033[0m'
else
  BOLD=''; DIM=''; CYAN=''; YELLOW=''; GREEN=''; RED=''; NC=''
fi

cwd=$(pwd)
project=$(basename "$cwd")

echo -e "${BOLD}📂 ${project}${NC} ${DIM}($cwd)${NC}"

# ─── Git context ─────────────────────────────────────────────────────────────
if git rev-parse --git-dir >/dev/null 2>&1; then
  branch=$(git branch --show-current 2>/dev/null || echo "detached")
  uncommitted=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  unpushed=$(git log "@{u}..HEAD" --oneline 2>/dev/null | wc -l | tr -d ' ' || echo "0")
  last_commit=$(git log -1 --pretty=format:"%h %s" 2>/dev/null || echo "")

  branch_color="$GREEN"
  [ "$uncommitted" -gt 0 ] && branch_color="$YELLOW"

  echo -e "${branch_color}⎇ ${branch}${NC} ${DIM}|${NC} ${uncommitted} uncommitted ${DIM}|${NC} ${unpushed} unpushed"
  [ -n "$last_commit" ] && echo -e "${DIM}└─ last:${NC} $last_commit"
fi

# ─── CI status (si gh CLI dispo) ─────────────────────────────────────────────
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  ci=$(gh run list --limit 1 --json status,conclusion,name 2>/dev/null | \
       jq -r '.[0] | if . then "\(.name) — \(.status) \(.conclusion // "")" else "" end' 2>/dev/null || echo "")
  if [ -n "$ci" ] && [ "$ci" != "null" ]; then
    case "$ci" in
      *success*) echo -e "${GREEN}✓ CI:${NC} $ci" ;;
      *failure*) echo -e "${RED}✗ CI:${NC} $ci" ;;
      *)         echo -e "${CYAN}● CI:${NC} $ci" ;;
    esac
  fi
fi

# ─── TODO scan (rapide, top-level seulement) ─────────────────────────────────
if command -v rg >/dev/null 2>&1; then
  todos=$(rg -c --no-ignore-vcs "TODO|FIXME|XXX|HACK" --type-add 'code:*.{js,jsx,ts,tsx,py,go,rs,rb,php,java,kt,swift,vue,svelte}' -tcode . 2>/dev/null | \
          awk -F: '{ sum += $2 } END { print sum+0 }')
  [ "${todos:-0}" -gt 0 ] && echo -e "${YELLOW}📌${NC} ${todos} TODO/FIXME markers"
fi

# ─── Detected stack (best-effort) ────────────────────────────────────────────
stack=""
[ -f "package.json" ]      && stack="${stack}node "
[ -f "pyproject.toml" ]    && stack="${stack}python "
[ -f "Cargo.toml" ]        && stack="${stack}rust "
[ -f "go.mod" ]            && stack="${stack}go "
[ -f "Gemfile" ]           && stack="${stack}ruby "
[ -f "composer.json" ]     && stack="${stack}php "
[ -f "Dockerfile" ]        && stack="${stack}docker "
[ -n "$stack" ] && echo -e "${DIM}🧱 stack:${NC} ${stack% }"

echo
exit 0
