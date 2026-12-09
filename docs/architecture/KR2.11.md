# KR2.11 — Agentes dev por stack

Issue: DEV-136 · 2026-12-09 (UTC)

### Contexto
Hoy cada repo consumidor mantiene su propio `.claude/agents/dev-*.md` (plantilla en `docs/agents-battery.md`), que carga `ceo-system:dev-protocol` (`plugins/ceo-system/skills/dev-protocol/SKILL.md`) y añade entorno y normas del stack; el de este repo es `.claude/agents/dev-plugin.md`. KR2.11 lleva los dev de Drupal y TypeScript a un plugin opcional `sityos-dev` en el mismo marketplace (`.claude-plugin/marketplace.json`), con versión propia. Hoy todo el tooling de versiones da por hecho un solo plugin: `tools/check-release-version.sh` y `.github/workflows/release-tag.yml` leen `.plugins[0]` y el tag `ceo-system-v*`, y `release-tag.yml` compara todo `.claude-plugin` para decidir si un tag existente coincide. `plugins/ceo-system/scripts/ceo-doctor.sh` solo resuelve `ceo-system:<x>` o agentes locales: `sityos-dev:dev-drupal` da `ERROR nombre de agente no válido`, y `plugins/ceo-system/commands/dispatch.md` (paso 3) solo acepta agentes locales o de `ceo-system`. Zonas `human_only` afectadas: `.claude-plugin/**`, `plugins/*/.claude-plugin/**`, `.github/**` y `.ceo/**`.

### Componentes
- Plugin `sityos-dev` (`plugins/sityos-dev/`) → solo agentes `dev-<stack>`, sin comandos, hooks ni skills propias · depende en tiempo de ejecución de `ceo-system` (protocolo, convenciones, contrato de PR y guardarraíl), que el repo consumidor también tiene habilitado.
- Agente `sityos-dev:dev-drupal` → developer de Drupal 11: precarga `ceo-system:dev-protocol`, `ceo-system:linear-conventions` y `ceo-system:pr-contract`, y añade solo `## Entorno`, `## Normas del stack`, `## Condiciones de parada extra` y `## Resumen del gate`, igual que la plantilla de `docs/agents-battery.md`.
- Agente `sityos-dev:dev-typescript` → lo mismo para TypeScript/Node (`npm ci` dentro del worktree, tipado estricto, sin dependencias nuevas).
- Entrada `sityos-dev` del catálogo → segunda entrada de `plugins[]` con su `version`; `metadata.version` sigue siendo la de `ceo-system` (no cambia la regla de hoy ni el `jq` de `CLAUDE.md`, salvo que ahora la entrada de ceo-system se busca por `name` y no por posición).
- Gate de versión por plugin (`tools/check-release-version.sh`) → recorre `plugins[]` del catálogo; para cada `<name>` compara `plugins/<name>/.claude-plugin/plugin.json` con su entrada, y exige subir la versión si `plugins/<name>` cambió desde el tag más alto `<name>-v*`. Un cambio en `sityos-dev` no obliga a subir `ceo-system`, y al revés.
- Tag por plugin (`release-tag.yml`) → tras un `ci` verde en `master`, crea `<name>-v<version>` para cada plugin si no existe. Si ya existe, compara solo `plugins/<name>` y la entrada `<name>` del catálogo (con `jq`), no todo `.claude-plugin`. Un plugin que falla no impide etiquetar al otro; el job falla al final.
- Doctor (`ceo-doctor.sh`) → `agents.<rol>: <plugin>:<agente>` con un prefijo que no es `ceo-system` se busca en `<plugin_dir>/../<plugin>/agents/<agente>.md` (estructura de este repo y `--plugin-dir`). Si está: `OK` y las mismas comprobaciones de skills, `dev-protocol` y herramientas de Linear que un agente local. Si no está: `WARN agents.<rol> <v> no comprobable desde <plugin_dir>`, nunca `OK`. Aparte, `WARN` si el `.claude/settings.json` del repo no contiene `"<plugin>@sityos-agents"` (búsqueda literal con `grep -q`, sin volcar el fichero). Sin espejo Codex para agentes de plugin, igual que con `ceo-system:*`.
- Dispatch (`dispatch.md`, paso 3) → el agente existe si es local, `ceo-system:<nombre>` o `<plugin>:<nombre>` de un plugin habilitado. La comprobación que ya existe ("el tipo de agente está disponible en la sesión") es la que decide; si no lo está, se descarta con `plugin <plugin> no habilitado o requiere reiniciar la sesión`. El prompt de lanzamiento no cambia.
- Repo consumidor (fuera de este proyecto, regla 9) → habilita `ceo-system@sityos-agents` y `sityos-dev@sityos-agents` en su `.claude/settings.json`, fija el `ref` del marketplace y pone `agents.dev: sityos-dev:dev-drupal` (o `dev-typescript`) en `.ceo/config.yml`.

