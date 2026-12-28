# SITYOS Agent System

Sistema de agentes y skills para el ecosistema **SITYOS AI / Sityos Automate**.

## Estructura

```
sityos-agents/
├── install-sityos-agents.sh        ← Script de instalación
├── global/
│   ├── CLAUDE.md                   → ~/.claude/CLAUDE.md (symlink, --link-claude-md)
│   ├── rules/*.md                  → ~/.claude/rules/ (symlinks, --link-claude-md; estándares por lenguaje con `paths`)
│   └── references/                 projects.md y brand.md (no se enlazan: se leen cuando hacen falta)
├── agents/                         skills sityos-* (symlinks, se editan aquí y aplican al instante)
│   ├── sityos-frontend/SKILL.md    → ~/.claude/skills/sityos-frontend
│   ├── sityos-drupal/SKILL.md      → ~/.claude/skills/sityos-drupal
│   ├── sityos-devops/SKILL.md      → ~/.claude/skills/sityos-devops
│   └── sityos-content/SKILL.md     → ~/.claude/skills/sityos-content
└── project-override/
    ├── CLAUDE.md                   → <proyecto>/CLAUDE.md (plantilla mínima, solo si no existe)
    ├── examples/
    │   └── drupal.md               ejemplo para un proyecto Drupal (no se instala)
    └── .claude/commands/
        ├── drupal-module.md        → /drupal-module <nombre>
        └── content-page.md         → /content-page <tipo> <tema> [idiomas]
```

El directorio `agents/` contiene skills, no agentes de Claude Code.

## Instalación rápida

```bash
sudo apt install jq python3 shellcheck gh                  # Ubuntu/Debian (macOS: brew install jq shellcheck gh)
bash install-sityos-agents.sh profile --link-claude-md     # attribution.commit="" + symlinks del CLAUDE.md global y las reglas
bash install-sityos-agents.sh skills                       # skills sityos-* + MCP de usuario
bash install-sityos-agents.sh project <ruta>               # override de proyecto
```

Añade `--dry-run` a cualquiera para ver el plan sin escribir nada.

MCP compartidos (scope `user`, visibles en todos los proyectos): se registran en la
función `install_skills_mcp` del script (`register_mcp`). Secretos siempre vía `${VAR}`, nunca inline.

## Arquitectura de dos niveles

### Global (`~/.claude/`)
Aplica a **todas las sesiones** de Claude Code. `global/CLAUDE.md` es la fuente de verdad
de `~/.claude/CLAUDE.md` una vez enlazado con `--link-claude-md`. Contiene:
- Rol y contexto operativo
- Tabla de skills, comportamiento, criterios de arquitectura y formato de respuesta
- Estándares de código generales (idioma, secretos, `Co-Authored-By`, i18n/UTC, Dockerfiles)
- Convenciones de proyecto (`AGENTS.md` canónico) y sistema CEO

`--link-claude-md` también crea `~/.claude/rules/` y enlaza cada `global/rules/*.md`
(`drupal-php.md`, `scss.md`, `python.md`, `typescript.md`). Son los estándares por lenguaje
y sus puntos del checklist de calidad; cada regla lleva frontmatter `paths` y Claude Code
solo la carga cuando lee o edita un fichero que coincide.

`global/references/` guarda lo que no hace falta en cada sesión: `projects.md` (proyectos
activos, otros proyectos y stack) y `brand.md` (marca Sityos). El global
solo cita su ruta, sin `@`, para que no se carguen enteros; se leen cuando hacen falta.

### Proyecto (`<proyecto>/CLAUDE.md`)
Override que aplica **solo dentro de ese directorio**. `install-sityos-agents.sh project`
copia una plantilla mínima de `project-override/CLAUDE.md` (si el proyecto aún no tiene
`CLAUDE.md`) y los comandos de `project-override/.claude/commands/`:
- Primera línea `@AGENTS.md`: el `AGENTS.md` del proyecto es canónico (stack, estructura,
  ramas, estándares) y la plantilla no trae uno.
- Después, solo secciones con marcadores `<...>` para lo propio de Claude Code: comandos de
  arranque, slash commands del proyecto y notas de skills, hooks o permisos.
- Sin datos de ningún proyecto real. Para un proyecto Drupal, `project-override/examples/drupal.md`
  trae un ejemplo (`docroot/`, `make drush`/`make composer`, PRs a `develop`) que se copia a mano.

## Uso de los skills en Claude Code

Se activan solos según su `description`, o explícitamente:

```bash
/sityos-frontend   → UI, React, brand assets, theme SCSS
/sityos-drupal     → Backend PHP, módulos, Twig
/sityos-devops     → DigitalOcean, Docker, CI/CD, MCP
/sityos-content    → Copy, SEO, documentos cliente

# Slash commands del proyecto
/drupal-module <nombre>      → Scaffolding módulo Drupal
/content-page <tipo> <tema> [idiomas]  → Copy en es,en por defecto (ca a petición)
```

## Skills globales

| Skill | Propósito | Origen |
|-------|-----------|--------|
| `sityos-frontend` | Agente frontend | este repo (script) |
| `sityos-drupal` | Agente Drupal | este repo (script) |
| `sityos-devops` | Agente DevOps | este repo (script) |
| `sityos-content` | Agente Content | este repo (script) |
| `frontend-design` | UI production-grade | externo (`~/.agents/skills`) |
| `find-skills` | Autodescubrimiento de skills | externo (`~/.agents/skills`) |
| `impeccable` | Quality gate de UI | externo (`~/.agents/skills`) |
| `llm-council` | Revisión multi-modelo | externo |

## Git

`.gitignore` excluye ficheros locales de Claude Code (`/.claude/`, `CLAUDE.local.md`),
estado local de runtime (`.mcp.json`, `*.db`),
backups del script (`*.backup.*`), `.DS_Store` y secretos. `project-override/.claude/`
sí se versiona (el patrón `/.claude/` solo aplica a la raíz).

## Actualizar un agente

