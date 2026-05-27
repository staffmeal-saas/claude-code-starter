---
description: Explique un fichier, une fonction, ou un concept du codebase de manière structurée et adaptée au niveau de l'utilisateur.
---

# /explain

Tu vas expliquer du code ou un concept. **Sois concret, pas généraliste.** Référence des fichiers et lignes précis, pas des principes abstraits.

## Workflow

### 1. Comprendre la cible
- Si l'utilisateur a précisé un fichier / une fonction / un concept → focus là-dessus
- Sinon → demande : "Tu veux que j'explique quoi ? (fichier, fonction, flow utilisateur, architecture globale...)"

### 2. Lire avant d'expliquer
- Ne devine jamais. Lis le code en entier (pas juste le diff).
- Pour un concept large : lis 3-5 fichiers pertinents pour avoir une vue d'ensemble.
- Lance `git log -p <fichier>` pour comprendre l'historique si le code est étrange.

### 3. Identifier le niveau de l'utilisateur
Indices :
- L'utilisateur connaît-il déjà la stack ? (regarde les questions qu'il pose dans la conversation)
- C'est son code, ou il découvre ? (`git log` peut aider — est-ce qu'il a commité dessus ?)
- Junior / senior ?

Adapte le niveau de détail en conséquence.

## Format de l'explication

```
# <Titre — fichier ou concept>

## En une phrase
<la version 30 secondes>

## Comment ça marche
<le mécanisme, en 3-5 paragraphes courts ou bullets>

## Points clés du code
- `path/file.ts:42` — <ce qui se passe ici>
- `path/file.ts:88` — <ce qui se passe là>

## Pourquoi c'est fait comme ça
<la décision de design, les tradeoffs — si tu peux la déduire du code ou du git log>

## Gotchas
<les pièges, les choses non-évidentes>
```

Si l'utilisateur veut juste une réponse rapide ("c'est quoi cette fonction ?"), saute le format et donne 2-3 phrases.

## Anti-patterns

- Ne ré-écris pas la doc officielle de React/Vue/etc. — si la question est "qu'est-ce que useEffect", donne un lien et focus sur l'usage dans **ce** repo.
- Ne fais pas un résumé file-par-file de tout le repo. Vise le truc utile.
- Pas d'analogies vaseuses ("c'est comme un chef de gare qui..."). Reste sur le code.
- Pas de "il est important de noter que" / "comme vous le savez peut-être"