### Ficheros
- `plugins/sityos-dev/.claude-plugin/plugin.json` (nuevo) → `name: sityos-dev`, `version: 0.1.0`, descripción, autor y licencia como `ceo-system`.
- `plugins/sityos-dev/agents/dev-drupal.md` (nuevo) → frontmatter `name`, `description`, `tools` (las de `docs/agents-battery.md`) y `skills: ceo-system:dev-protocol, ceo-system:linear-conventions, ceo-system:pr-contract`; cuerpo de unas 25–40 líneas.
- `plugins/sityos-dev/agents/dev-typescript.md` (nuevo) → igual, stack TypeScript.
- `.claude-plugin/marketplace.json` → entrada `{"name": "sityos-dev", "source": "./plugins/sityos-dev", "version": "0.1.0", ...}`.
- `tools/check-release-version.sh` → bucle por `plugins[]`; `metadata.version` igual a la entrada `ceo-system`; tag y ruta por plugin.
- `tools/tests/check-release-version.test.sh` → casos con dos plugins: bump solo de uno, versión de una entrada desalineada, tag de un solo prefijo, sin tags.
- `.github/workflows/release-tag.yml` → bucle por plugin, diff acotado a `plugins/<name>` y a la entrada del catálogo.
- `.github/workflows/ci.yml` → paso `claude plugin validate --strict ./plugins/sityos-dev`.
- `plugins/ceo-system/scripts/ceo-doctor.sh` → resolución de `<plugin>:<agente>` y aviso de `enabledPlugins`.
- `plugins/ceo-system/tests/ceo-doctor.test.sh` → casos `sityos-dev:<x>` encontrado, no encontrado, prefijo no válido y settings sin el plugin.
- `plugins/ceo-system/tests/fixtures/doctor/plugin-agent.yml` (nuevo) → config con `agents.dev: sityos-dev:dev-fixture`.
- `plugins/ceo-system/commands/dispatch.md` → regla "el agente existe" del paso 3.
- `plugins/ceo-system/commands/doctor.md` → una línea sobre agentes de otro plugin.
- `plugins/ceo-system/.claude-plugin/plugin.json` → bump de `ceo-system` en los PR del doctor y de dispatch.
- `README.md` → sección de `sityos-dev` (habilitarlo por proyecto, `ref`, `agents.dev`), versiones por plugin y doctor.
- `docs/agents-battery.md` → el developer puede venir de `sityos-dev` o ser local; criterio para elegir.
- `AGENTS.md` → fila `plugins/sityos-dev/` en *Componentes* y el paso de validación en *Comprobación*.
- `CLAUDE.md` → comandos de versión por nombre de plugin.
- `.ceo/config.yml` → `claude plugin validate --strict ./plugins/sityos-dev` en `gate.commands` (lo hace el dueño).

