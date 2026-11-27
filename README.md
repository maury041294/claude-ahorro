# claude-ahorro

Plugin de Claude Code para **gastar menos tokens** en cualquier proyecto, rama o chat (local o en la nube).

| Pieza | Qué hace | Cuándo |
|---|---|---|
| Gancho `SessionStart` (`hooks/inicio.sh`) | Inyecta lo ya sabido en ~25 líneas: rama, últimos commits, tamaño de CLAUDE.md, skills/agentes/índices del proyecto, `.claude/memoria.md` y 6 reglas de ahorro | Al iniciar, reanudar o compactar |
| Gancho `UserPromptSubmit` (`hooks/vigilante.sh`) | Recordatorio de 1 línea y, si la conversación pasó de `AHORRO_LIMITE_KB` (1 500 KB desde el último /compact), aviso para sugerir `/compact` o `/clear` | En cada petición |
| Skill `ahorro-tokens` | Reglas completas: leer, buscar, editar, delegar, responder, memoria, compactar | Tareas grandes o conversación larga |
| Skill `auditar-contexto` | Revisa una rama/proyecto y propone cómo ahorrar (CLAUDE.md corto, índices, historial, memoria) | `/ahorro:auditar-contexto` |

Solo usa `bash`, `sed`, `grep`, `wc` (en Windows, el Git Bash que ya usa Claude Code). Ningún dato sale del equipo.

## Instalar

### 1. En su PC (todas las carpetas y proyectos)
```
claude plugin marketplace add maury041294/claude-ahorro
claude plugin install ahorro@ahorro
```
Actualizar: `claude plugin marketplace update ahorro` y `claude plugin update ahorro@ahorro`.

### 2. En la nube (todos los chats de un entorno, cualquier rama)
En claude.ai/code → menú del entorno → Editar → **Script de configuración**, agregar:
```
claude plugin marketplace add maury041294/claude-ahorro && claude plugin install ahorro@ahorro || true
```
(El repositorio debe ser **público** para que el script lo pueda descargar; no contiene datos personales.)

### 3. Alternativa por rama (si no se usa el script)
`.claude/settings.json` de la rama:
```json
{
  "extraKnownMarketplaces": { "ahorro": { "source": { "source": "github", "repo": "maury041294/claude-ahorro" } } },
  "enabledPlugins": { "ahorro@ahorro": true }
}
```

## Ajustes
- `AHORRO_LIMITE_KB` (variable de entorno): tamaño desde el que avisa (por defecto 1500).
- `.claude/memoria.md` en cada proyecto: 20–40 líneas de lo esencial; se inyecta al iniciar.