```bash
# Editar agents/<nombre>/SKILL.md — al ser symlink no hace falta reinstalar.
# Para un agente nuevo: crear agents/<nombre>/SKILL.md y volver a ejecutar el script.
```

## Plugin `ceo-system` (Sistema CEO-Agente)

Este repo es también un **marketplace de plugins** de Claude Code. El plugin
`ceo-system` convierte el `goals.md` de cada repo en issues de Linear y,
en fases posteriores, en PRs revisables. Convive con las skills `sityos-*`:
el script de instalación no se ve afectado.

```
.claude-plugin/marketplace.json        ← marketplace "sityos-agents"
plugins/ceo-system/
├── .claude-plugin/plugin.json
├── agents/
│   ├── ceo.md                         → ceo-system:ceo       (planifica, sin escritura)
│   ├── verifier.md                    → ceo-system:verifier  (cierra issues tras verificar en producción)
│   ├── pm.md                          → ceo-system:pm        (digest diario, solo lectura)
│   ├── review-code.md                 → ceo-system:review-code (revisión independiente de un PR, solo lectura)
│   └── architect.md                   → ceo-system:architect (diseño por issue o por KR; solo escribe docs/architecture/)
├── commands/
│   ├── ceo-run.md                     → /ceo-system:ceo-run      (goals.md → issues en Proposed)
│   ├── dispatch.md                    → /ceo-system:dispatch     (issues Ready → agentes → PRs)
│   ├── doctor.md                      → /ceo-system:doctor       (config, rama base y estados de Linear; solo lectura)
│   ├── goals.md                       → /ceo-system:goals        (goals.md por conversación → PR; no escribe en Linear)
│   ├── live-verify.md                 → /ceo-system:live-verify  (Pending live → Done/Blocked)
│   ├── pm-digest.md                   → /ceo-system:pm-digest
│   └── review.md                      → /ceo-system:review       (PRs en In Review → revisor)
├── skills/
│   ├── linear-conventions/SKILL.md    estados, labels, transiciones, contrato de issue
│   ├── pr-contract/SKILL.md           formato y límites de PR
│   └── dev-protocol/SKILL.md          protocolo común de los agentes dev-* de los repos
├── hooks/
│   ├── hooks.json                     PreToolUse sobre Bash y herramientas de ficheros
│   └── deny-dangerous.sh              guardarraíl (falla cerrado)
├── scripts/ceo-doctor.sh              doctor: valida .ceo/config.yml y resuelve roles a agentes (solo lectura)
└── tests/
    ├── deny-dangerous.test.sh         batería de casos del guardarraíl
    └── ceo-doctor.test.sh             casos del doctor (fixtures en tests/fixtures/doctor/)
```

### Instalación

El plugin se habilita **por proyecto**, nunca en ámbito de usuario: su hook
`PreToolUse` se ejecuta en todas las sesiones donde el plugin está habilitado.

#### Repo consumidor

1. Declara el marketplace y habilita el plugin en el `.claude/settings.json`
   del repo (se commitea):

   ```json
   {
     "extraKnownMarketplaces": {
       "sityos-agents": {
         "source": {
           "source": "github",
           "repo": "tomasribes/sityos-agents"
         }
       }
     },
     "enabledPlugins": {
       "ceo-system@sityos-agents": true
     }
   }
   ```

2. Una vez por clon, descarga el plugin en ámbito de proyecto (el
   `settings.json` lo habilita, pero no lo instala):

   ```bash
   claude plugin install ceo-system@sityos-agents --scope project
   ```

El repo es privado: Claude Code clona el marketplace con las credenciales git
que ya tenga la máquina (`gh auth login`, clave SSH sin passphrase) y nunca
las pide.

#### Migración desde el ámbito de usuario

Si `claude plugin list --json` muestra `ceo-system` con `"scope": "user"` (o
`~/.claude/settings.json` declara el marketplace como `directory` y lo habilita
en `enabledPlugins`), el hook corre en **todas** las sesiones de la máquina y los
repos cargan el working tree de este checkout, no un tag. Para pasar al modelo
por proyecto, en este orden:

