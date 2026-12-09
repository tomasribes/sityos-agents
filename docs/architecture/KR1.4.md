# KR1.4 — Instalador con preflight

Issue: DEV-135 · Fecha: 2026-12-09 (UTC) · Base: `origin/develop @ f8bc7d9`

### Contexto
`install-sityos-agents.sh` (128 líneas) escribe en el perfil del dueño antes de validar nada: enlaza las skills `agents/sityos-*` en `~/.claude/skills`, registra dos MCP en ámbito de usuario (`finanzas-personales` y `digitalocean-mcp`, con `npx` sin versión), reescribe `~/.claude/settings.json` en el sitio y solo después valida `--project`, cuyas copias acaban en `cp -n ... || true`. `link()` sustituye cualquier symlink, aunque apunte a otro origen. Es el hallazgo H13 (`docs/audits/2026-11-30-evaluacion-codex.md`) y la sección 2 de `docs/audits/2026-11-25-arquitectura-claude-code.md`.
Restricciones: el script es `human_only`, igual que `.github/**`, `global/**` y `.ceo/**`. `gate.never_run` prohíbe que un agente ejecute `bash install-sityos-agents.sh` y `claude mcp add`. `goals.md` (regla 7) exige que las pruebas no toquen la máquina del dueño. El KR no necesita tocar `plugins/**`, así que no hay que subir la versión del plugin.

### Componentes
- **Entrada por subcomandos** (`install-sityos-agents.sh <profile|skills|project> [opciones]`) → separa las tres responsabilidades del entregable 6. Sin subcomando, imprime el uso y sale con 2, sin efectos. · Todos los subcomandos pasan por el mismo preflight, el mismo plan y el mismo aplicador.
  - `profile` → preferencias personales: `attribution.commit = ""` en `~/.claude/settings.json` y, con `--link-claude-md`, el symlink de `global/CLAUDE.md` y de `global/rules/*.md`.
  - `skills` → capacidades compartidas: los symlinks de `agents/sityos-*` en `~/.claude/skills`. Esto dura hasta que KR3.4 las mueva a un plugin.
  - `project <ruta> [--mcp <nombre>...]` → alta de un proyecto: plantilla `project-override/` y, si se pide, los servidores MCP en `<ruta>/.mcp.json`.
- **Preflight** → antes de cualquier escritura comprueba los argumentos, que la ruta del proyecto existe, es un directorio y se puede escribir, que están los ficheros de origen, que hay `python3`, que `settings.json` y `.mcp.json` son JSON válidos y que el destino no colisiona. Si algo falla, sale con un código distinto de 0 y no escribe nada. · Lo consume el plan.
- **Plan de cambios** → lista de acciones (`link`, `skip`, `copy`, `json-merge`, `backup`) calculada en el preflight. `--dry-run` la imprime y sale con 0. Sin `--dry-run`, la imprime y la aplica. · Una acción en conflicto la marca como `collision`.
- **Política de colisiones** → si el destino es un symlink al mismo origen, `skip`. Si es un symlink a otro origen o un fichero real, `collision`: el script aborta y lista todas las colisiones. Con `--backup` se recupera el comportamiento actual (renombrar a `*.backup.<fecha>` y enlazar), pero hay que pedirlo.
- **Escritor JSON atómico** (función Python embebida, `write_json_atomic <ruta> <parche>`) → resuelve el symlink con `realpath`, escribe un temporal en el mismo directorio, hace `fsync`, conserva el modo y termina con `os.replace`. Si el JSON de partida no es válido, aborta sin tocarlo. · Lo usan `profile` (`settings.json`) y `project --mcp` (`.mcp.json`).
- **Catálogo de MCP por proyecto** (`project-override/mcp-servers.json`) → definición `stdio` de cada servidor con el paquete `npx` fijado (`@digitalocean/mcp@<x.y.z>`, `tsx@<x.y.z>`) y secretos solo como `${VAR}`. · `project --mcp` lo fusiona en `<ruta>/.mcp.json` y aborta si el nombre ya existe con otra definición.
- **Prueba en perfil temporal** (`tools/tests/install-sityos-agents.test.sh`) → crea `HOME=$(mktemp -d)/home` y pone delante del `PATH` un `claude` falso que registra la llamada y falla. Antes de invocar el script comprueba que `HOME` está bajo el temporal y, si no, sale con 99. Mismo estilo que `tools/tests/sync-codex-agents.test.sh`: `expect`, salida = número de fallos. · La ejecuta `ci.yml`. Si el dueño lo aprueba, también `gate.commands` (ver Decisión).

