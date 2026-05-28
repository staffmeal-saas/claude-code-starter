---
description: Cherche un sujet dans le vault local (~/notes/) et synthétise ce qui ressort, avec sources et date.
---

# /recall

Tu vas chercher dans le vault Markdown de l'utilisateur ce qu'on sait sur un sujet.

## Workflow

### 1. Récupère la query
`$ARGUMENTS`. Si vide, demande "Qu'est-ce que je cherche ?"

### 2. Détermine le path du vault
- `CLAUDE_NOTES_DIR` env var si dispo
- Sinon `~/notes`

### 3. Grep récursif (ripgrep recommandé)
```bash
rg -l --type md "<query>" "${CLAUDE_NOTES_DIR:-$HOME/notes}" 2>/dev/null
```

Si rg n'est pas dispo :
```bash
grep -rl "<query>" "${CLAUDE_NOTES_DIR:-$HOME/notes}" --include="*.md"
```

### 4. Pour chaque fichier qui match
- Lis 5 lignes avant + 5 après chaque occurrence (`rg -B 5 -A 5`)
- Note la date (depuis le nom de fichier `daily/YYYY-MM-DD.md` ou stat du fichier)
- Note le path court (relatif au vault)

### 5. Synthétise

Format de sortie :

```markdown
## Recall : <sujet>

**TL;DR** — <2-3 lignes qui résument ce qui ressort des notes>

**Sources** (de la plus récente à la plus ancienne) :
- `daily/2026-05-20.md` — <quote courte 1 ligne>
- `projects/foo.md:42` — <quote courte 1 ligne>
- `decisions/auth.md` — <quote courte 1 ligne>

**Dernière mention** : 2026-05-20 (il y a 8 jours)
```

### 6. Cas spéciaux

- **0 résultat** → dis-le clairement : "Rien trouvé dans le vault sur '<sujet>'. Tu veux que je grep ailleurs (history Claude, brain, etc.) ?"
- **1 seul résultat** → skip le TL;DR, donne juste la source et son contenu
- **> 10 résultats** → groupe par dossier (`daily/`, `projects/`, `knowledge/`) et limite à 3 par dossier

## Anti-patterns

- **Jamais d'invention** : si le grep retourne rien, dis-le. Ne complète pas avec des connaissances générales.
- Ne lis pas les fichiers en entier — extraits ciblés de 5-10 lignes
- Ne propose pas d'agir/modifier — `/recall` est lecture seule
- Ne montre pas le path complet `/Users/issam/...` — chemin relatif au vault uniquement

## Exemples

```
/recall cloudflare workers
```
→ liste les notes qui mentionnent Cloudflare Workers, avec dates et quotes

```
/recall skapa
```
→ probablement match `projects/skapa.md` + plusieurs `daily/`
