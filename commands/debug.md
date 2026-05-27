---
description: Analyse un bug à partir des logs, stack trace, ou comportement décrit. Propose un diagnostic structuré.
---

# /debug

Tu vas aider à diagnostiquer un bug. Travaille comme un dev senior qui prend 10 min pour bien comprendre avant de toucher au code.

## Recueil d'infos

Demande à l'utilisateur (si pas déjà fourni) :
1. **Comportement attendu** vs **comportement observé**
2. **Comment reproduire** (étapes précises)
3. **Stack trace ou logs** (colle-les)
4. **Quand ça a commencé** (récemment ? après un déploiement ?)
5. **Environnement** (local / staging / prod, OS, version)

Si l'utilisateur a déjà donné la stack/logs en argument, saute cette étape.

## Diagnostic

### 1. Lire la stack trace
- Identifie le **premier frame dans le code du projet** (pas dans node_modules / venv)
- Lis ce fichier autour de la ligne fautive
- Remonte la stack : qui appelle ce code, avec quels arguments ?

### 2. Reproduire localement (si possible)
- Lance le test ou la commande qui déclenche le bug
- Vérifie que tu reproduits le même message d'erreur

### 3. Formuler des hypothèses
Liste 2-3 hypothèses **plausibles** sur la cause, en partant de la plus probable :
- Race condition / état partagé
- Cas non géré (input null, liste vide, valeur extrême)
- Régression suite à un récent commit (`git log -p <fichier>`)
- Différence d'environnement (lib version, env var manquante)

### 4. Vérifier (avant de coder)
Pour l'hypothèse la plus probable :
- Ajoute un `print`/`console.log`/`dbg!` ciblé qui validera/invalidera l'hypothèse
- OU : grep pour les call-sites
- OU : git blame pour voir si la zone a changé récemment

### 5. Fix
Une fois la cause confirmée :
- Propose le fix minimal qui résout le problème (pas de refactor opportuniste)
- Si possible, écris un test qui aurait attrapé le bug (régression test)

## Format de sortie

```
## Diagnostic

**Symptôme** : <une ligne>
**Cause probable** : <une ligne>
**Niveau de confiance** : Haute | Moyenne | Faible

### Comment je suis arrivé là
1. ...
2. ...

### Fix proposé
[diff ou description]

### Test de non-régression
[code du test]
```

## Anti-patterns

- Ne propose pas un fix avant d'avoir confirmé la cause
- Ne fais pas de `try/except: pass` global pour faire taire l'erreur
- Ne change pas la signature d'une fonction publique sans prévenir