### Riesgos
- Zona `human_only`: `plugin.json` de los dos plugins, `.claude-plugin/marketplace.json`, `.github/workflows/*.yml` y `.ceo/config.yml` → cada elemento de la Partición que los toca lo dice; los fusiona el dueño.
- Un `ref` por marketplace: el consumidor fija un único tag y recibe la instantánea de los dos plugins → todo tag se crea sobre un `master` con `ci` verde, así que cualquier tag es un par consistente. Regla: fijar el tag más reciente que contenga las versiones que el repo necesita, de cualquiera de los dos prefijos. Sin mitigar: subir `ref` por `sityos-dev` puede traer también un `ceo-system` más nuevo; el PR del consumidor lo dice.
- Los agentes de `sityos-dev` dependen de skills de `ceo-system`: si el repo no tiene `ceo-system` habilitado, `skills:` no carga el protocolo → cada agente añade una condición de parada ("si `ceo-system:dev-protocol` no está disponible, para y dilo") y el doctor avisa si falta en `enabledPlugins`. ⚠️ Verificar con `claude --plugin-dir ./plugins/ceo-system --plugin-dir ./plugins/sityos-dev` que un agente de plugin precarga skills con prefijo de otro plugin.
- Los agentes de plugin ignoran `hooks`, `mcpServers` y `permissionMode` → ningún control del diseño depende de ellos; el guardarraíl sigue siendo el hook de `ceo-system`, que carga el mismo repo.
- `release-tag.yml` compara hoy todo `.claude-plugin`: en cuanto el catálogo incluye `sityos-dev`, un bump suyo haría fallar el tag de `ceo-system` ya existente → el elemento que cambia `release-tag.yml` debe fusionarse a `master` antes de, o en la misma fusión que, el primer bump de `sityos-dev` (dependencias en la Partición).
- El doctor no puede leer la caché de plugins de forma fiable: en `~/.claude/plugins/cache/` el plugin hermano está en un directorio con versión → ahí da `WARN no comprobable`, nunca `OK`. ⚠️ Verificar la estructura real de la caché antes de añadir más rutas de búsqueda.
- Normas del stack duplicadas: `global/rules/drupal-php.md` y `global/rules/typescript.md` solo existen en la máquina del dueño → el agente lleva un resumen breve y remite al `AGENTS.md` del repo; no copia las reglas.
- Drupal en Docker y worktrees: los contenedores Compose no se aíslan por worktree (fuera de alcance del periodo) → `dev-drupal` solo ejecuta `gate.commands`. Si un criterio necesita la instancia levantada, para con la condición de parada extra.
- Espejo Codex: `tools/sync-codex-agents.sh` solo procesa `.claude/agents/`; los agentes de plugin no tienen espejo → sin mitigar en este KR (KR1.8).
- Este PR no ejecuta `gate.commands`: solo cambia Markdown en `docs/architecture/` y el CI del PR lo valida.

### Alternativas descartadas
- Seguir con agentes locales por repo (plantilla reducida) → descartada porque el KR pide un plugin versionado; las copias locales ya se habían desfasado una vez (ver `docs/agents-battery.md`).
- Meter los agentes en `ceo-system` → descartada porque el KR exige versión propia y un repo sin Drupal cargaría agentes que no usa; además, cada cambio de normas de un stack forzaría un tag del plugin que lleva el guardarraíl.
- Un marketplace aparte para `sityos-dev` → descartada porque el KR lo sitúa en `sityos-agents`, y otro repo duplicaría CI, tags y credenciales.
- Fuente por plugin con su propio `ref` en el catálogo (`"source": {"source": "github", ..., "ref": "sityos-dev-vX"}`) → descartada porque el catálogo apuntaría a tags de sí mismo que se crean después de fusionar (huevo y gallina) y el `plugin validate` del PR no vería el contenido real.
- `metadata.version` como versión propia del catálogo, subida con cualquier cambio → descartada porque añade una tercera versión que subir en cada PR sin que ningún consumidor la lea; mantenerla igual a `ceo-system` no cambia nada de lo que ya funciona.
- Que `dev-drupal` cargue la skill `sityos-drupal` (`agents/sityos-drupal/SKILL.md`) → descartada porque esa skill vive en el perfil del dueño, no en el plugin (KR3.4 la migrará): el agente no funcionaría en otra máquina ni en CI.
- Doctor que lee `claude plugin list --json` para resolver otros plugins → descartada porque el doctor es de solo lectura sobre el repo, sin CLI ni red, y sus tests no podrían simularlo.

