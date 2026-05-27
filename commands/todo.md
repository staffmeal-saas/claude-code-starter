---
description: Scan le repo pour les TODO / FIXME / XXX / HACK et présente une liste priorisée et actionnable.
---

# /todo

Tu vas scanner tout le repo pour les marqueurs `TODO`, `FIXME`, `XXX`, `HACK` et en faire une **liste exploitable**, pas un dump.

## Scan

Utilise ripgrep si dispo, sinon grep :

```bash
rg -n --no-ignore-vcs "TODO|FIXME|XXX|HACK" \
   --type-add 'code:*.{js,jsx,ts,tsx,py,go,rs,rb,php,java,kt,swift,vue,svelte,c,cpp,h,sh}' \
   -tcode .
```

Exclus :
- Les vendor / node_modules / target / dist / build
- Les minified files
- Les changelogs / CHANGELOG.md

## Classification

Pour chaque marqueur, classe-le :

### 🔴 Critique
- Sécurité (auth bypass, secret hardcodé, injection)
- Bugs connus en prod
- Régression imminente

### 🟠 Important
- Feature manquante référencée ailleurs
- Code mort à supprimer
- Migration en cours

### 🟡 Améliorations
- Refactor souhaitable
- Perf optimisation possible

### ⚪ Notes
- Idées ouvertes, brainstorming, "à voir un jour"

## Sortie

```
# TODO Audit — <N markers in M files>

## 🔴 Critique (X)
- `path/file.ts:42` — TODO: validate user input before SQL query
  → Risque injection SQL, à fixer avant prod.

## 🟠 Important (Y)
- `path/foo.py:88` — FIXME: handle timeout on external API call

## 🟡 Améliorations (Z)
- ...

## ⚪ Notes (W)
- ...
```

## Si l'utilisateur demande de "traiter" un TODO

- Lis le contexte autour
- Vérifie si le code/issue est toujours pertinent (peut être obsolète)
- Propose : (a) le faire maintenant, (b) ouvrir une issue GitHub, (c) supprimer le TODO s'il est obsolète

## Anti-patterns

- Ne lis pas chaque fichier dans son intégralité — seulement les 10 lignes autour de chaque marqueur
- Ne propose pas de "tout fixer" si le repo en a 200+ — priorise et propose un budget (ex : "je traite les 5 🔴 cette semaine")
