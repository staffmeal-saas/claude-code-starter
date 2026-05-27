# MCP — Model Context Protocol

Les serveurs MCP étendent Claude Code avec de nouveaux outils (DB, GitHub, browser…).

## Comment activer

1. Copie `mcp.json` vers `~/.claude/mcp.json` (config globale) ou `.mcp.json` à la racine d'un projet (config locale).
2. Pour chaque serveur que tu veux activer :
   - Renomme la clé `"//_xxx_DISABLED"` en `"xxx"` (enlève le `//_` et le `_DISABLED`)
   - Remplace les tokens / paths d'exemple par les tiens
3. Redémarre Claude Code (`/restart` ou tue la session)

## Vérifier

Dans Claude Code :

```
/mcp
```

→ liste les serveurs connectés avec leur statut.

## Serveurs recommandés (par cas d'usage)

| Usage | Serveur | Note |
|---|---|---|
| Lire des fichiers en dehors du projet | `filesystem` | Limite le scope ! |
| Créer/voir des PRs, issues | `github` | Token avec scope `repo` |
| Tester du front visuellement | `chrome-devtools` | Headless ou pas |
| Explorer un schéma SQL | `postgres` | Connection en read-only de préférence |
| Recherche web | `brave-search` | Quota gratuit suffisant |

## En écrire un soi-même

Voir : https://modelcontextprotocol.io/quickstart/server

En Python, le pattern est `FastMCP` :

```python
from fastmcp import FastMCP

mcp = FastMCP("my-server")

@mcp.tool()
def hello(name: str) -> str:
    """Returns a greeting."""
    return f"Hello {name}!"

if __name__ == "__main__":
    mcp.run()
```

Puis dans `mcp.json` :

```json
{
  "mcpServers": {
    "my-server": {
      "command": "uv",
      "args": ["run", "--directory", "/path/to/server", "python", "server.py"]
    }
  }
}
```

## Sécurité

- **Ne commit jamais** ton `mcp.json` avec des tokens en clair.
- Préfère charger les secrets depuis l'env : `"env": { "TOKEN": "${env:GITHUB_TOKEN}" }`.
- Les serveurs MCP tournent en sous-processus avec tes droits utilisateur — n'installe que des serveurs de confiance.
