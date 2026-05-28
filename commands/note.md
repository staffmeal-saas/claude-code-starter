---
description: Sauve une note dans le vault local Markdown (~/notes/daily/YYYY-MM-DD.md). Args = contenu de la note.
---

# /note

Tu vas ajouter rapidement une note dans le vault Markdown de l'utilisateur.

## Workflow

### 1. Détermine le chemin du vault
- Si la variable d'env `CLAUDE_NOTES_DIR` est définie → utilise-la
- Sinon → `~/notes`

### 2. Détermine le fichier cible
`$NOTES_DIR/daily/$(date +%Y-%m-%d).md`. Crée le dossier si absent (`mkdir -p`).

### 3. Récupère le contenu
- Si `$ARGUMENTS` est non vide → c'est le contenu de la note
- Sinon → demande à l'utilisateur "Tu veux sauver quoi ?"

### 4. Append au fichier du jour
Format :

```markdown
## HH:MM — <slug court généré depuis le contenu>
<contenu de la note>

<tags inférés>
```

Tags à inférer automatiquement :
- Si le cwd est dans un repo git, ajoute `#projet/<basename>`
- Si le contenu contient "décide", "choix", "ADR" → `#decision`
- Si le contenu commence par "TODO", "à faire", "faut que" → `#todo`
- Si le contenu mentionne une personne → `#personne/<nom>`

### 5. Confirme brièvement
"✅ Sauvé dans `~/notes/daily/2026-05-28.md`" — une ligne, pas plus.

## Anti-patterns

- N'écrase **jamais** le fichier existant — toujours append
- Ne reformate pas le contenu — garde le ton de l'utilisateur
- Ne renvoie pas la note en entier après save (l'utilisateur sait ce qu'il a écrit)
- Ne demande pas de catégoriser — c'est juste une note rapide

## Exemples

```
/note On a décidé de partir sur Cloudflare Workers plutôt que Lambda pour skapa-api, raisons : pricing + cold start.
```
→ append au daily avec `#projet/skapa-api #decision`

```
/note
```
→ demande "Tu veux sauver quoi ?"
