# Contributing

Merci de vouloir contribuer ! Le starter pack a vocation à rester **léger et générique**.

## Ce qui est bienvenu

- 🪝 **Nouveaux hooks** utiles à beaucoup de monde (sécurité, productivité)
- 🤖 **Agents génériques** (pas trop spécifiques à une stack — celles-là, mets-les dans ton fork)
- ⚡ **Slash commands** pour des workflows fréquents
- 📚 **Améliorations de docs** (clarté, exemples manquants)
- 🐛 **Bug fixes** sur l'installer / les hooks

## Ce qui ne sera probablement pas mergé

- Configs perso (tes paths, tes tokens, ton style — c'est ce que `CLAUDE.md` est fait pour côté user)
- Skills très spécifiques à une stack peu courante
- Dépendances lourdes (le pack doit rester portable)
- Du code qui ne respecte pas le principe "shell uniquement" pour les hooks (pas de Node/Python requis)

## Workflow PR

1. Fork & branche : `feat/<short-desc>`, `fix/<short-desc>`
2. Pour les hooks : teste sur **macOS et Linux** si possible
3. Pour les nouveaux fichiers, ajoute-les à `install.sh` (FILES ou DIRS)
4. Update le README s'il y a une nouvelle feature visible
5. Ouvre la PR avec :
   - **Pourquoi** ce changement
   - **Comment** tester
   - **Captures** si visuel (statusline, hook output…)

## Style

- Shell scripts : `set -uo pipefail`, `shellcheck`-clean
- Markdown : pas de tiret cadratin (`—`), pas d'em dash
- Français ou anglais OK pour les commits, doc en français pour l'instant

## License

En contribuant, tu acceptes que ton code soit publié sous la même license MIT que le projet.