### Decisión
Plugin `sityos-dev` hermano de `ceo-system` en el mismo marketplace, solo con agentes `dev-<stack>` que precargan las skills de `ceo-system` y añaden las cuatro secciones de la plantilla. Versiones y tags por plugin (`<name>-vX.Y.Z`), con `metadata.version` = `ceo-system`. El doctor y dispatch aceptan `<plugin>:<agente>`. El patrón sirve tal cual para KR2.12 (`dev-java`, `dev-cpp`, `dev-python`, `dev-webservices`, `dev-apis`): un fichero en `plugins/sityos-dev/agents/` y un bump de `sityos-dev`, sin tocar el doctor, dispatch ni el CI. Las adaptaciones en repos consumidores (`enabledPlugins`, `ref`, `agents.dev`, borrar su `dev-*` local) son issues del proyecto Linear de cada repo, `blocked by` el elemento 6, y son las que miden el KR (un issue real de cada stack abre PR).

Preguntas para el dueño:
1. ¿Qué repos piloto usan `dev-drupal` y `dev-typescript` para medir el KR? El diseño no depende de la respuesta, pero hace falta para crear los issues de los consumidores.
2. ¿Confirmas que `metadata.version` sigue a `ceo-system`? La alternativa es una versión propia del catálogo, descartada arriba.

### Partición
1. **Crear el plugin sityos-dev con los agentes dev-drupal y dev-typescript** · 3 h
   - Ficheros: `plugins/sityos-dev/.claude-plugin/plugin.json` (nuevo), `plugins/sityos-dev/agents/dev-drupal.md` (nuevo), `plugins/sityos-dev/agents/dev-typescript.md` (nuevo), `.claude-plugin/marketplace.json`
   - Zona human_only: `plugins/*/.claude-plugin/**`, `.claude-plugin/**`
   - Blocked by: ninguno
2. **Generalizar check-release-version.sh a varios plugins del catálogo** · 2,5 h
   - Ficheros: `tools/check-release-version.sh`, `tools/tests/check-release-version.test.sh`
   - Blocked by: ninguno
3. **Etiquetar cada plugin por separado y validar sityos-dev en CI** · 2 h
   - Ficheros: `.github/workflows/release-tag.yml`, `.github/workflows/ci.yml`
   - Zona human_only: `.github/**`
   - Blocked by: 1, 2
4. **Resolver en el doctor agentes de otro plugin del marketplace** · 3 h
   - Ficheros: `plugins/ceo-system/scripts/ceo-doctor.sh`, `plugins/ceo-system/tests/ceo-doctor.test.sh`, `plugins/ceo-system/tests/fixtures/doctor/plugin-agent.yml` (nuevo), `plugins/ceo-system/commands/doctor.md`, `README.md`, `plugins/ceo-system/.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`
   - Zona human_only: `plugins/*/.claude-plugin/**`, `.claude-plugin/**`
   - Blocked by: 1
5. **Aceptar en dispatch agentes de otro plugin habilitado** · 1,5 h
   - Ficheros: `plugins/ceo-system/commands/dispatch.md`, `README.md`, `plugins/ceo-system/.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`
   - Zona human_only: `plugins/*/.claude-plugin/**`, `.claude-plugin/**`
   - Blocked by: 4
6. **Documentar cómo habilitar sityos-dev y enlazarlo en agents.dev** · 2 h
   - Ficheros: `README.md`, `docs/agents-battery.md`, `AGENTS.md`, `CLAUDE.md`
   - Blocked by: 3, 5
7. **Añadir la validación de sityos-dev a gate.commands** · 0,25 h
   - Ficheros: `.ceo/config.yml`
   - Zona human_only: `.ceo/**` (lo hace el dueño; issue en el equipo TOM)
   - Blocked by: 1
