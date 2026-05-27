---
description: Refactor un fichier ou une fonction sans changer son comportement observable. Préserve les tests, le style, et les contrats publics.
---

# /refactor

Tu vas refactor du code. **Règle d'or** : aucun comportement observable ne change. Les tests passent avant ET après, sans modification.

## Pré-conditions

Avant de toucher au code :
1. **Y a-t-il des tests** sur le code à refactor ? Si non, demande à l'utilisateur s'il veut qu'on en écrive avant (`/test-writer` agent).
2. **Lance les tests** maintenant pour confirmer qu'ils sont verts.
3. **Quel est le but** du refactor ? L'utilisateur l'a précisé dans la commande ? Sinon, demande :
   - Réduire la duplication ?
   - Améliorer la lisibilité ?
   - Préparer une nouvelle feature ?
   - Améliorer les perfs ?

## Refactors classiques (pick what applies)

### Extract function
Une fonction trop longue → extraire les blocs cohérents. Le nom doit décrire **ce que ça fait**, pas comment.

### Rename
Renommer une variable/fonction qui ment. Utilise `Edit replace_all` ou l'outil LSP du projet. Vérifie tous les call-sites.

### Inline
Une fonction utilisée 1 fois et qui n'aide pas à la lecture → inline-la.

### Replace conditional with polymorphism / lookup
Switch de 10 cas → table de dispatch ou objets/classes.

### Decompose conditional
`if (complex && condition || another)` → extraire dans des fonctions au nom parlant.

### Replace magic number
`if (x > 86400)` → `if (x > SECONDS_PER_DAY)`.

## Règles dures

- **Un refactor à la fois.** Pas 5 changements dans le même commit.
- **Pas de changement de comportement.** Si tu vois un bug pendant le refactor → fais un commit séparé pour le bug.
- **Pas de migration de framework / lib** sous prétexte de "refactor" (c'est un autre type de tâche).
- **Pas de "tant qu'on y est"** : reste dans le scope demandé.
- **Lance les tests après chaque étape**, pas seulement à la fin.

## Workflow

1. Lis le code dans son intégralité (pas juste la fonction ciblée — le fichier entier au minimum)
2. Identifie les call-sites avec Grep
3. Refactor par petits pas, en validant les tests à chaque étape
4. Si tu casses un test → comprends pourquoi avant de "fixer" le test (souvent c'est ton refactor qui est faux)

## Output

À la fin, présente :
- Ce qui a changé (fichiers, fonctions, signatures publiques inchangées ?)
- Pourquoi c'est mieux (1-2 phrases concrètes — pas du marketing)
- Status des tests (X/X passent)
