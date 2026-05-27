# Personnalisation

Le starter pack est un **point de départ**, pas une cage. Voici comment l'adapter.

## Stratégie : fork vs override

Deux approches :

### A. Fork → modifie le repo (recommandé)

```bash
# Tu es proprio du repo. Tu commits, tu push.
git clone https://github.com/TON-USER/claude-code-starter.git
$EDITOR claude-code-starter/CLAUDE.md
git commit -am "perso: adapt rules"
git push
```

Avantage : versionné, synchro entre tes machines.

### B. Override local sans toucher au repo

Le pack installe des **symlinks** vers `~/.claude/`. Si tu veux override un fichier sans modifier le repo :

```bash
# Casse le symlink, copie le contenu, édite
rm ~/.claude/CLAUDE.md
cp ~/projects/claude-code-starter/CLAUDE.md ~/.claude/CLAUDE.md
$EDITOR ~/.claude/CLAUDE.md
```

Mais tu perds les mises à jour du repo. À utiliser pour des changements vraiment perso.

## Ajouter un hook

1. Crée le script dans `hooks/` :
   ```bash
   touch hooks/my-hook.sh && chmod +x hooks/my-hook.sh
   ```
2. Édite `settings.json` pour le brancher :
   ```json
   "PreToolUse": [
     {
       "matcher": "Bash",
       "hooks": [
         { "type": "command", "command": "$HOME/.claude/hooks/my-hook.sh" }
       ]
     }
   ]
   ```
3. Test : lance Claude, déclenche l'event, regarde le résultat.

Events disponibles : `SessionStart`, `SessionEnd`, `UserPromptSubmit`, `PreToolUse`, `PostToolUse`, `Notification`, `Stop`, `SubagentStop`, `PreCompact`.

Voir [`hooks-cookbook.md`](./hooks-cookbook.md) pour 10 idées concrètes.

## Ajouter un agent

1. Crée `agents/mon-agent.md` :
   ```yaml
   ---
   name: mon-agent
   description: Décris CONCRÈTEMENT quand l'utiliser. Claude se sert de cette description pour décider de l'invoquer.
   tools: Read, Grep, Glob, Bash
   ---

   You are a [rôle]. Your job is to [tâche précise].

   ## How to...
   ...
   ```

2. Plus de doc sur la conception : [`agents-cookbook.md`](./agents-cookbook.md).

## Ajouter un slash command

1. Crée `commands/macommande.md` :
   ```yaml
   ---
   description: Une ligne sur ce que fait la commande.
   ---

   # /macommande

   Instructions pour Claude...
   ```

2. Disponible immédiatement comme `/macommande` dans Claude Code.

3. Args : `/macommande argument1 argument2` → dispo dans la conversation avec `$ARGUMENTS`.

## Modifier les permissions

`settings.json` → `permissions` :

```json
{
  "permissions": {
    "allow": [
      "Bash(pnpm:*)"           // tout ce qui commence par "pnpm "
    ],
    "deny": [
      "Bash(curl http://*)"    // bloque les curl http (pas https)
    ],
    "ask": [
      "Bash(git push:*)"       // demande confirmation
    ]
  }
}
```

Wildcards : `*` = n'importe quoi. Pattern Bash : `Bash(commande:*)` pour autoriser toutes les variantes.

## Override par projet

Crée un `.claude/settings.json` à la racine d'un projet. Il **merge** avec le global, et override les clés en conflit.

```bash
mkdir -p .claude
cat > .claude/settings.json <<EOF
{
  "permissions": {
    "allow": ["Bash(make:*)"]
  }
}
EOF
```

De même pour `CLAUDE.md` : un `CLAUDE.md` à la racine du projet est lu en plus du global.

## Désactiver un hook ponctuellement

Méthode rapide : crée un fichier sentinelle (les hooks fournis le respectent quand mentionné dans leur header) :

```bash
touch ~/.claude/.no-notify     # désactive stop-notify.sh
```

Méthode propre : commente la section dans `settings.json`.

## Mettre à jour le starter pack

```bash
cd ~/projects/claude-code-starter
git pull
# Les symlinks pointent vers le repo, donc ça s'applique tout seul.
```
