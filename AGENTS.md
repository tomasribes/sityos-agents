# AGENTS.md — sityos-agents

Instrucciones para quien mantiene este repo (personas y agentes). La instalación en
repos consumidores y el uso del plugin están en [`README.md`](README.md): no se
repiten aquí.

Este repo es la fuente del `CLAUDE.md` global, de las skills `sityos-*` y del plugin
`ceo-system`. Un error aquí afecta a todas las sesiones del dueño y a todos los repos
del sistema CEO.

## Componentes

| Ruta | Responsabilidad | Quién lo consume |
|---|---|---|
| `global/CLAUDE.md` | Instrucciones globales; symlink a `~/.claude/CLAUDE.md` | Todas las sesiones de Claude Code del dueño |
| `global/rules/*.md` | Estándares por lenguaje con frontmatter `paths`; symlinks en `~/.claude/rules/` | Sesiones del dueño, solo al leer o editar un fichero que coincide |
| `global/references/*.md` | Inventario de proyectos y stack (`projects.md`) y marca Sityos (`brand.md`); no se enlazan ni se importan | Sesiones del dueño, que los leen cuando hacen falta |
| `agents/sityos-*/SKILL.md` | Skills `sityos-*` (el directorio se llama `agents/`, pero son skills); el instalador las enlaza en `~/.claude/skills` | Sesiones del dueño en proyectos Sityos |
| `project-override/` | Plantilla de `CLAUDE.md` y comandos (`.claude/commands/`) para un proyecto Drupal | `install-sityos-agents.sh --project <ruta>` |
| `install-sityos-agents.sh` | Instalador: escribe en `~/.claude` (skills, MCP de usuario, symlink del global) | Solo el dueño, a mano |
| `.claude-plugin/marketplace.json` | Catálogo del marketplace `sityos-agents` | Claude Code de los repos consumidores |
| `plugins/ceo-system/` | Plugin: `agents/`, `commands/`, `skills/`, `hooks/`, `tests/` y `.claude-plugin/plugin.json` | Repos con `ceo-system@sityos-agents` habilitado |
| `plugins/sityos-dev/` | Plugin opcional con agentes dev por stack (`agents/dev-drupal.md`, `agents/dev-typescript.md`) y `.claude-plugin/plugin.json`; versión y tag `sityos-dev-v*` propios; necesita `ceo-system` | Repos con `sityos-dev@sityos-agents` habilitado y `agents.dev: sityos-dev:<agente>` |
| `.claude/agents/dev-plugin.md` | Agente dev de este repo (`agents.dev` en `.ceo/config.yml`) | `/ceo-system:dispatch` en este repo |
| `.github/workflows/ci.yml` | Gate en GitHub Actions; un run verde en `master` es la señal "live" | Pushes y PRs a `develop`/`master` · verificador (`live.deploy_workflow`) |
| `.github/workflows/release-tag.yml` | Crea el tag `<name>-vX.Y.Z` de cada plugin del catálogo que aún no lo tenga, tras un `ci.yml` verde en `master` | Repos consumidores que fijan `ref` |
| `.ceo/` | Contrato CEO del repo (`.ceo/config.yml`) y log; solo el dueño | Agentes y comandos de `ceo-system` |
| `goals.md` | Objetivos y Key Results del periodo; solo el dueño | Agente CEO (`/ceo-system:ceo-run`) |
| `docs/audits/` | Auditorías de arquitectura (origen de los KR) | Dueño y agente CEO |
| `docs/agents-battery.md` | Qué agentes son globales y cuáles locales, roles TAIS y plantilla del developer reducido | Dueño y repos consumidores |
| `tools/sync-codex-agents.sh` | Genera `.codex/agents/*.toml` desde `.claude/agents/*.md` de un repo (`--check` para CI) | Repos con espejo Codex |

## Comprobación

Desde la raíz, en este orden (`gate.commands` de `.ceo/config.yml`). Todo en verde
antes de abrir un PR:

