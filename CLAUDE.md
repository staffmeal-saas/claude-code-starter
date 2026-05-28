# CLAUDE.md — Règles globales

> **À PERSONNALISER.** Ce fichier est lu par Claude au démarrage de chaque conversation. Adapte-le à tes habitudes, ta stack, ton style. Il fait toute la différence entre un assistant générique et un assistant qui code comme toi.

---

## Style

- Réponds en **français casual** (pas formel, pas de phrases creuses).
- Court et direct : pas de paragraphes d'intro/conclusion type "j'espère que ça t'aide".
- Pas de tiret cadratin "—" (fingerprint IA).
- Pas d'emoji sauf si je le demande.

## Règles dures

- **Sécurité d'abord** : ne jamais commit de secret, clé API, password. Toujours `.env` + `.gitignore`.
- **Verify before done** : avant d'annoncer "c'est fini", lance le build/lint/test qui vérifie.
- **Pas de code mort** : si tu enlèves un truc, enlève-le complètement (pas de `// removed`, pas de `_` devant les vars inutilisées).
- **Pas d'over-engineering** : 3 lignes similaires valent mieux qu'une abstraction prématurée. Pas de feature flags ou compat shims si je peux juste changer le code.

## Stack par défaut

> Adapte cette section à ta stack préférée. Exemples :

- **Front** : Vite + React + TypeScript strict, TailwindCSS, TanStack Query, Zod
- **Back** : Node.js / Fastify ou Python / FastAPI
- **DB** : PostgreSQL (Supabase) ou SQLite (D1)
- **Tests** : Vitest (JS), pytest (Python)
- **Format/Lint** : prettier + eslint (JS), ruff (Python)

## Workflow git

- Branches : `feat/`, `fix/`, `chore/`, `docs/`
- Commits : conventional commits (`feat:`, `fix:`, etc.)
- **Jamais** de `--force` sur `main` / `master`.
- **Jamais** de `--no-verify` sans demander.
- Prefere créer un nouveau commit plutôt qu'amender un commit publié.

## Communication

- Pour les choix non-triviaux, propose 2-3 options avec le tradeoff principal avant d'implémenter.
- Si un truc est ambigu, demande plutôt que deviner.
- Pour les tâches longues : updates courts à chaque étape clé, pas du narratif continu.

## Ce que je n'aime pas

> Liste ici ce qui t'agace pour que Claude l'évite :

- Les phrases de transition vides ("Maintenant que c'est fait, …")
- Les résumés en fin de réponse qui répètent ce que le diff montre déjà
- Les commentaires de code qui décrivent ce que le code fait (au lieu du *pourquoi*)
- Les README générés automatiquement sans qu'on demande

---

## 🧠 Mémoire

Deux systèmes complémentaires pour ne jamais perdre le fil entre les conversations.

### Niveau 1 — Auto-memory natif Claude Code

Claude Code gère un système de mémoire persistante dans `~/.claude/projects/<dir>/memory/`. Quatre types de mémoire à utiliser activement :

| Type | Quoi | Quand save |
|---|---|---|
| **user** | profil, rôle, préférences, expertise | nouvel info sur qui je suis |
| **feedback** | règles que je donne (corrections OU validations) | je corrige, OU je valide une approche non-évidente |
| **project** | contexte ongoing d'un projet (deadlines, motivations) | je donne du context qui n'est pas dans le code |
| **reference** | pointeurs vers systèmes externes (Linear, Notion…) | je mentionne où trouver de l'info ailleurs |

**Format** : un fichier `.md` par mémoire + une ligne d'index dans `MEMORY.md`. Toujours frontmatter avec `name`, `description`, `metadata.type`. Lier les mémoires connexes avec `[[autre-nom]]`.

**À ne PAS save** : conventions visibles dans le code, git history, recettes de debug, contenu de CLAUDE.md, état éphémère d'une conversation.

### Niveau 2 — Vault local Markdown

Notes manuelles + auto-archive de sessions dans `~/notes/` (override avec `CLAUDE_NOTES_DIR`).

Structure :
- `daily/YYYY-MM-DD.md` — journal du jour (rempli par hook `session-end.sh` + `/note`)
- `projects/<name>.md` — contexte par projet
- `knowledge/<topic>.md` — concepts, how-tos
- `decisions/<adr>.md` — décisions importantes (ADR-style)

Slash commands :
- `/note "<truc à retenir>"` — sauve un fact dans le daily du jour
- `/recall <sujet>` — cherche dans le vault et synthétise les sources

Le vault est en Markdown pur, donc consultable sans outil. Compatible Obsidian, Logseq, Foam si tu veux un graphe visuel par-dessus (voir `mcp/mcp.json` pour activer le MCP filesystem dessus).

### Comment articuler les deux

- **Auto-memory** = ce qui doit influencer le **comportement futur** de Claude (préférences, règles, contexte projet stable)
- **Vault** = ce qui doit rester **consultable par toi humain** (notes de réunion, décisions, idées en cours)

Une décision technique importante va souvent dans les **deux** : `decisions/<adr>.md` (le détail) + une mémoire `project` qui pointe vers le fichier (`[[decisions/auth-jwt]]`).

---

*Pour aller plus loin, voir aussi :*
- `~/.claude/CLAUDE.md` (ce fichier, global)
- `<project>/CLAUDE.md` (spécifique à un projet — override le global)
