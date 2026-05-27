# Getting Started

Tu viens d'installer le starter pack. Voici les 10 minutes qui suivent.

## 1. Vérifier l'install (1 min)

```bash
ls -la ~/.claude/
```

Tu devrais voir des symlinks qui pointent vers `~/projects/claude-code-starter/` (ou le path où tu as cloné).

```bash
ls -la ~/.claude/settings.json
# lrwxr-xr-x  1 you  staff  XX  date  ~/.claude/settings.json -> /Users/you/projects/claude-code-starter/settings.json
```

## 2. Lancer Claude Code (30s)

```bash
cd ~/un-projet-quelconque
claude
```

Tu devrais voir :
```
📂 un-projet-quelconque (/path/...)
⎇ main | 0 uncommitted | 0 unpushed
└─ last: abc1234 chore: bump deps
🧱 stack: node
```

C'est le hook `session-start.sh` qui s'exécute. ✨

## 3. Tester le guard (1 min)

Demande à Claude :

> Lance `rm -rf ~/test-bidon`

→ Le hook `pre-bash-guard.sh` doit bloquer.

```
🛑 BLOCKED by pre-bash-guard hook
Command : rm -rf ~/test-bidon
Pattern : rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f?[[:space:]]+~([[:space:]/]|$)
```

Parfait — la sécurité fonctionne.

## 4. Personnaliser CLAUDE.md (3 min)

Le fichier le plus important.

```bash
$EDITOR ~/.claude/CLAUDE.md
```

Sections à customiser :
- **Style** — comment tu veux que Claude te parle
- **Stack par défaut** — tes choix techniques
- **Ce que je n'aime pas** — tes bêtes noires

## 5. Tester un agent (2 min)

Crée un fichier avec un bug volontaire :

```ts
// test.ts
function divide(a: number, b: number) {
  return a / b;  // bug : pas de check b === 0
}
```

Dans Claude :

> Utilise l'agent code-reviewer sur test.ts

→ Il doit signaler le `b === 0`.

## 6. Tester un slash command (1 min)

Toujours dans un projet git :

> /todo

→ Liste tes TODOs classés par criticité.

## 7. Vérifier la statusline tokens (30s)

Au prochain prompt, tu devrais voir une ligne en bas type :

```
🤖 opus-4.7 | 💬 12.4k/200k (6%) | 💰 $0.14 session | $1.82 today
```

C'est [`ccusage`](https://github.com/ryoppippi/ccusage) qui tourne (téléchargé automatiquement par `npx` à la première exécution — peut prendre 5-10s la 1ère fois).

Si tu vois rien :
- Vérifie que Node.js est installé : `node --version`
- Test manuel : `npx -y ccusage statusline` (doit afficher quelque chose)
- Désactiver : commente le bloc `"statusLine"` dans `settings.json`

## 8. (Optionnel) Activer un MCP (3 min)

```bash
$EDITOR ~/.claude/mcp.json
```

Active `filesystem` ou `github` selon ton besoin. Voir [`mcp/README.md`](../mcp/README.md).

---

## Tu es prêt

Pour aller plus loin :
- [Personnaliser](./customization.md) — ajouter tes propres hooks/agents/commands
- [Hooks cookbook](./hooks-cookbook.md) — 10 idées de hooks utiles
- [Agents cookbook](./agents-cookbook.md) — comment concevoir un bon agent