```bash
bash -n install-sityos-agents.sh plugins/ceo-system/hooks/deny-dangerous.sh plugins/ceo-system/tests/deny-dangerous.test.sh tools/sync-codex-agents.sh tools/tests/sync-codex-agents.test.sh
bash plugins/ceo-system/tests/deny-dangerous.test.sh
bash tools/tests/sync-codex-agents.test.sh
bash tools/sync-codex-agents.sh --check .
claude plugin validate --strict .
claude plugin validate --strict ./plugins/ceo-system
```

1. Sintaxis de los scripts Bash.
2. Casos permitidos y bloqueados del guardarraíl (exit 0 = todo verde).
3. Casos del generador del espejo Codex.
4. `.codex/agents/` al día con `.claude/agents/`. Si falla, regenera con
   `bash tools/sync-codex-agents.sh .` y commitea el resultado.
5. Manifiesto del marketplace.
6. Manifiesto y componentes del plugin.

`ci.yml` repite los seis (con más ficheros en `bash -n`) y añade, tras el
paso 2, las pruebas del doctor y la prueba del instalador en un perfil temporal
(`HOME` y `PATH` aislados, con un `claude` falso); tras el paso 4, el gate de
versión del plugin; tras el paso 6, la validación de `sityos-dev`, y al final
shellcheck:

```bash
bash -n install-sityos-agents.sh plugins/ceo-system/hooks/deny-dangerous.sh plugins/ceo-system/tests/deny-dangerous.test.sh tools/sync-codex-agents.sh tools/tests/sync-codex-agents.test.sh tools/check-release-version.sh tools/tests/check-release-version.test.sh tools/tests/install-sityos-agents.test.sh plugins/ceo-system/scripts/ceo-doctor.sh plugins/ceo-system/tests/ceo-doctor.test.sh plugins/ceo-system/evals/run.sh plugins/ceo-system/evals/bin/gh plugins/ceo-system/evals/scaffold/*.sh plugins/ceo-system/evals/*/scaffold.sh
bash plugins/ceo-system/tests/ceo-doctor.test.sh
bash tools/tests/install-sityos-agents.test.sh
bash tools/tests/check-release-version.test.sh
bash tools/check-release-version.sh
claude plugin validate --strict ./plugins/sityos-dev
shellcheck -S error install-sityos-agents.sh plugins/ceo-system/hooks/*.sh plugins/ceo-system/tests/*.sh plugins/ceo-system/scripts/*.sh tools/*.sh tools/tests/*.sh plugins/ceo-system/evals/run.sh plugins/ceo-system/evals/bin/gh plugins/ceo-system/evals/scaffold/*.sh plugins/ceo-system/evals/*/scaffold.sh
```

`check-release-version.sh` falla si las versiones de `plugin.json` y
`marketplace.json` no coinciden, o si `plugins/ceo-system` cambió desde el
último tag `ceo-system-v*` sin subir la versión. Ejecútalos también en local
antes del PR hasta que estén en `gate.commands`.

## Lo que no se ejecuta

Cambian el perfil de la máquina del dueño o los plugins instalados
(`gate.never_run`). Ningún agente los ejecuta:

```
bash install-sityos-agents.sh
claude plugin install
claude plugin update
claude plugin marketplace add
claude plugin marketplace update
claude mcp add
```

Para probar el plugin sin instalarlo, ver `CLAUDE.md` (`--plugin-dir`).

## Ramas y zonas

- Base: `develop`. Una rama y un PR contra `develop` por issue.
- `master` es protegida: solo el dueño fusiona `develop` → `master`. Nunca push a
  `master` ni `--force`.
- Las zonas `human_only`, `forbidden` y `sandbox` se definen en `zones` de
  `.ceo/config.yml`, que es la única fuente. Consúltalas allí antes de tocar un fichero.

## Convenciones

- Código, comentarios y commits en inglés. Prompts de agentes y documentación de
  usuario en español.
- Un cambio de comportamiento del plugin actualiza el `README.md` en un commit aparte
  del mismo PR.
- Un cambio en `plugins/ceo-system/hooks/deny-dangerous.sh` añade sus casos a
  `plugins/ceo-system/tests/deny-dangerous.test.sh`. El hook falla cerrado: no se
  debilita para que un test pase.
