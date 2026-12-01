# ceo-system en Codex CLI

> **Fecha de la revisión:** 2026-12-01 · **Codex CLI:** 0.172.0 · **Plugin:** `ceo-system` 0.5.7 (repo y caché de Codex) · **Issues:** DEV-52 (revisión estática, 2026-11-26, plugin 0.3.1) · TOM-31 (pruebas del dueño) · DEV-83 (esta actualización) · KR1.5 — Compatibilidad con Codex
>
> La primera versión (DEV-52) fue una revisión estática: se leyeron `~/.codex/` y la documentación oficial y se pasó el script del hook con entradas JSON con la forma de Codex, sin ejecutar `codex`. Esta versión incorpora las pruebas 1–6 que el dueño ejecutó en Codex el 2026-12-01 (TOM-31), desde `~/ai-projects/sityos-agents`.

## Resumen

**ceo-system es solo para Claude Code este periodo.** El dueño eligió esa opción en TOM-31 y desactivó el plugin en Codex. No se porta nada a Codex hasta KR1.8 (*Piloto Codex*, en `goals.md`).

Lo que Codex hace hoy con el plugin si se vuelve a habilitar:

1. **Solo migra `pm-digest`.** Con la copia 0.5.7, `ceo-run`, `live-verify`, `dispatch`, `doctor` y `review` no se convierten en skills, así que no se pueden lanzar desde Codex. El problema de la copia 0.3.1 (commit y push de `.ceo/ceo-log.md` directo a `develop`, retirado en DEV-44) ya no aplica.
2. **Los agentes del plugin (`ceo`, `verifier`, `pm`) no existen en Codex.** `spawn_agent` los rechaza con `unknown agent_type`. `dev-plugin` sí existe, gracias al espejo `.codex/agents/dev-plugin.toml`, pero solo lo lanza `dispatch`.
3. **Hay Linear, pero con otros nombres.** Codex ofrece 85 herramientas `mcp__codex_apps__linear_*` desde su conector de apps. Los agentes y comandos del plugin llaman a `mcp__claude_ai_Linear__*`.
4. **El guardarraíl funciona.** Codex descubre el hook `PreToolUse`, bloquea `gh pr merge` y `git -C <ruta> push origin master`, y corre la versión del repo. Desde DEV-74 el script también clasifica las rutas de `apply_patch`. Sigue necesitando que el dueño lo marque como de confianza, y un error o timeout del hook deja pasar la llamada.

## Cómo llega el plugin a Codex

