---
description: Lint, test, commit, and push the current changes in one go.
---

# /ship

Tu vas livrer les changements actuels du repo en suivant cette séquence stricte. **N'abrège aucune étape.** Si une étape échoue, arrête-toi et explique pourquoi avant de proposer une correction.

## Étapes

### 1. État des lieux
- `git status` pour voir ce qui va être commité
- `git diff` pour voir les changements
- `git log -5 --oneline` pour t'aligner sur le style de commit du repo

### 2. Détection des outils
Détecte automatiquement :
- Package manager : `package.json` → npm/pnpm/yarn ; `pyproject.toml` → uv/pip ; `Cargo.toml` → cargo ; `go.mod` → go
- Linter : eslint, ruff, golangci-lint, clippy
- Tests : vitest, jest, pytest, cargo test, go test

### 3. Lint
Lance le linter du projet. Si des erreurs → corrige-les ou demande à l'utilisateur. Si juste des warnings → continue mais signale-les.

### 4. Tests
Lance la suite de tests. **Aucun test rouge ne passe.** Si un test casse à cause de ton changement → corrige. Si un test est cassé pour une autre raison → arrête-toi et préviens.

### 5. Commit
- Rédige un message de commit suivant **conventional commits** : `feat:`, `fix:`, `chore:`, `docs:`, `refactor:`, `test:`
- Une ligne de titre courte (< 70 chars) + un corps optionnel si la raison du changement n'est pas évidente
- **Ne commit jamais** : `.env`, fichiers de credentials, dumps de DB, gros binaires
- Stage avec `git add <fichiers précis>`, **pas** `git add -A`

### 6. Push
- Vérifie la branche actuelle. Si c'est `main` ou `master` → **demande confirmation explicite** avant de push
- Si la branche n'existe pas sur le remote → `git push -u origin <branch>`
- Sinon `git push`

### 7. Confirmation
Affiche :
- Hash du commit créé
- Branche poussée
- Lien vers la PR si `gh` est dispo et qu'on n'est pas sur main

## Args

L'utilisateur peut passer un message de commit en argument : `/ship "feat: add user invite flow"`. Si fourni, utilise-le. Sinon, génère-le toi-même à partir du diff.

## Anti-patterns à éviter

- Ne lance pas `--no-verify` pour bypass les hooks pre-commit
- Ne fais pas `git add .` ou `git add -A` sans regarder ce qui va être commité
- Ne reformate pas tout le repo si seulement 2 fichiers ont changé
- Ne crée pas de PR automatiquement — laisse l'utilisateur le faire avec `/gh-pr` ou manuellement
