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

*Pour aller plus loin, voir aussi :*
- `~/.claude/CLAUDE.md` (ce fichier, global)
- `<project>/CLAUDE.md` (spécifique à un projet — override le global)
