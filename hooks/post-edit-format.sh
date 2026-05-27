#!/usr/bin/env bash
# post-edit-format.sh — Auto-formate le fichier qui vient d'être édité par Claude.
#
# Hook event : PostToolUse (matcher: Edit|Write|MultiEdit)
# Comportement : silencieux si l'outil n'est pas dispo, exit 0 toujours
# Doc          : https://docs.claude.com/claude-code/hooks

set -uo pipefail

input=$(cat)
file=$(echo "$input" | jq -r '.tool_input.file_path // ""' 2>/dev/null)

# Pas de fichier, ou fichier inexistant → on sort
[ -z "$file" ] && exit 0
[ ! -f "$file" ] && exit 0

# Détecte le formatter selon l'extension
case "$file" in
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.json|*.jsonc|*.md|*.mdx|*.css|*.scss|*.html|*.vue|*.svelte|*.yaml|*.yml)
    if command -v prettier >/dev/null 2>&1; then
      prettier --write --log-level error "$file" 2>/dev/null || true
    fi
    ;;

  *.py)
    if command -v ruff >/dev/null 2>&1; then
      ruff format "$file" 2>/dev/null || true
      ruff check --fix --quiet "$file" 2>/dev/null || true
    elif command -v black >/dev/null 2>&1; then
      black --quiet "$file" 2>/dev/null || true
    fi
    ;;

  *.go)
    if command -v gofmt >/dev/null 2>&1; then
      gofmt -w "$file"
    fi
    if command -v goimports >/dev/null 2>&1; then
      goimports -w "$file"
    fi
    ;;

  *.rs)
    if command -v rustfmt >/dev/null 2>&1; then
      rustfmt --quiet "$file" 2>/dev/null || true
    fi
    ;;

  *.rb)
    if command -v rubocop >/dev/null 2>&1; then
      rubocop --autocorrect --format quiet "$file" >/dev/null 2>&1 || true
    fi
    ;;

  *.sh|*.bash)
    if command -v shfmt >/dev/null 2>&1; then
      shfmt -w -i 2 "$file" 2>/dev/null || true
    fi
    ;;

  *.sql)
    if command -v sqlfluff >/dev/null 2>&1; then
      sqlfluff fix --disable-progress-bar "$file" 2>/dev/null || true
    fi
    ;;
esac

exit 0
