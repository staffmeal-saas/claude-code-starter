# Agents Cookbook

Comment concevoir un agent efficace.

## Anatomie

```yaml
---
name: nom-court-kebab        # Obligatoire. Sera utilisé par Claude pour l'invoquer.
description: |
  Quand l'utiliser. Sois CONCRET avec des exemples — Claude lit cette description pour
  décider si l'agent matche la demande de l'utilisateur.
tools: Read, Grep, Glob, Bash # Optionnel. Si absent, hérite de tous les outils.
model: opus                   # Optionnel. inherit | opus | sonnet | haiku
---

You are a [rôle]. [Mission en une phrase].

## How to [tâche]
1. ...
2. ...

## Output format
...

## Anti-patterns
- ...
```

## Règles d'or

### 1. La description fait tout
Claude décide d'invoquer ton agent en lisant **uniquement** sa `description`. Mauvaise description = agent jamais utilisé.

❌ `description: Reviews code` — trop générique
✅ `description: Reviews code changes for correctness and security. Use proactively after finishing a feature, before commit, or when user asks for a code review. Returns a prioritized list (must-fix / should-fix / nit).`

Inclus :
- **Quand** l'invoquer (triggers concrets)
- **Quand NE PAS** l'invoquer (si pertinent)
- **Ce que ça retourne**

### 2. Limite les outils
Si ton agent fait du read-only, mets `tools: Read, Grep, Glob` — pas `Bash`, `Edit`, `Write`.

Bénéfices :
- Pas de risque qu'il modifie un fichier accidentellement
- Plus rapide (moins de tools = moins de tokens dans le system prompt)
- Plus prévisible

### 3. Output structuré
Force un format dans le prompt :
```markdown
## Output

Toujours retourner dans ce format :

\`\`\`
**Findings**: N
- file:line — issue
\`\`\`
```

Sinon tu auras 1 fois une liste, 1 fois un paragraphe, 1 fois du JSON…

### 4. Anti-patterns explicites
Liste ce que l'agent ne doit PAS faire. C'est souvent plus utile que de lister ce qu'il doit faire.

## Patterns d'agents

### Agent "review"
Read-only, produit une analyse. Tools : `Read, Grep, Glob, Bash` (Bash pour `git diff`).
Exemples : code-reviewer, security-auditor.

### Agent "build"
Lit, modifie, teste. Tools : tous.
Exemples : test-writer, docs-writer.

### Agent "explore"
Recherche rapide read-only. Tools : `Read, Grep, Glob`.
Exemples : explorer.

### Agent "specialist" (par stack/langage)
Très ciblé sur une techno (ex : "react-hooks-reviewer"). Description doit contenir le nom de la stack pour bien matcher.

## Comment Claude choisit un agent

Au moment où Claude reçoit une demande utilisateur, il scanne :
1. La liste de tous les agents disponibles (avec leur description)
2. La demande de l'utilisateur
3. Le contexte de la conversation

Puis il décide : "Cette demande matche-t-elle un agent ?"

Pour augmenter le taux de matching :
- Mets des **mots-clés** dans la description que l'utilisateur est susceptible d'employer
- Mentionne le **format de la demande** ("when user asks for X", "use proactively when Y")
- Inclus 1-2 **examples** dans la description si l'agent est non-évident

## Erreurs courantes

### "Mon agent n'est jamais invoqué"
→ Description trop vague. Ajoute des exemples concrets de triggers.

### "Mon agent fait n'importe quoi"
→ Pas de format de sortie spécifié. Force-le avec un exemple dans le prompt.

### "Mon agent prend 5 min pour répondre"
→ Trop de tools, ou prompt sans limites. Ajoute "Aim to complete in <X tool calls>".

### "Mon agent modifie des fichiers qu'il devrait juste lire"
→ Restreins `tools` à `Read, Grep, Glob`.

## Testing

Pour tester un agent rapidement :

```
> @nom-de-l-agent fait X
```

Le `@` force Claude à invoquer cet agent, peu importe la description.

Si l'agent fonctionne avec `@` mais pas en invocation auto → c'est la description qui est trop vague.