### Ficheros
- `install-sityos-agents.sh` → reescritura en subcomandos, preflight, plan, `--dry-run`, `--backup`, escritor atómico y copias sin `|| true`. Desaparece la sección `register_mcp` (`human_only`).
- `tools/tests/install-sityos-agents.test.sh` (nuevo) → casos en perfil temporal.
- `project-override/mcp-servers.json` (nuevo) → catálogo de MCP con versiones `npx` fijadas.
- `.github/workflows/ci.yml` → paso `Installer tests` y la prueba nueva en las listas de `bash -n` y `shellcheck` (`human_only`).
- `AGENTS.md` → bloque *Comprobación* con la prueba nueva y fila del instalador en *Componentes* (ya no hay "MCP de usuario").
- `README.md` → *Instalación rápida* con los subcomandos, `--dry-run`, `--backup` y `--mcp`. Se quita el párrafo de MCP de usuario.
- `global/references/projects.md` → `finanzas-personales` deja de estar "Registered at user scope" (`human_only`).
- `.ceo/config.yml` → la prueba nueva entra en `gate.commands`, si el dueño lo aprueba (`human_only`, tarea del dueño).

### Riesgos
- **Zonas `human_only`**: `install-sityos-agents.sh` (partición 3 a 8), `.github/**` (2), `global/**` (8) y `.ceo/**` (9). → El reviewer no los aprueba: los revisa y fusiona el dueño.
- **La prueba ejecuta el instalador**, que es una variante de `gate.never_run`. → El `HOME` temporal, el `claude` falso y el guard de salida 99 lo aíslan. Que un agente pueda ejecutarla lo decide el dueño (pregunta 1). Mientras no lo decida, solo la ejecutan CI y el dueño.
- **Cambio incompatible**: `bash install-sityos-agents.sh` sin argumentos ya no instala nada. → Imprime el uso con los tres subcomandos y sale con 2. Se explica en el README del mismo PR. Fallar sin efectos es lo seguro.
- **Los MCP de usuario ya registrados siguen en el perfil del dueño**: el instalador deja de añadirlos, pero no los borra. → El dueño ejecuta a mano `claude mcp remove --scope user finanzas-personales` y `... digitalocean-mcp` (no lo ejecuta ningún agente). Los `.mcp.json` de los repos consumidores son issues de sus proyectos Linear (`goals.md`, regla 9).
- **Las versiones fijadas no están verificadas aquí**: no se ha consultado npm. → ⚠️ Verificar `npm view @digitalocean/mcp version` y `npm view tsx version` al implementar (pregunta 2).
- **`settings.json` puede ser un symlink**: `os.replace` sobre el enlace lo convertiría en un fichero. → El escritor resuelve `realpath` primero, y hay un caso de prueba para ello.
- **BSD frente a GNU**: el dueño trabaja en macOS y CI en ubuntu. `cp -n` tiene códigos de salida distintos y `readlink -f` no existe en macOS antiguos. → Copia fichero a fichero con `test -e` previo, `readlink` sin `-f` y `python3` para las rutas.
- **Tamaño del PR de la partición 3**: la reescritura puede acercarse a 400 líneas de diff. → Hay que partirla si se pasa (PR en draft y propuesta de división, `pr-contract`).
- **Este PR no ha pasado el gate**: solo cambia `docs/architecture/`. → Lo valida el CI del PR.

### Alternativas descartadas
- **Tres scripts separados** (`install-profile.sh`, `install-skills.sh`, `install-project.sh`) → descartada porque triplica las entradas de `gate.never_run`, `bash -n`, `shellcheck` y README, y obliga a duplicar `link()` y el escritor atómico o a añadir una librería con `source`.
- **Reescribir el instalador en Python o Node** → descartada porque pierde la cobertura de `bash -n` y `shellcheck` que ya tiene el gate, crece el diff y no resuelve nada que Bash más un bloque Python embebido no resuelvan ya.
- **Mantener los MCP en ámbito de usuario, pero con versiones fijadas** → descartada porque contradice el entregable "MCP operativos solo por proyecto" y H13: un servidor de finanzas o de infraestructura no debe estar disponible en todas las sesiones.
- **Mantener la copia de seguridad automática como política por defecto** → descartada porque esconde las colisiones que H13 pide informar. `--backup` la conserva, pero hay que pedirla.
- **Probar con `CLAUDE_CONFIG_DIR` en lugar de `HOME`** → descartada porque solo aísla la CLI de Claude: el script escribe por `$HOME/.claude` y `python3` también resuelve rutas por `HOME`.
- **Probar en un contenedor Docker** → descartada porque añade Docker a CI y al portátil para un script de 200 líneas, y un agente no puede levantar contenedores.
- **Migrar ya las skills a un plugin `sityos-skills`** → descartada porque es KR3.4, fuera del lote. El subcomando `skills` deja la frontera lista para esa migración.

