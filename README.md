# 🚀 Claude Code Starter Pack

> Une configuration **prête à l'emploi** pour Claude Code. Clone, install, et t'as un environnement de dev solide en 30 secondes.

[![Claude Code](https://img.shields.io/badge/Claude_Code-Ready-D97757)](https://claude.com/claude-code)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

---

## ✨ Ce que tu obtiens

- 🛡️ **Hook de sécurité** — bloque automatiquement `rm -rf /`, `git push --force main`, fork bombs, etc.
- 📊 **Statusline tokens & coût** — voir en temps réel ta conso via [`ccusage`](https://github.com/ryoppippi/ccusage)
- 📂 **Contexte au démarrage** — branche git, dernier commit, status CI, TODOs affichés dès l'ouverture
- 🎨 **Auto-formatage** — prettier/ruff/gofmt/rustfmt déclenchés après chaque édition
- 🔔 **Notifs macOS** — alerte sonore quand Claude finit une tâche longue
- 🤖 **5 agents customs** — code reviewer, test writer, docs writer, security auditor, fast explorer
- ⚡ **7 slash commands** — `/ship`, `/debug`, `/refactor`, `/todo`, `/explain`, `/note`, `/recall`
- 🧠 **Mémoire persistante** — auto-memory natif + vault Markdown local (`~/notes/`), auto-archivage des sessions
- 🔌 **Config MCP** — serveurs recommandés (filesystem, github, chrome-devtools, obsidian)
- 📚 **Cookbook complet** — exemples de hooks, agents, commands pour aller plus loin

---

## 📦 Installation

```bash
git clone https://github.com/staffmeal-saas/claude-code-starter.git
cd claude-code-starter
./install.sh
```

Le script :
1. Sauvegarde ton `~/.claude/` existant dans `~/.claude.backup.<timestamp>/`
2. Crée des symlinks vers les fichiers du repo (tes modifs locales restent versionnées)
3. Rend les hooks exécutables
4. Vérifie les dépendances (`jq`, `git`, optionnel : `prettier`, `ruff`)

**Désinstaller :** `./uninstall.sh` (restaure le backup si présent)

---

## 🗂️ Structure

```
claude-code-starter/
├── settings.json            # Config principale (model, hooks, permissions)
├── CLAUDE.md                # Template de règles globales — À PERSONNALISER
│
├── hooks/                   # Scripts shell appelés par Claude Code
│   ├── session-start.sh     #   → contexte projet au démarrage
│   ├── pre-bash-guard.sh    #   → bloque commandes dangereuses
│   ├── post-edit-format.sh  #   → auto-format après édition
│   ├── stop-notify.sh       #   → notif macOS en fin de tâche
│   └── session-end.sh       #   → archive auto dans ~/notes/daily/
│
├── agents/                  # Subagents spécialisés
│   ├── code-reviewer.md
│   ├── test-writer.md
│   ├── docs-writer.md
│   ├── security-auditor.md
│   └── explorer.md
│
├── commands/                # Slash commands custom
│   ├── ship.md              #   /ship    — lint+test+commit+push
│   ├── debug.md             #   /debug   — analyse logs/stack
│   ├── refactor.md          #   /refactor
│   ├── todo.md              #   /todo    — scan TODO/FIXME du repo
│   ├── explain.md           #   /explain
│   ├── note.md              #   /note    — sauve une note dans ~/notes/daily/
│   └── recall.md            #   /recall  — cherche un sujet dans ~/notes/
│
├── mcp/
│   └── mcp.json             # Serveurs MCP recommandés
│
├── keybindings.json         # Raccourcis clavier
│
└── docs/                    # Documentation
    ├── getting-started.md
    ├── customization.md
    ├── hooks-cookbook.md
    └── agents-cookbook.md
```

---

## 🔧 Personnalisation rapide

### 1. Édite ton `CLAUDE.md`

C'est **le** fichier le plus important. Il définit comment Claude répond et code pour toi. Le template fourni est un point de départ — ajoute tes règles, tes stacks préférées, ton style.

```bash
$EDITOR ~/.claude/CLAUDE.md
```

### 2. Ajuste les permissions

Par défaut, le pack autorise les commandes lecture-seule sans demander (`ls`, `cat`, `git status`, etc.). Pour en ajouter :

```bash
$EDITOR ~/.claude/settings.json
```

Voir [`docs/customization.md`](docs/customization.md).

### 3. Active les MCPs qui t'intéressent

Le fichier `mcp/mcp.json` liste des serveurs MCP recommandés (commentés par défaut). Décommente, configure tes tokens, redémarre Claude.

---

## 🎯 Philosophie

Ce starter pack suit 3 principes :

1. **Sécurité d'abord** — le hook `pre-bash-guard` t'empêche de te tirer une balle dans le pied
2. **Zero friction** — install en 1 commande, désinstall en 1 commande, tout est versionné
3. **Générique** — aucune dépendance perso, fork-friendly, adapte-le à ta stack

---

## 🤝 Contribuer

Les PRs sont les bienvenues. Idées d'améliorations :
- Plus de hooks (linters spécifiques par langage)
- Agents pour des stacks particulières (React, Django, Rails…)
- Slash commands pour workflows fréquents

Voir [`CONTRIBUTING.md`](CONTRIBUTING.md).

---

## 📜 License

MIT. Fais-en ce que tu veux.

---

## 🔗 Liens

- [Claude Code](https://claude.com/claude-code)
- [Documentation officielle](https://docs.claude.com/claude-code)
- [Hooks reference](https://docs.claude.com/claude-code/hooks)
- [Subagents](https://docs.claude.com/claude-code/sub-agents)