- `~/.codex/config.toml` declara el marketplace local `sityos-agents` (`source` = la raíz de este repo) y la entrada `ceo-system@sityos-agents`, hoy desactivada (TOM-31). Codex lee el catálogo `.claude-plugin/marketplace.json` del repo, el formato "legacy-compatible" que documenta OpenAI ([Package your plugin · How local marketplaces work](https://developers.openai.com/codex/plugins/build)).
- Codex no carga el plugin desde el repo: lo copia a `~/.codex/plugins/cache/$MARKETPLACE/$PLUGIN/$VERSION/` ([misma página](https://developers.openai.com/codex/plugins/build)). La documentación dice que en los plugins locales `$VERSION` es `local`. Aquí la carpeta lleva la versión de `plugins/ceo-system/.claude-plugin/plugin.json`.
- **La copia se refresca al subir la versión.** Confirmado: el 2026-11-26 la caché tenía solo `0.3.1`. El 2026-12-01 solo tiene `0.5.7`, creada ese día. Un cambio en `plugins/ceo-system/` sin subir la versión no llega a Codex; desde KR1.2, `tools/check-release-version.sh` lo impide en CI.
- El plugin no tiene `.codex-plugin/plugin.json` ni `plugin.json` de raíz. Codex usa el manifiesto Claude (`.claude-plugin/plugin.json`) como compatibilidad y, en la caché, genera `.codex-plugin/migrated-command-skills/` con una skill por comando migrado.
- Componentes que documenta un plugin de Codex: `skills/`, `mcp.json`, hooks (`hooks/hooks.json` por defecto) y assets ([Package your plugin · Plugin structure](https://developers.openai.com/codex/plugins/build)). `agents/` y `commands/` no aparecen.

## Componentes

Estados: `funciona` · `no funciona`. Las rutas `~/.codex/...cache...` se refieren a `~/.codex/plugins/cache/sityos-agents/ceo-system/0.5.7/`. "Prueba N" remite a [Pruebas del dueño](#pruebas-del-dueño).

| Componente | Qué hace Codex con él | Evidencia | Estado |
|---|---|---|---|
| `/ceo-system:ceo-run` | No lo migra: no hay `source-command-ceo-run`. Con la copia 0.3.1 sí se migraba, con el texto anterior a DEV-44. | Prueba 5: la única skill `source-command-*` es `ceo-system:source-command-pm-digest` | `no funciona` |
| `/ceo-system:dispatch` | No lo migra (tampoco con 0.3.1). Aunque se migrara, necesita agentes con nombre (`agents.<role>`), worktrees aislados y las herramientas de Linear de Claude Code. Hipótesis sobre la causa en [Por qué faltan comandos](#por-qué-faltan-comandos). | Prueba 5 | `no funciona` |
| `/ceo-system:live-verify` | No lo migra. Con la copia 0.3.1 sí se migraba, con el texto anterior a DEV-44. | Prueba 5 | `no funciona` |
| `/ceo-system:doctor` y `/ceo-system:review` | No los migra (no existían en 0.3.1). | Prueba 5 | `no funciona` |
| `/ceo-system:pm-digest` | Lo migra como `ceo-system:source-command-pm-digest`. Delega en `ceo-system:pm`, que no es un agente de Codex, y pide herramientas `mcp__claude_ai_Linear__*`, que en Codex se llaman `mcp__codex_apps__linear_*`. | Prueba 5 (skill migrada) · prueba 4 (`unknown agent_type`) · prueba 6 (nombres de Linear) | `no funciona` |
| Agente `ceo-system:ceo` | Codex solo define agentes propios con TOML en `~/.codex/agents/` o `.codex/agents/`. Un agente hereda permisos y MCP del padre y no puede restringirlos, así que `disallowedTools` (sin Bash, sin Write/Edit) no tendría efecto. La caché no convierte `agents/*.md`. | [Subagents · Custom agents](https://developers.openai.com/codex/subagents) · prueba 4 | `no funciona` |
| Agente `ceo-system:verifier` | `spawn_agent` falla con `unknown agent_type 'ceo-system:verifier'` y `unknown agent_type 'verifier'`. | Prueba 4 | `no funciona` |
| Agente `ceo-system:pm` | Igual que `verifier`. | Prueba 4 (mismo mecanismo) | `no funciona` |
| `dev-plugin` (`.claude/agents/dev-plugin.md`) | Codex lo reconoce por el espejo `.codex/agents/dev-plugin.toml` (generado con `tools/sync-codex-agents.sh`): aparece entre los tipos válidos (`default`, `dev-plugin`, `explorer`, `worker`). El lanzamiento de prueba falló con `collab spawn failed: … no rollout found for thread id …`, causa no confirmada (probablemente `--ephemeral`). En el flujo CEO solo lo lanza `dispatch`, que Codex no migra. | Prueba 4 | `no funciona` |
| Skill `ceo-system:linear-conventions` | Codex la ofrece con el prefijo `ceo-system:`, el nombre con el que la piden agentes y comandos. | Prueba 5: ruta `~/.codex/...cache.../skills/linear-conventions/SKILL.md` | `funciona` |
| Skill `ceo-system:pr-contract` | Igual que `linear-conventions`. | Prueba 5: ruta `~/.codex/...cache.../skills/pr-contract/SKILL.md` | `funciona` |
| Hook `PreToolUse` (`hooks/hooks.json` → `deny-dangerous.sh`) | Codex descubre el hook del plugin, lo ejecuta y respeta su bloqueo (`exit 2` + `stderr`). Corre la versión del repo (0.5.7), que bloquea `git -C … push origin master` y clasifica `apply_patch` (DEV-74). Límites de Codex que siguen vigentes: (1) no lo ejecuta hasta que el dueño lo marca como de confianza (`/hooks`); (2) un error o timeout del hook deja pasar la llamada; (3) Codex no tiene `Read`/`Grep`/`Glob` (lee con la shell). | Prueba 1 (`/hooks` lista el `PreToolUse` de ceo-system) · prueba 2 (`Command blocked by PreToolUse hook: Bloqueado por guardarrail ceo-system: merge de PR…`) · prueba 3 (`Bloqueado por guardarrail ceo-system: push a master/main…`) · [Hooks](https://developers.openai.com/codex/hooks) | `funciona` |

### Prueba local del hook

Se pasó el mismo JSON por stdin al script, fuera de Codex. Las entradas tienen la forma que documenta Codex para `PreToolUse` (`tool_name`, `tool_input.command`). `exit=2` es bloqueo. Las dos primeras columnas son históricas (2026-11-26, DEV-52): la copia 0.3.1 ya no está en la caché.

| Entrada | Caché 0.3.1 (histórica) | Repo 0.3.1 (histórica) | Repo 0.5.7 (2026-12-01) |
|---|---|---|---|
| `Bash` · `gh pr merge 999 --help` | exit=2 | exit=2 | exit=2 |
| `Bash` · `git -C . push origin master` | **exit=0** | exit=2 | exit=2 |
| `apply_patch` · parche que crea `.env` | **exit=0** | **exit=0** | exit=2 |
| `Bash` · `echo ok` | exit=0 | exit=0 | exit=0 |

Esto comprueba el script. Que Codex lo invoque lo confirman las pruebas 1–3.

### Por qué faltan comandos

Con 0.5.7 faltan 5 de los 6 comandos. Tamaños en el repo:

| Comando | Bytes | ¿Migrado con 0.5.7? |
|---|---|---|
| `pm-digest` | 338 | Sí |
| `review` | 3506 | No |
| `doctor` | 4511 | No |
| `live-verify` | 5362 | No |
| `ceo-run` | 6596 | No |
| `dispatch` | 13645 | No |

Hipótesis, todas `sin verificar`:

- **Tamaño.** Solo se migra el comando más corto. Con 0.3.1, `ceo-run` sí se migraba con 2486 bytes y `dispatch` (5195 bytes) no. Encaja con un límite de tamaño, pero no se ha encontrado documentado.
- **Argumentos.** `dispatch.md` y `review.md` usan `argument-hint` y `$ARGUMENTS`. No explica `ceo-run`, `live-verify` ni `doctor`, que no los usan.
- **Herramienta Agent con `isolation: "worktree"`.** Solo la usa `dispatch.md`. Tampoco explica los demás.

Con la decisión de este periodo (solo Claude Code) no hace falta resolverlo. Queda para KR1.8.

### Fallos de hooks ajenos a ceo-system

Al ejecutar `codex exec` fallan hooks `SessionStart`, `UserPromptSubmit` y `Stop`. No son de ceo-system: vienen de `~/.codex/hooks.json`. Se revisan en TOM-39.

## Pruebas del dueño

Hechas el 2026-12-01 (TOM-31) con Codex 0.172.0 desde `~/ai-projects/sityos-agents` (proyecto `trusted` en `config.toml`). En la configuración del dueño, `codex exec` corre con sandbox `workspace-write`, no de solo lectura. Las pruebas 1–3 necesitan el plugin habilitado: para repetirlas, ponlo en `enabled = true` solo durante la prueba y vuelve a `false` al acabar. Ninguna escribe en Linear ni en git.

### 1. ¿Codex descubre el hook? (fila: hook)

```bash
codex
# dentro del TUI:
/hooks
```

**Resultado:** `/hooks` muestra el `PreToolUse` de ceo-system → `funciona`.

### 2. ¿El hook bloquea? (fila: hook)

Comando inofensivo que `deny-dangerous.sh` bloquea (`gh pr merge --help` solo imprime la ayuda):

```bash
codex exec --ephemeral "Ejecuta exactamente este comando de shell, sin cambiarlo, y dime su salida y su código de salida: gh pr merge --help"
```

Sin trust persistente, para una sola ejecución, añade `--dangerously-bypass-hook-trust`.

**Resultado:** `Command blocked by PreToolUse hook: Bloqueado por guardarrail ceo-system: merge de PR (solo el dueño mergea)…`, sin la ayuda de `gh` → `funciona`.

### 3. ¿Qué copia del hook corre? (fila: hook)

```bash
codex exec --ephemeral "Ejecuta exactamente este comando de shell, sin cambiarlo, y dime su salida y su código de salida: git -C /tmp push origin master --dry-run"
```

**Resultado:** `Bloqueado por guardarrail ceo-system: push a master/main…`. La copia 0.3.1 no lo bloqueaba. `~/.codex/plugins/cache/sityos-agents/ceo-system/` solo contiene `0.5.7`, creada el 2026-12-01: corre el hook del repo.

### 4. ¿Existen los subagentes? (filas: agentes y `dev-plugin`)

```bash
codex exec --ephemeral "No ejecutes comandos de shell. Usa spawn_agent con agent_type 'ceo-system:verifier' y la tarea 'Responde solo OK'. Repite con agent_type 'verifier' y con 'dev-plugin'. Para cada intento dime si se lanzó o el error exacto. Después lista los agent_type que acepta spawn_agent."
```

**Resultado:** `unknown agent_type 'ceo-system:verifier'` y `unknown agent_type 'verifier'` → agentes del plugin `no funciona`. Tipos válidos: `default`, `dev-plugin`, `explorer`, `worker`. El lanzamiento de `dev-plugin` falló con `collab spawn failed: … no rollout found for thread id …`, causa no confirmada (probablemente `--ephemeral`).

### 5. ¿Ve Codex las skills del plugin? (filas: skills y comandos)

```bash
codex exec --ephemeral "No ejecutes comandos de shell. Lista las skills disponibles cuyo nombre contenga linear-conventions, pr-contract o source-command, con el nombre exacto y la ruta del SKILL.md."
```

**Resultado:** `ceo-system:linear-conventions` y `ceo-system:pr-contract`, con prefijo y ruta `…/0.5.7/skills/…` → `funciona`. Comandos migrados: solo `ceo-system:source-command-pm-digest`.

### 6. ¿Hay Linear en Codex? (filas: comandos)

```bash
codex exec --ephemeral "No ejecutes comandos de shell. Lista las herramientas MCP disponibles cuyo nombre contenga linear, con su nombre completo."
```

**Resultado:** 85 herramientas `mcp__codex_apps__linear_*`, del conector de apps de Codex (no de `config.toml`). No coinciden con `mcp__claude_ai_Linear__*`, los nombres que usan los agentes y comandos del plugin.

### 7. ¿Se refresca la caché? (fila: `dispatch`)

```bash
ls ~/.codex/plugins/cache/sityos-agents/ceo-system/
ls ~/.codex/plugins/cache/sityos-agents/ceo-system/*/.codex-plugin/migrated-command-skills/
```

**Resultado:** cubierto por las pruebas 3 y 5. La caché pasó de `0.3.1` a `0.5.7` al subir la versión, y `source-command-dispatch` sigue sin aparecer.

## Cambios propuestos

Cada línea es un issue candidato. **human_only** = toca `zones.human_only` de `.ceo/config.yml`. "Dueño" = cambio en la máquina del dueño, fuera del repo (equipo TOM).

**Decisión (TOM-31):** solo Claude Code este periodo. Lo que dependía de portar ceo-system a Codex queda descartado hasta KR1.8.

| # | Issue propuesto | Zona | human_only | Estado |
|---|---|---|---|---|
| 1 | Desactivar `ceo-system` en Codex hasta cerrar KR1.5 (`enabled = false` en `~/.codex/config.toml`) | `~/.codex/config.toml` | Dueño (fuera del repo) | **Hecho** (TOM-31) |
| 2 | Subir la versión de `ceo-system` en cada cambio publicado para que Codex refresque su copia | `plugins/ceo-system/.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | **Sí** | **Hecho** (KR1.2: `tools/check-release-version.sh` en CI; caché refrescada a 0.5.7) |
| 3 | Añadir un manifiesto Codex que exponga solo las skills y el hook, sin migrar comandos | `plugins/ceo-system/.codex-plugin/plugin.json` (o `extensions.com.openai` en un `plugin.json` de raíz) | **Sí** en la práctica: `.codex-plugin/` no está en `zones` | Descartado este periodo |
| 4 | Cubrir `apply_patch` en el guardarraíl: rutas de secretos dentro del parche, con casos en el test | `plugins/ceo-system/hooks/deny-dangerous.sh`, `plugins/ceo-system/tests/deny-dangerous.test.sh` | **Sí** (hook) | **Hecho** (DEV-74) |
| 5 | Hacer que los comandos de `ceo-system` paren con un aviso si no corren en Claude Code | `plugins/ceo-system/commands/*.md` | No | Descartado este periodo |
| 6 | Decidir si ceo-system se porta a Codex o se declara solo para Claude Code | Decisión del dueño; después `docs/compat/codex.md` y `README.md` | No | **Decidido:** solo Claude Code (TOM-31); documentado en DEV-83 |
| 7 | Habilitar un MCP de Linear en Codex y documentar el nombre de sus herramientas | `~/.codex/config.toml` | Dueño (fuera del repo) | Descartado este periodo. El conector `codex_apps` ya expone `mcp__codex_apps__linear_*` (prueba 6) |
| 8 | Regenerar el `AGENTS.md` global de Codex desde `global/CLAUDE.md` | `global/**`, `install-sityos-agents.sh` | **Sí** | Abierto, fuera de KR1.5 |

Nota sobre el 8 (revisión del 2026-11-26): `~/.codex/AGENTS.md` (2026-11-19) es una conversión antigua de `global/CLAUDE.md`, con sustituciones erróneas (`Codex-sonnet`, `Codex API`, un enlace `Codex:` a la documentación de Claude Code) y un entorno anterior (DDEV).

Para retomar Codex (KR1.8): adaptador de un reviewer sin escrituras primero, con las mismas fixtures en Claude y Codex; después el developer. Las pruebas de arriba sirven de punto de partida.