### Decisión
Un único `install-sityos-agents.sh` con los subcomandos `profile`, `skills` y `project`. Todos pasan por preflight, plan (`--dry-run`) y aplicador. Las colisiones abortan salvo que se pase `--backup`. El JSON se escribe de forma atómica. Los MCP salen del ámbito de usuario y pasan a `<proyecto>/.mcp.json` desde un catálogo con versiones fijadas. Una prueba en `HOME` temporal, con `claude` falso, entra en `ci.yml`.

Preguntas que debe cerrar el dueño antes de implementar:
1. ¿Puede un agente ejecutar `bash tools/tests/install-sityos-agents.test.sh` (con `HOME` y `PATH` aislados) y entra en `gate.commands`? Recomendación: sí. Sin ello, el dev no puede cumplir "gate en verde en local" en las particiones 3 a 8.
2. ¿Qué versiones de `@digitalocean/mcp` y `tsx` se fijan, o se deja que el dev las lea con `npm view`? ¿En qué repos se usan `finanzas-personales` y `digitalocean-mcp`, para crear sus issues de `.mcp.json` en esos proyectos?
3. ¿Confirmas que las colisiones abortan por defecto y que `--backup` hay que pedirlo?

### Partición
1. **Añadir la prueba del instalador en un perfil temporal** · 2 h
   - Ficheros: `tools/tests/install-sityos-agents.test.sh` (nuevo)
   - Cubre el comportamiento actual que se conserva: skills enlazadas, `attribution.commit` y el guard de `HOME`.
   - Blocked by: ninguno
2. **Ejecutar la prueba del instalador en CI** · 0,5 h
   - Ficheros: `.github/workflows/ci.yml`, `AGENTS.md`
   - Zona human_only: `.github/**`
   - Blocked by: 1
3. **Separar el instalador en los subcomandos profile, skills y project** · 3 h
   - Ficheros: `install-sityos-agents.sh`, `tools/tests/install-sityos-agents.test.sh`
   - Zona human_only: `install-sityos-agents.sh`
   - Blocked by: 1
4. **Validar destino y colisiones antes de escribir y añadir --dry-run** · 3 h
   - Ficheros: `install-sityos-agents.sh`, `tools/tests/install-sityos-agents.test.sh`
   - Zona human_only: `install-sityos-agents.sh`
   - Blocked by: 3
5. **Escribir settings.json de forma atómica** · 1,5 h
   - Ficheros: `install-sityos-agents.sh`, `tools/tests/install-sityos-agents.test.sh`
   - Zona human_only: `install-sityos-agents.sh`
   - Blocked by: 4
6. **Copiar la plantilla de proyecto sin silenciar errores** · 1 h
   - Ficheros: `install-sityos-agents.sh`, `tools/tests/install-sityos-agents.test.sh`
   - Zona human_only: `install-sityos-agents.sh`
   - Blocked by: 5
7. **Añadir MCP por proyecto con versiones npx fijadas** · 2,5 h
   - Ficheros: `install-sityos-agents.sh`, `tools/tests/install-sityos-agents.test.sh`, `project-override/mcp-servers.json` (nuevo)
   - Zona human_only: `install-sityos-agents.sh`
   - Blocked by: 6
8. **Retirar el registro de MCP de usuario y documentar el instalador** · 1,5 h
   - Ficheros: `install-sityos-agents.sh`, `tools/tests/install-sityos-agents.test.sh`, `README.md`, `AGENTS.md`, `global/references/projects.md`
   - Zona human_only: `install-sityos-agents.sh`, `global/**`
   - Blocked by: 2, 7
9. **Añadir la prueba del instalador a gate.commands** · 0,25 h (tarea del dueño, equipo TOM)
   - Ficheros: `.ceo/config.yml`
   - Zona human_only: `.ceo/**`
   - Blocked by: 1 (solo si el dueño responde que sí a la pregunta 1)
