# Hooks Cookbook

Recettes de hooks utiles. Copie, adapte, branche dans `settings.json`.

## Comment ça marche

Un hook = un script qui lit du JSON sur **stdin** (le contexte fourni par Claude Code) et sort un code de retour :
- `0` = OK, continue
- `2` = bloque l'action (PreToolUse) ou refuse (autres events)

Le JSON sur stdin a cette forme (extrait) :

```json
{
  "session_id": "abc...",
  "transcript_path": "/tmp/...",
  "cwd": "/Users/you/project",
  "hook_event_name": "PreToolUse",
  "tool_name": "Bash",
  "tool_input": { "command": "..." }
}
```

Récupère ce qui t'intéresse avec `jq -r '.field.path // ""'`.

---

## 1. Bloquer la suppression de fichiers protégés

```bash
#!/usr/bin/env bash
input=$(cat)
file=$(echo "$input" | jq -r '.tool_input.file_path // ""')
case "$file" in
  *.env*|*credentials*|*secret*|*.key)
    echo "🛑 Refus d'éditer un fichier sensible : $file" >&2
    exit 2
    ;;
esac
exit 0
```

Brancher sur `PreToolUse` matcher `Edit|Write`.

## 2. Sauvegarder automatiquement avant édition

```bash
#!/usr/bin/env bash
input=$(cat)
file=$(echo "$input" | jq -r '.tool_input.file_path // ""')
[ -f "$file" ] && cp "$file" "$file.bak.$(date +%s)"
exit 0
```

Brancher sur `PreToolUse` matcher `Edit|Write`.

## 3. Logger toutes les commandes Bash dans un fichier

```bash
#!/usr/bin/env bash
input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // ""')
echo "[$(date '+%F %T')] $(pwd) $ $cmd" >> ~/.claude/bash.log
exit 0
```

Brancher sur `PreToolUse` matcher `Bash`.

## 4. Forcer l'exécution dans un container

```bash
#!/usr/bin/env bash
input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // ""')

# Si on est dans un projet avec un Dockerfile, propose de wrapper
if [ -f "Dockerfile" ] && ! echo "$cmd" | grep -q "^docker "; then
  echo "💡 Suggestion : wrap dans docker run (Dockerfile détecté)" >&2
  # Pas exit 2 — juste un message info, on laisse passer.
fi
exit 0
```

## 5. Bloquer les modifs sur main/master

```bash
#!/usr/bin/env bash
branch=$(git branch --show-current 2>/dev/null)
case "$branch" in
  main|master|prod|production)
    input=$(cat)
    tool=$(echo "$input" | jq -r '.tool_name // ""')
    if [ "$tool" = "Edit" ] || [ "$tool" = "Write" ]; then
      echo "🛑 Tu es sur '$branch' — crée une branche feature d'abord." >&2
      exit 2
    fi
    ;;
esac
exit 0
```

Brancher sur `PreToolUse` matcher `Edit|Write`.

## 6. Notification quand Claude pose une question

```bash
#!/usr/bin/env bash
if [[ "$OSTYPE" == "darwin"* ]]; then
  osascript -e 'display notification "Claude attend une réponse" with title "Claude Code" sound name "Ping"'
fi
exit 0
```

Brancher sur `Notification`.

## 7. Auto-commit après une modif (mode YOLO)

⚠️ **Dangereux**. À utiliser uniquement dans un repo perso de scratch.

```bash
#!/usr/bin/env bash
input=$(cat)
file=$(echo "$input" | jq -r '.tool_input.file_path // ""')
[ -z "$file" ] && exit 0
if git rev-parse --git-dir >/dev/null 2>&1; then
  git add "$file" 2>/dev/null
  git commit -m "[auto] edit $(basename "$file")" --no-verify 2>/dev/null
fi
exit 0
```

Brancher sur `PostToolUse` matcher `Edit|Write`.

## 8. Lancer les tests après chaque édition de fichier de test

```bash
#!/usr/bin/env bash
input=$(cat)
file=$(echo "$input" | jq -r '.tool_input.file_path // ""')
case "$file" in
  *.test.ts|*.test.js|*.spec.ts|*test_*.py)
    if [ -f "package.json" ]; then
      npx vitest run "$file" 2>&1 | head -50
    elif [ -f "pyproject.toml" ]; then
      uv run pytest "$file" -q 2>&1 | tail -20
    fi
    ;;
esac
exit 0
```

Brancher sur `PostToolUse` matcher `Edit|Write`.

## 9. Bloquer si on tente de pusher vers prod

```bash
#!/usr/bin/env bash
input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // ""')
if echo "$cmd" | grep -qE 'git push.*(prod|production|main|master)'; then
  read -rp "🚨 Tu vas pusher sur PROD. Sûr ? Tape 'oui' : " ans </dev/tty
  [ "$ans" != "oui" ] && { echo "Annulé." >&2; exit 2; }
fi
exit 0
```

⚠️ Ce hook nécessite `</dev/tty` pour lire la confirmation — fonctionne dans un terminal interactif.

## 10. Envoyer une notif Slack en fin de tâche longue

```bash
#!/usr/bin/env bash
SLACK_WEBHOOK="${SLACK_WEBHOOK_URL:-}"
[ -z "$SLACK_WEBHOOK" ] && exit 0

input=$(cat)
session=$(echo "$input" | jq -r '.session_id // ""' | head -c 8)
project=$(basename "$(pwd)")

curl -s -X POST "$SLACK_WEBHOOK" \
  -H 'Content-Type: application/json' \
  -d "{\"text\": \"✅ Claude a fini sur \`${project}\` (session: ${session})\"}" \
  > /dev/null

exit 0
```

Brancher sur `Stop`. Configure `SLACK_WEBHOOK_URL` dans `settings.json` → `env`.

---

## Debug d'un hook

Le hook ne se déclenche pas ?

```bash
# 1. Vérifie qu'il est exécutable
ls -l ~/.claude/hooks/

# 2. Lance-le manuellement avec un input fake
echo '{"tool_input": {"command": "rm -rf /"}}' | ~/.claude/hooks/pre-bash-guard.sh
echo "exit code: $?"

# 3. Active le mode debug Claude Code
claude --debug
```