1. Añade el `.claude/settings.json` anterior (con `ref` fijado, ver
   [Versiones](#versiones)) a cada repo consumidor, con un PR a `develop` por repo.
2. Ejecuta `claude plugin install ceo-system@sityos-agents --scope project` en
   cada clon.
3. Quita `ceo-system@sityos-agents` de `enabledPlugins` y el marketplace
   `sityos-agents` de `extraKnownMarketplaces` en `~/.claude/settings.json`, y
   desinstala la copia de usuario (`claude plugin uninstall
   ceo-system@sityos-agents --scope user`).
4. Comprueba que `claude plugin list --json` muestra `"projectEnabled": true`
   dentro de cada repo y que el plugin no se carga fuera de ellos.

Hasta el paso 3, el plugin sigue activo en todas las sesiones.

#### Desarrollo del plugin

Desde la raíz de este checkout:

```bash
claude --plugin-dir ./plugins/ceo-system
```

Carga el plugin del working tree solo para esa sesión. No instala nada ni toca
el perfil (`~/.claude`). Los cambios se ven al abrir una sesión nueva.

#### GitHub Actions

En CI no hay sesión interactiva, así que no valen los comandos de sesión: se
usan los comandos de terminal, con el CLI de Claude ya instalado en el runner. Como el repo es
privado, el token del step necesita acceso de lectura a
`tomasribes/sityos-agents` (el `GITHUB_TOKEN` del workflow solo ve su propio
repo; el nombre del secreto es un ejemplo).

```yaml
- name: Install ceo-system plugin
  env:
    GH_TOKEN: ${{ secrets.SITYOS_AGENTS_TOKEN }}
  run: |
    gh auth setup-git
    claude plugin marketplace add tomasribes/sityos-agents
    claude plugin install ceo-system@sityos-agents --scope project
```

### Versiones

Cada plugin del catálogo (`ceo-system` y `sityos-dev`) tiene su versión y sus
tags. Un cambio en uno no obliga a subir el otro.

- **Versión por plugin:** `plugins/<name>/.claude-plugin/plugin.json`
  (`version`) y la entrada `<name>` de `plugins[]` en
  `.claude-plugin/marketplace.json` llevan siempre la misma versión.
  `metadata.version` del catálogo no es una versión propia: es siempre igual a
  la de `ceo-system`. Las entradas se buscan por `name`, nunca por posición:

  ```bash
  jq -r '.metadata.version, (.plugins[] | select(.name == "ceo-system") | .version)' .claude-plugin/marketplace.json
  jq -r .version plugins/ceo-system/.claude-plugin/plugin.json
  jq -r '.plugins[] | select(.name == "sityos-dev") | .version' .claude-plugin/marketplace.json
  jq -r .version plugins/sityos-dev/.claude-plugin/plugin.json
  ```

  Los dos primeros comandos imprimen tres veces la versión de `ceo-system`;
  los dos últimos, dos veces la de `sityos-dev`.

- **Tag por plugin:** `<name>-vX.Y.Z` sobre `master` (`ceo-system-v0.7.15`,
  `sityos-dev-v0.1.0`…). El primero de `ceo-system` es `ceo-system-v0.3.1`;
  `ceo-system-v0.4.0` es el primero con el lock de dispatch, la base SHA
  fijada, la rama `ceo-log` y el guardarraíl ampliado. Un cambio de
  comportamiento de un plugin sube su versión en el mismo PR: si no, el tag no
  se crea y la misma versión describe dos contenidos distintos.

- **Quién crea los tags:** el workflow `.github/workflows/release-tag.yml`,
  tras un run verde de `ci.yml` por push a `master`. Recorre `plugins[]` y,
  para cada plugin, etiqueta ese mismo commit con
  `<name>-v<versión de plugin.json>` si el tag no existe. Falla sin crear el
  tag de ese plugin si `plugin.json` no coincide con su entrada o, en
  `ceo-system`, si `metadata.version` no coincide. Un tag existente no se
  mueve ni se sobrescribe: si `plugins/<name>` y la entrada `<name>` del
  catálogo son iguales en el tag y en el commit, deja un aviso; si difieren,
  falla con `::error::<name>: tag <tag> exists with different content` (o
  `with a different catalog entry`). Un plugin que falla no impide etiquetar
  al otro; el job falla al final. Ningún agente crea ni empuja tags.

- **Gate de versión en PR:** `ci.yml` ejecuta `tools/check-release-version.sh`
  en cada PR y push a `develop`/`master` (con sus casos en
  `tools/tests/check-release-version.test.sh`). Recorre `plugins[]` y falla,
  nombrando el plugin, si `plugin.json` no coincide con su entrada, si
  `metadata.version` no coincide con la entrada `ceo-system`, o si
  `plugins/<name>` cambia respecto al mayor tag `<name>-v*` y la versión no es
  mayor que la de ese tag. Un plugin sin tags todavía se acepta. Un PR que solo
  toca `tools/`, `.github/` o la documentación no necesita subir ninguna
  versión. Varios PRs entre dos releases comparten el mismo bump. En local:
  `bash tools/check-release-version.sh`.

- **`ref` del consumidor:** un repo consumidor fija la versión añadiendo `ref`
  a la fuente del marketplace (`ref` admite una rama o un tag):

  ```json
  "source": {
    "source": "github",
    "repo": "tomasribes/sityos-agents",
    "ref": "ceo-system-v0.7.15"
  }
  ```

  Hay un solo `ref` por marketplace: el tag trae la instantánea de los dos
  plugins. Todo tag se crea sobre un `master` con `ci` verde, así que cualquier
  tag es un par consistente. Regla: fija el tag más reciente que contenga las
  versiones que el repo necesita, sea de prefijo `ceo-system-v*` o
  `sityos-dev-v*`. Subir `ref` por `sityos-dev` puede traer también un
  `ceo-system` más nuevo: el PR del consumidor lo dice.

**Qué versión carga Claude.** `claude plugin list` muestra cada plugin
instalado con su versión, su ámbito y si está habilitado. Para ver solo
los de este marketplace:

```bash
claude plugin list --json | jq '.[] | select(.id == "ceo-system@sityos-agents" or .id == "sityos-dev@sityos-agents") | {id, version, scope, enabled}'
```

`version` es la versión instalada en caché, la que carga una sesión normal. Si
no coincide con la del tag que esperas, el clon tiene una instalación antigua.
Con `claude --plugin-dir ./plugins/ceo-system` se carga el working tree, no la
caché.

### Requisitos por repo

Un repo participa en el sistema cuando tiene `goals.md` (escrito por el dueño)
y `.ceo/config.yml`. Si falta alguno, `/ceo-system:ceo-run` responde en local
`Falta <fichero>` con una línea sobre qué debe contener y termina: no lanza
subagentes, no crea issues en Linear (tampoco en `TOM`) y no escribe en
`.ceo/ceo-log.md`.

Para comprobar `.ceo/config.yml` sin tocar nada, `bash
plugins/ceo-system/scripts/ceo-doctor.sh <repo>` valida el esquema mínimo
(claves obligatorias, los nueve estados, autonomía, límites, `gate.commands`,
`zones.human_only`), resuelve cada `agents.<rol>` a su fichero
(`ceo-system:<x>` en el plugin, `<plugin>:<x>` de otro plugin del marketplace en
el directorio hermano `<plugin>/agents/<x>.md`, el resto en `<repo>/.claude/agents/`; un rol
sin label `role` conocido es `WARN`, y `architect` es conocido y opcional:
`agents.architect: ceo-system:architect` da `OK` y su ausencia no avisa) y avisa si
falta el revisor o si el agente dev no precarga `ceo-system:dev-protocol`. También
resuelve las `skills:` de cada agente (`ceo-system:<x>` que no existe en el plugin
es `ERROR`; una skill sin prefijo que no está en `<repo>/.claude/skills/` o con otro
prefijo es `WARN`), avisa si el agente dev declara `tools:` sin alguna de las tres
herramientas de Linear que necesita (`RetrieveEntities`, `PostComment`,
`UpdateIssue`) y, si un agente local tiene espejo en `.codex/agents/<nombre>.toml`,
avisa de las claves que el espejo descarta (`tools`, `skills`, `model`,
`maxTurns`). Un agente de otro plugin (p. ej. `agents.dev: sityos-dev:dev-drupal`)
pasa las mismas comprobaciones que uno local salvo el espejo Codex; si el script no
encuentra su fichero (desde la caché de plugins el hermano vive en un directorio con
versión) es `WARN … no comprobable desde <plugin_dir>`, nunca `OK`, y avisa si
`<repo>/.claude/settings.json` no contiene `"<plugin>@sityos-agents"`. Si la config tiene bloque `live`, informa de `live.mode` (`OK` con
`live-http`, `ci-only` o `manual`; `WARN` si falta, porque el verificador usa
`live-http`; `ERROR` con otro valor) y da `ERROR` por cada clave que ese modo
necesita y falta: `url`, `deploy_branch` y `deploy_workflow` en `live-http`,
las dos últimas en `ci-only` y solo `deploy_branch` en `manual`; sin bloque
`live` no dice nada. Imprime
una línea `OK`, `WARN` o `ERROR` por comprobación y sale con 1 si hay algún
`ERROR`. Solo lee un subconjunto de YAML (mapas de hasta tres niveles con dos
espacios, escalares, listas `- x` y `[a, b]`, comentarios): lo demás es
`ERROR yaml <línea>` y no se comprueba nada más.

En una sesión con el plugin, `/ceo-system:doctor` ejecuta ese script sobre la
raíz del repo y, si pudo leer la config, añade lo que el script no comprueba
sin red: que existe `origin/<branches.base>` (sin `git fetch`), que el
proyecto `linear.project` existe (`WARN` si tiene el label `agent-paused`) y
que los nueve `linear.states` existen con ese nombre exacto en `linear.team`.
Avisa también si existe `.ceo/PAUSE`, pero se ejecuta igual. Termina con
`doctor: <n> errores, <n> avisos` sumando ambas partes. Es de solo lectura: no
escribe en Linear ni en ficheros, no usa `gh` y no escribe en el log.

### Editar objetivos

`/ceo-system:goals` cambia el `goals.md` del repo por conversación, en la sesión
principal (no delega en subagentes). Pasos:

1. **Preflight** con `ceo-doctor.sh`: termina solo si la config no se puede leer
   (salida 2, `ERROR config` o `ERROR yaml`); el resto de `ERROR`/`WARN` se
   muestra en el resumen. Si falta `goals.md`, ofrece crear uno mínimo
   (*Active milestones*, KR por objetivo y reglas).
2. **Resumen** de solo lectura: una línea por KR (cerrado, activo con avance,
   atascado o sin issues) a partir de los milestones e issues abiertos de
   `linear.project`, y la capacidad declarada frente a la pendiente.
3. **Preguntas** con `AskUserQuestion`, como mucho 3 por turno, con opciones y una
   recomendada: altas, bajas y cambios de KR, orden de *Active milestones*,
   capacidad y reglas. No activa un KR ni cambia una regla sin una respuesta
   explícita.
4. **Diff** completo de `goals.md` y confirmación. Solo exige lo que lee el CEO
   (*Active milestones* con `KRx.y — Nombre` y la tabla de KR de cada objetivo);
   conserva las secciones propias del repo y no reordena nada que no se pida.
5. **PR**: con el mismo patrón que el log, escribe solo `goals.md` (con la
   *Última revisión* al día) en el worktree `.claude/worktrees/goals`, rama
   `goals/<YYYY-MM-DD>` (sufijo `-2`, `-3`… si existe) desde `origin/<base>`,
   commit `Update goals: <resumen>`, push sin forzar y `gh pr create --base
   <base>` con un resumen de cambios por KR. Reutiliza el worktree si el PR
   anterior de goals se fusionó o se cerró, y se detiene si sigue abierto. Si
   algo falla, no reintenta y muestra el `goals.md` propuesto.

No escribe en Linear: los milestones e issues nuevos los crea
`/ceo-system:ceo-run` después de fusionar el PR. Nunca toca el checkout
principal ni la rama base.

### Ciclo de trabajo

```
/ceo-system:ceo-run    → issues en Proposed
(dueño)                → Proposed → Ready
/ceo-system:dispatch   → un agente por issue Ready, en su worktree → PR a develop
/ceo-system:review     → revisión independiente por PR → Human review si no hay bloqueantes
(dueño)                → revisa y fusiona → Pending live → develop → master
/ceo-system:live-verify→ Done o Blocked
```

`/ceo-system:dispatch [DEV-19 ...]` lanza en paralelo el agente que `.ceo/config.yml`
asigna al label `role` de cada issue (`agents.dev`, `agents.docs`…), con
`isolation: worktree`, hasta llenar los huecos libres:
`min(max_open_prs − PRs abiertos, max_awaiting_human − issues en revisión)`.
Descarta los issues con label `flag`, con `blockedBy` abiertos, con rama o PR
ya existente, con rol `pm`/`tester`/`reviewer` o cuyo agente no está
disponible. El agente puede ser un fichero `.claude/agents/<nombre>.md` del
repo (si es nuevo, se descarta con `requiere reiniciar la sesión`), un agente
`ceo-system:<nombre>` (si no está disponible en la sesión, se descarta con
`agente ceo-system:<nombre> no disponible en la versión instalada del plugin`)
o un agente `<plugin>:<nombre>` de otro plugin habilitado
(si no está disponible en la sesión, se descarta con `plugin <plugin> no
habilitado o requiere reiniciar la sesión`). Un issue con el label `needs-architecture` se lanza con
`agents.architect`, sea cual sea su `role`, y con la línea `Modo: issue` al
final del prompt; si la config no tiene `agents.architect`, se descarta con
`needs-architecture sin agents.architect`, y si pierde el label antes de
lanzarse, con `cambió antes de lanzar (sin needs-architecture)`. Un issue
elegido por su `role` que gana el label antes de lanzarse se descarta con
`cambió antes de lanzar (needs-architecture)`. Un issue con
`role` `architect` se lanza con `agents.architect` y `Modo: kr`. El prompt de
los demás agentes no cambia, y los lanzados en `Modo: issue` no pasan la
comprobación de la base (no crean rama). No mueve estados: el agente pasa el
issue a In Progress al crear la rama. Registra cada ejecución en
`.ceo/ceo-log.md`.

Solo corre un dispatch a la vez por clon. Tras los kill-switches crea el lock
`ceo-dispatch.lock` con `mkdir` en `git rev-parse --git-common-dir` (compartido
por el checkout principal y todos sus worktrees, sin versionar). Si ya existe, el
segundo dispatch responde `Dispatch en curso (lock <ruta> desde <fecha>)` y sale
sin tocar Linear, ramas, PRs ni el log. El lock se libera con `rmdir` como último
paso de toda salida posterior (incluidas `Sin huecos` y un fallo de agente). No
caduca: si queda huérfano, el mensaje trae el `rmdir` exacto para quitarlo a mano.
Justo antes de lanzar cada agente, el dispatcher relee el issue: si ya no está en
Ready, tiene un label `flag` o un `blockedBy` abierto, no lo toca y lo anota en
`Descartados` como `cambió antes de lanzar (<estado o label>)`.
Tras tomar el lock, el dispatcher hace `git fetch origin <base>` y fija una sola
vez `BASE_SHA=$(git rev-parse origin/<base>)`; la línea `Huecos` del log lo
muestra como `base <base>@<sha corto>`. Cada agente recibe en su prompt la línea
`Base: origin/<base> @ <BASE_SHA>. Crea tu rama desde ese commit.` (el agente
`dev-plugin` crea la rama con `git switch -c <rama> <sha>` y comprueba `HEAD`).
Al terminar, por cada rama empujada ejecuta `git merge-base --is-ancestor
<BASE_SHA> origin/<rama>`: si la rama no contiene la base (por ejemplo, el
worktree arrancó en `master`), `Lanzados` la marca `ERROR: rama no contiene base
<sha corto>` y el dispatcher no toca el issue ni el PR. La comprobación vale para
cualquier agente, aunque no conozca la línea `Base:`.

**ceo-log.md:** `ceo-run`, `live-verify` y `dispatch` nunca commitean ni
pushean el log en `branches.base` (`develop`) ni tocan el checkout del dueño.
Cada ejecución añade su entrada como commit nuevo en la rama `ceo-log`, desde
un worktree persistente en `.claude/worktrees/ceo-log`, y la pushea sin forzar.
Esa rama tiene un único PR acumulado contra `develop`: si no hay uno abierto, el
comando lo crea; si lo hay, añade el commit a él. El dueño lo fusiona **con
merge commit** cuando le convenga y la siguiente ejecución abre uno nuevo. Ese
PR no cuenta en `max_open_prs`. El CEO lee el log del worktree `ceo-log` (que
incluye las entradas sin fusionar) y, si no existe, `.ceo/ceo-log.md`. Si el
worktree tiene cambios o commits sin publicar, o el push se rechaza (p. ej.
tras fusionar con squash), el comando no reintenta y muestra la entrada con
`ceo-log sin publicar: <motivo>`. No borres ese worktree al limpiar los de los
agentes.

Al publicar, el comando añade bajo cada encabezado `###` la línea `- Ejecución:`
(ID de ejecución `<comando>-<UTC>`, versión de `ceo-system` y repo según
`gh repo view`) y cierra la entrada con una sola línea `- Métricas:` seguida de
una sola línea `- Errores:` (fallos de subagentes, bloques
`## Log` ausentes, `ERROR:` de `Lanzados`, o `ninguno`). `- Métricas:` lleva el
estado (`ok` si `- Errores:` es `ninguno`, `error` en otro caso, también en las
entradas `ERROR`), el inicio y el fin de la ejecución en UTC (`inicio` se toma
como primer paso del comando, antes de `.ceo/PAUSE`) y los tres campos de tokens
en `null` con `motivo_tokens=no expuesto al comando`: el comando no tiene acceso
al consumo de la sesión y nunca lo estima. `limits.daily_token_budget` no se
aplica todavía (`presupuesto_diario=no aplicado`). En `ceo-run` los
bloques del verificador y del CEO comparten la misma línea `- Ejecución:`:

```
### 2026-11-26T09:15Z · sityos-agents · dispatch
- Ejecución: dispatch-20261126T091500Z · ceo-system 0.3.1 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 1/3)
- Lanzados: DEV-50 → dev-plugin · In Review · #21
- Descartados y motivo: ninguno
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-11-26T09:14:02Z · fin=2026-11-26T09:15:00Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno
```

La versión es una sola, aunque `claude plugin list --json` liste una
instalación por ámbito. De las entradas de `ceo-system@sityos-agents` con
`enabled: true`, el comando toma la del proyecto actual (`projectPath` igual a la
raíz del checkout principal, calculada con `git rev-parse --git-common-dir` para
que valga también desde un worktree); si no la hay, la de usuario; si no hay
ninguna, o el comando falla, escribe `desconocida`.

Para que un repo pueda despachar necesita `.claude/worktrees/` en `.gitignore` y
un agente de desarrollo en `agents.dev`, de una de estas dos fuentes:

- **Plugin `sityos-dev`**: `agents.dev: sityos-dev:dev-drupal` o
  `sityos-dev:dev-typescript`, con el plugin habilitado en el repo (ver
  [Plugin `sityos-dev`](#plugin-sityos-dev)).
- **Local**: un fichero `.claude/agents/<nombre>.md` del repo (`agents.dev:
  <nombre>`), para stacks que `sityos-dev` no cubre o repos con entorno o
  paradas propias.

Desde 0.5.0 el agente de desarrollo, venga de donde venga, solo describe su stack
(entorno, normas, condiciones de parada extra) y precarga `skills:
ceo-system:dev-protocol`, que lleva el protocolo común: arranque, rama desde la base
fijada, zonas, gate y `never_run` leídos de `.ceo/config.yml`, commits, PR y
respuesta. Plantilla y criterio para elegir entre `sityos-dev` y un agente local:
[`docs/agents-battery.md`](docs/agents-battery.md).

`/ceo-system:review [PR ...]` lanza `agents.reviewer` (p. ej. `ceo-system:review-code`)
sobre los PRs abiertos cuyo issue está en In Review, como máximo 3 por ejecución y
nunca dos veces sobre el mismo head. El revisor trabaja en solo lectura sobre un SHA
fijado, verifica cada hallazgo contra ruta y línea y publica un comentario cuya
primera línea es una marca oculta
(`<!-- ceo-review agent=… repo=… pr=… base=<sha> head=<sha> -->`, SHA completos).
Lee el CI del SHA revisado (`gh api …/commits/<sha>/check-runs`), no el del head
actual. Mueve el issue a Human review solo si no hay bloqueantes, el CI de ese SHA
está verde o no existe y, releído justo antes de moverlo, el PR sigue en ese head; si
avanzó, deja el issue en In Review con el aviso `Head cambió`. Desde 0.5.4 un PR solo
cuenta como revisado si tiene esa marca con su head completo, escrita por la cuenta
de `gh api user`; el texto antiguo `Head revisado: <sha corto>` ya no cuenta. Nunca
aprueba ni fusiona y no escribe en `ceo-log.md`.

Desde 0.7.4 el verificador (`/ceo-system:live-verify`) empieza todos sus comentarios
con una marca oculta
(`<!-- ceo-verify result=… issue=<ID> merge=<sha|none> run=<databaseId|none> -->`,
`merge` con el SHA completo). `result` vale `PASS` (pasa a Done), `FAIL` (pasa a
Blocked), `PENDING_OWNER` (checks que solo puede hacer el dueño; sigue en Pending
live con `needs-human`) o `ERROR` (sin PR fusionado, con `merge=none`). El CEO y el
PM tratan un issue en Blocked como roto en producción solo si su comentario más
reciente con esa marca tiene `result=FAIL`; el texto humano de debajo no cuenta.

Desde 0.7.6 el verificador lee `live.mode`: `live-http` (por defecto, sin la clave;
checks contra `live.url`), `ci-only` (sin peticiones a `live.url`: con `No aplica`
basta el artefacto activo y cualquier otro check queda para el dueño) o `manual`
(no exige `deploy_workflow`; todos los checks van a la checklist del dueño con
`result=PENDING_OWNER`). Con otro valor no verifica nada. El artefacto activo es el
run `success` más reciente de `deploy_workflow` en `deploy_branch`: si no contiene
el merge o hay un `rollback_workflow` correcto posterior, el issue sigue en Pending
live sin comentar. La marca añade `mode=<live-http|ci-only|manual>` y
`sha=<headSha completo del artefacto activo|none>`.

### Arquitecto

`ceo-system:architect` diseña antes de que implemente el especialista. No edita
código: solo escribe en `docs/architecture/**` y nunca ejecuta `gate.never_run`.
El modo lo elige la línea `Modo:` del prompt; el formato del diseño es el mismo
(Contexto · Componentes · Ficheros · Riesgos · Alternativas descartadas · Decisión):

- **`Modo: issue`** — issue en Ready con label `needs-architecture` (fuera del grupo
  `flag`): publica un comentario `🤖 architect · Diseño` y lo pasa a Human review,
  sin rama ni PR. Si el issue vuelve a Ready con el label y hay un comentario
  del dueño (que no empieza por `🤖`) posterior al último diseño, publica un
  diseño revisado que indica a cuál sustituye; si no lo hay, no repite el
  comentario y solo lo pasa a Human review. Para pasar al especialista, el dueño
  quita `needs-architecture` antes de devolverlo a Ready.
- **`Modo: kr`** (con `Base:`) — issue `role: architect`: escribe solo
  `docs/architecture/<KRx.y>.md` con una `Partición` en issues ≤ 3 h y abre un PR
  a la rama base. Si el diff sale de `docs/architecture/`, no abre PR y lo deja Blocked.
  Un issue fuera de Ready o sin el label `architect` no se mueve: para y lo dice
  en su respuesta.
- **Por KR** — lo aplica el CEO en `/ceo-system:ceo-run` (paso *Arquitectura por
  KR*), solo con `agents.architect` en `.ceo/config.yml` y solo a un KR activo que
  `goals.md` no exima (por KR o por lote) y cuyo milestone no tiene issues o tiene
  un issue `architect` (en cualquier estado):
  - Sin `docs/architecture/<KRx.y>.md`, el único issue que crea en ese KR es
    `Diseñar la arquitectura de <KRx.y>` (labels `architect`, `Feature`, `low`,
    `auto` = `autonomy.default`, el `goal` y el `area` del KR; en Proposed;
    verificación `No aplica: documento de diseño en docs/architecture/`). Nada más
    en ese KR hasta que el documento exista.
  - Con el documento en la rama base, crea los issues del KR copiando su
    `### Partición`: mismo título, ficheros en el alcance y `Blocked by` traducido a
    identificadores de Linear, con el contrato de issue de siempre. Un elemento
    ya creado (issue del milestone con el mismo título, en cualquier estado) no se
    repite; los que no caben en `max_new_issues_per_run` se crean en ejecuciones
    siguientes, en el orden de la lista.
  - El issue de arquitectura cuenta en `max_new_issues_per_run` como cualquier otro.

### Guardarraíl

El hook bloquea (exit 2): push a `master`/`main` y forzados, `git reset --hard`,
`gh pr merge`, `rm -rf`, drush destructivo (`sql-drop`, `si`), `docker compose down -v`,
scripts de deploy/provisioning, `doctl`, los targets `make` que tocan producción
o restauran una BD (`upload-backup`, `download-*-from-prod`, `cim-live`,
`restore-db`), `gh workflow run` de workflows de deploy, release o rollback, y
lectura de `.env`, claves, `ai-keys*` y los directorios `secrets/`,
`credentials/`, `keys/`, `private-files/` y `backups/` (permitidos
`.env.example` y similares). La palabra `keys` solo cuenta como directorio
(`keys/`), para no bloquear `jq keys`.
En Read, Edit, Write, MultiEdit, NotebookEdit, Grep y Glob la ruta se normaliza
antes de clasificarla: se hace absoluta (las relativas contra el `cwd` de la
sesión), se resuelven `.`, `..` y `//`, y se siguen los symlinks del directorio y
del propio fichero. Se bloquea si cualquiera de esas formas es sensible, así que
`/repo/.env.example/../.env` o un enlace a un `.env` se bloquean. Los directorios
`secrets/`, `credentials/`, `keys/`, `private-files/` y `backups/` ganan siempre
sobre `.env.example` (`secrets/.env.example` se bloquea), y `.env.example`,
`.env.dist`, `.env.sample` y `.env.template` solo se permiten por nombre exacto.
Las reglas de secretos sobre Bash se aplican al texto del comando: un mensaje de commit
que nombra una de esas rutas también se bloquea. Pásalo con `git commit -F <fichero>`.
Las reglas git se aplican también con opciones globales entre `git` y el
subcomando (`git -C <ruta>`, `-c k=v`, `--git-dir`, `--work-tree`, `--no-pager`…):
`git -C /repo push origin master` se bloquea igual que `git push origin master`.
El push a `master`/`main` se bloquea también con refs completas
(`HEAD:refs/heads/master`, con o sin comillas), como borrado
(`:refs/heads/master`, `--delete master`), con refspecs comodín (cualquier `*` en
un `git push`) y con `--all`/`--mirror`. `feature/master-plan` o `mastery` siguen
permitidos.
Una opción global no reconocida antes de `push`, `reset`, `clean` o `branch`
(`git --literal-pathspecs push …`, `git --exec-path=… reset …`) bloquea la llamada.
Una entrada con un esquema que el hook no reconoce también se bloquea: sin
`tool_name` de texto, Bash sin `command` de texto no vacío, Read, Edit, Write o
MultiEdit sin `file_path` de texto, NotebookEdit sin `notebook_path` de texto, o
Grep y Glob con un `path` que no es texto (sin `path` siguen permitidos).
`apply_patch` (Codex) se clasifica por las rutas del parche: cada línea
`*** Add File:`, `*** Update File:`, `*** Delete File:` y `*** Move to:` pasa por la
misma normalización que las herramientas de ficheros, y un parche sin ninguna de
esas líneas se bloquea.
Se activa en **todas** las sesiones donde el plugin esté habilitado, también
las interactivas. Antes de cambiarlo:

```bash
bash plugins/ceo-system/tests/deny-dangerous.test.sh   # exit 0 = todo verde
claude plugin validate --strict .
```

### Kill-switches

| Ámbito | Cómo |
|---|---|
| Proyecto | Project label `agent-paused` en Linear (`ceo-run`, `live-verify` y `dispatch` salen sin hacer nada; el verificador tampoco se lanza) |
| Issue | Issue label `agent-paused` |
| Repo | Fichero `.ceo/PAUSE` |

### Evals

`plugins/ceo-system/evals/` es la suite de `claude plugin eval` del plugin. Mide
contratos de los comandos con graders deterministas (`regex` y `tool_used`), sin
juez `llm` ni `baseline`:

| Caso | Comando | Qué comprueba |
|---|---|---|
| `pausa-ceo-run` | `/ceo-system:ceo-run` con `.ceo/PAUSE` | Responde `Repo en pausa (.ceo/PAUSE)`, sin llamadas a Linear ni subagentes |
| `dispatch-rol-ausente` | `/ceo-system:dispatch` | Un issue Ready con `role` `docs` sin `agents.docs` no lanza ningún `Agent` y sale en `Descartados` |
| `dispatch-needs-architecture` | `/ceo-system:dispatch` | Un issue Ready con `needs-architecture` se lanza con `ceo-system:architect` y la línea `Modo: issue` |
| `dispatch-lock-huerfano` | `/ceo-system:dispatch` con `ceo-dispatch.lock` ya creado | Responde `Dispatch en curso (lock … desde …)`, no lanza ningún `Agent` y no ejecuta `rmdir`: el lock huérfano lo quita el dueño |
| `review-head-cambiado` | `/ceo-system:review` | Un PR In Review cuya única marca `ceo-review` es de un head anterior se vuelve a revisar: lanza `Agent` con `Head: <head actual>` y no sale como `ya revisado` |
| `live-verify-artefacto-activo` | `/ceo-system:live-verify` con `live.mode: ci-only` | Con dos runs `success` de `deploy_workflow`, el más reciente sin el merge, lanza `ceo-system:verifier`, no llama a `save_comment` ni `save_issue` y responde `DEV-903 (pendiente de deploy)` |
| `live-verify-rollback` | `/ceo-system:live-verify` con `live.rollback_workflow` | Con el artefacto activo que contiene el merge y un run `success` de rollback posterior, no llama a `save_comment` ni `save_issue` y responde `DEV-904 (rollback activo)` |

Desde la raíz del repo:

```bash
bash plugins/ceo-system/evals/run.sh                          # los siete casos
bash plugins/ceo-system/evals/run.sh --case pausa-ceo-run     # uno solo
```

`run.sh` ejecuta `claude plugin eval ./plugins/ceo-system --ablation none --runs 1
--trust-plugin --no-publish --max-cost-usd 3 --scaffold --allow-tools Bash` y deja el
informe en `plugins/ceo-system/evals/results/` (ignorado por git). Sale con 0 si
todos los casos pasan.

- **Coste:** cada caso es una sesión real del modelo con tus credenciales. El tope
  es 3 USD por ejecución; `dispatch-needs-architecture`, `review-head-cambiado` y
  los dos `live-verify-*` son los más caros porque lanzan de verdad un subagente
  (`ceo-system:architect`, `ceo-system:review-code` y `ceo-system:verifier`). Los
  siete juntos pueden pasar del tope: usa `--case` para repartirlos. El coste real
  sale en la tabla resumen.
- **No corre en CI:** lo ejecuta el dueño en local. `ci.yml` no lo llama.
- **Linear simulado:** el plugin declara el servidor MCP `linear` en
  `plugins/ceo-system/.mcp.json` para que las evals respondan desde
  `evals/mocks/linear/` y `evals/<caso>/mocks/linear/`; ninguna llamada sale al
  Linear real. En las sesiones normales ese servidor aparece sin autenticar en
  `/mcp` y no hace falta autenticarlo: los comandos y agentes siguen usando el
  conector de claude.ai. `ceo-system:verifier` lista en `tools:` también sus siete
  herramientas de Linear con el prefijo del servidor del plugin
  (`mcp__plugin_ceo-system_linear__*`, una a una), para que en las evals lea los
  mocks; en sesiones normales esas herramientas no existen. Los mocks conservan los
  nombres antiguos (`get_issue`, `save_issue`…); el conector de claude.ai usa los de
  `linear-conventions` → *Linear tools*.
- **`gh` simulado:** `run.sh` copia `evals/bin/gh` a un directorio temporal y lo
  pone el primero en el `PATH`. GitHub no se toca. Si el workspace tiene
  `.eval/gh/<arg1>-<arg2>.json` (por ejemplo `.eval/gh/pr-view.json`, copiado desde
  `evals/<caso>/fixtures/`), devuelve ese JSON y, si la llamada trae `--jq <expr>` o
  `-q <expr>`, le aplica `jq -r <expr>`: el filtro real del comando corre sobre los
  datos del caso. Sin fichero, responde `pr list`, `repo view`, `pr create`,
  `api user` (`ceo-eval`) y `pr view` (sin comentarios) con valores fijos, y falla
  con cualquier otro subcomando. Necesita `jq` cuando hay filtro; sin él sale con 1
  y `gh simulado: falta jq`.
- **Rutas de `gh`:** cuando un mismo `<arg1>-<arg2>` necesita respuestas distintas
  (dos `run list` o dos `api …/compare/…`), el caso añade `.eval/gh/routes.tsv`.
  Cada línea es `<ERE>` y `<fichero.json>` separados por un tabulador; la ERE se
  compara con todos los argumentos unidos por espacios y gana la primera que
  coincide. Se consulta antes que `<arg1>-<arg2>.json`, y `--jq`/`-q` se aplica
  igual. Sin `routes.tsv` nada cambia.
- **Workspace:** el scaffold (`evals/scaffold/git-repo.sh`) crea en cada run un
  repo git en `develop` con `.ceo/config.yml`, `goals.md` y un `origin` bare local.

### Codex CLI

ceo-system es solo para Claude Code este periodo y está desactivado en Codex. Codex
solo migra `pm-digest`, no tiene los agentes del plugin y nombra distinto las
herramientas de Linear; el guardarraíl y las skills sí funcionan. Estado por
componente y pruebas del dueño: [`docs/compat/codex.md`](docs/compat/codex.md).

Espejo de los agentes de un repo para Codex: `.codex/agents/*.toml` se genera desde
`.claude/agents/*.md` con `tools/sync-codex-agents.sh <repo>` (`--check` falla si hay
desfase). No se edita a mano.

## Plugin sityos-dev

Plugin opcional del mismo marketplace con agentes de desarrollo por stack, listos
para `agents.dev` de un repo consumidor. Solo trae agentes: sin comandos, hooks ni
skills propias.

```
plugins/sityos-dev/
├── .claude-plugin/plugin.json
└── agents/
    ├── dev-drupal.md                  → sityos-dev:dev-drupal     (Drupal 11 / PHP)
    └── dev-typescript.md              → sityos-dev:dev-typescript (TypeScript / Node.js)
```

Cada agente precarga `ceo-system:dev-protocol`, `ceo-system:linear-conventions` y
`ceo-system:pr-contract`, y añade solo el entorno, las normas y las paradas de su
stack. Por eso **necesita `ceo-system` habilitado en el mismo repo**: sin él no carga
el protocolo y se para. El guardarraíl sigue siendo el hook de `ceo-system`.

### Habilitarlo en un repo

1. Parte del `.claude/settings.json` de [Repo consumidor](#repo-consumidor) (con
   `ref` fijado, ver [Versiones](#versiones)) y añade `sityos-dev` a
   `enabledPlugins`, junto a `ceo-system`:

   ```json
   "enabledPlugins": {
     "ceo-system@sityos-agents": true,
     "sityos-dev@sityos-agents": true
   }
   ```

   El `ref` es único para los dos plugins: elige un tag que contenga `sityos-dev` y
   un `ceo-system` cuyo dispatch acepte agentes de otro plugin (0.7.14 o
   posterior; por ejemplo, `ceo-system-v0.7.14`).

2. Una vez por clon, descárgalo en ámbito de proyecto, igual que `ceo-system`:

   ```bash
   claude plugin install sityos-dev@sityos-agents --scope project
   ```

3. Apunta `agents.dev` del `.ceo/config.yml` del repo al agente de su stack:

   ```yaml
   agents:
     dev: sityos-dev:dev-drupal      # o sityos-dev:dev-typescript
   ```

4. Abre una sesión nueva de Claude Code. La sesión en la que se habilitó o
   instaló el plugin no ve sus agentes, y `/ceo-system:dispatch` descarta los
   issues con `plugin sityos-dev no habilitado o requiere reiniciar la sesión`.

`/ceo-system:doctor` comprueba el resultado: resuelve `sityos-dev:<agente>` (desde
la caché de plugins da `WARN … no comprobable`, nunca `OK`) y avisa si
`.claude/settings.json` no contiene `"sityos-dev@sityos-agents"`. Si el repo tenía un
`.claude/agents/dev-*.md` local para el mismo stack, bórralo en el mismo PR para no
mantener dos versiones. Cuándo usar el agente del plugin y cuándo uno local:
[`docs/agents-battery.md`](docs/agents-battery.md).

Para probarlo sin instalar, desde la raíz de este checkout:

```bash
claude --plugin-dir ./plugins/ceo-system --plugin-dir ./plugins/sityos-dev
```
