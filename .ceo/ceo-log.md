# CEO log

Append-only record of every CEO run: what was created, what was discarded and why, open questions and lessons.
Written by `/ceo-system:ceo-run` from the agent's `## Log` block. Versioned so `git log .ceo/ceo-log.md` shows the CEO's decisions over time.

### 2026-11-25 · sityos-agents · bootstrap
- Creados: ninguno (configuración inicial, sin ejecución del CEO). Proyecto Linear `Sityos Agents` (P-DEV-6) creado a mano en DEV + TOM, line `Infraestructura y tooling`, con los 7 milestones activos de `goals.md`.
- Descartados y motivo: —
- Preguntas abiertas: —
- Lecciones: no hay web pública ni CI todavía; "live" = merge en `master` con `ci.yml` en verde, que crea KR1.1. Hasta entonces los issues esperan en `Pending live`. Este repo es la fuente del propio plugin: `global/**`, los hooks y los manifiestos son human_only porque afectan a todas las sesiones y a todos los repos CEO. La adaptación del piloto en AI-Automation va en el proyecto Sityos-AI, enlazada con `blocked by`.

### 2026-11-25 · sityos-agents · live-verify
- Done: ninguno.
- Blocked y motivo: ninguno.
- Pendientes: ninguno (0 issues en `Pending live` del project Sityos Agents, team DEV).
- Lecciones: Ninguna. Nota: `live.deploy_workflow: ci.yml` aún no existe (lo crea KR1.1), así que cuando aparezcan issues en `Pending live` esperarán a ese workflow.

### 2026-11-25T19:20Z · sityos-agents
- Creados: DEV-39 (KR1.1, CI con el gate, `shellcheck -S error`, CLI fijado en 2.1.332, High) · DEV-40 (KR1.3, README de instalación por proyecto, `--plugin-dir` y ejemplo de GitHub Actions, Medium) · DEV-41 (KR1.2, catálogo alineado en 0.3.1 sin subir versión, sección `### Versiones`, Medium, blocked by DEV-39 y DEV-40 porque comparte README con DEV-40).
- Descartados y motivo: KR2.1, KR2.2, KR2.3 y KR3.1 aplazados por el tope de 3 issues por ejecución y el orden O1 > O2 > O3. KR2.1 va en el siguiente lote.
- Preguntas abiertas: ninguna.
- Lecciones: no existe el área `docs`, así que los issues de README llevan `infra`. El único rol con agente es `dev` (`dev-plugin`), por lo que la documentación también va con el rol `dev`. Los issues de este repo tocan zonas human_only casi siempre (`.github/**`, `.claude-plugin/**`): se marcan en la descripción y nunca con `needs-human`. Este agente no tiene Glob: la existencia de ficheros se comprobó con Read.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-39 → dev-plugin · In Review · PR #6
- Lanzados: DEV-40 → dev-plugin · In Progress · PR #7
- Descartados y motivo: DEV-41 · blockedBy DEV-39 y DEV-40 (no están en Done ni en Pending live)
- Lecciones: la integración de GitHub no movió los issues a In Review al abrir el PR. DEV-39 lo movió el agente y DEV-40 sigue en In Progress con el PR abierto. El hook deny-dangerous bloqueó `gh pr create` porque el cuerpo del PR contenía la palabra «secrets» (falso positivo).

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-41 → dev-plugin · Blocked · sin PR
- Descartados y motivo: ninguno
- Lecciones: el agente bloqueó al arrancar porque el criterio 2 (tag manual en `master`) contradice un comentario del dueño sin responder (tags automáticos). El CEO debería revisar los comentarios del dueño antes de dejar un issue en Ready. Antes de despachar hubo que hacer fast-forward de `develop` en local para que el worktree incluyera los PR #6 y #7.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: ninguno
- Descartados y motivo: DEV-41 · estado Blocked, no Ready (espera respuesta del dueño sobre el criterio del tag)
- Lecciones: Ninguna

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: ninguno
- Descartados y motivo: DEV-41 · estado Blocked, no Ready. El dueño ya respondió (opción 1, 19:37Z), pero no movió el issue a Ready.
- Lecciones: responder en el issue no lo desbloquea. Hace falta mover el estado a Ready para que el dispatcher lo coja.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-41 → dev-plugin · In Review · PR #8
- Descartados y motivo: ninguno
- Lecciones: la integración de GitHub tampoco movió el issue al empujar la rama ni al abrir el PR; lo pasó a In Review el agente. Hay que revisar la automatización de Linear↔GitHub. Falta el issue de KR1.2 para automatizar el tag (opción 1 del dueño).

### 2026-11-25 · sityos-agents · live-verify
- Done: DEV-39, DEV-40, DEV-41. Los tres PRs (#6, #7, #8) están mergeados en develop y sus merge commits (1be4850, 6eeb3db, 559e972) están en master (compare = ahead). El run 45691884445 de ci.yml en master (c8839b5, 2026-11-25T20:07:27Z) terminó en success, con todos los steps del job `gate` en verde. Los tres issues tienen `No aplica: marketplace local`, así que bastaba con el deploy confirmado. No hay `rollback_workflow` configurado.
- Blocked y motivo: ninguno.
- Pendientes: ninguno. El tag `ceo-system-v0.3.1` lo crea el dueño en master (lo dice el comentario de DEV-41 y la subsección `### Versiones` del README). Al ser manual, el verificador no lo comprueba.
- Lecciones: `live.url` es el repo privado de GitHub y no se puede consultar con curl, pero con `No aplica` no hizo falta. `ci.yml` sale en verde sobre cualquier commit de master, así que el run valida el estado de master y no el cambio concreto de cada issue. Es una señal débil, aceptable para este repo local-tool. DEV-39 y DEV-40 siguen con los criterios de aceptación sin marcar en la descripción de Linear. No bloquea el cierre y lo marca quien implementa.

### 2026-11-25T20:13Z · sityos-agents
- Creados: DEV-42 (KR1.2, `release-tag.yml` con `workflow_run` de ci en master, comprueba que las tres versiones coincidan y nunca mueve un tag existente, Medium) · DEV-43 (KR2.1, comprueba `agent-paused` antes del verificador en ceo-run y live-verify, diagnóstico local si falta la config y deja de crear issues en TOM, Medium, blocked by DEV-42) · DEV-44 (KR2.1, quitar el commit y el push de ceo-log.md, High, `needs-human` para decidir dónde vive el log, blocked by DEV-43).
- Descartados y motivo: el resultado estructurado de KR2.1, KR2.2, KR2.3 y KR3.1, por el límite de 3 issues y el orden O1 > O2 > O3. KR2.2 sigue bloqueado por KR2.1. El siguiente lote es KR2.3, que no comparte ficheros con KR2.1, y el resultado estructurado de KR2.1.
- Preguntas abiertas: DEV-44, dónde vive el log: 1 fichero local fuera de Git (recomendado) · 2 comentarios en el project de Linear · 3 Git con un PR por ejecución.
- Lecciones: las respuestas del dueño en los comentarios de issues ya Done (DEV-41, opción 1) son trabajo pendiente y hay que buscarlas. Los issues de este repo casi siempre tocan el README, así que quedan en serie con `blocked by`; para que puedan ir en paralelo hay que meter en el mismo lote un KR que toque otros ficheros (por ejemplo KR2.3). Este agente sigue sin Glob ni Grep: la existencia de ficheros se comprobó con Read.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-42 → dev-plugin · In Review · PR #9
- Descartados y motivo: DEV-43 · blockedBy DEV-42 (Ready) · DEV-44 · flag `needs-human` y blockedBy DEV-43
- Lecciones: la integración de GitHub sigue sin mover los issues al empujar la rama ni al abrir el PR, así que el agente los mueve a mano. Es la cuarta vez seguida.

### 2026-11-25 · sityos-agents · live-verify
- Done: DEV-42. El PR #9 está mergeado y el merge commit b3ce5df está en master. El run 45698071034 de ci.yml (4431b76) terminó en success y contiene b3ce5df. El issue dice "No aplica: marketplace local", así que bastaba con eso. Como evidencia extra, release-tag.yml ya corrió en master (run 45698117697, success) y el tag ceo-system-v0.3.1 sigue existiendo, sin moverse.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: Ninguna.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-43 → dev-plugin · In Review · PR #10
- Descartados y motivo: DEV-44 · flag `needs-human` (falta decidir dónde vive el log)
- Lecciones: la integración de GitHub sigue sin mover los issues (quinta vez). El agente detectó dos sitios fuera de alcance que no quedaron coherentes con `agent-paused`: el paso 1 de `agents/ceo.md` y la sección Kill-switches de `linear-conventions`.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 1 (PRs abiertos 1/2 · en revisión 1/3)
- Lanzados: ninguno
- Descartados y motivo: DEV-44 · blockedBy DEV-43 (In Review, PR #10 sin fusionar). Ya no tiene `needs-human`.
- Lecciones: Ninguna

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-44 → dev-plugin · Blocked · sin PR
- Descartados y motivo: ninguno
- Lecciones: el dueño eligió la opción 3 (log en Git con un PR por ejecución), pero los criterios siguen siendo los de la opción 1 y el issue volvió a Ready sin reescribirlos. Si se quita `needs-human` con una opción que cambia los criterios, el CEO tiene que reescribirlos antes de que el issue vuelva a Ready.

### 2026-11-25 · Sityos Agents · live-verify
- Done: DEV-43. Comentario de verificación publicado en el issue. No hay `rollback_workflow` configurado.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: ninguna. La señal de "deploy" es ci.yml en verde sobre master, tal como declara `.ceo/config.yml`. `live.url` es un repo privado y no se comprobó con curl, porque el issue era "No aplica".

### 2026-11-25T21:10Z · sityos-agents
- Creados: DEV-45 (KR2.3, Urgent por override de seguridad). El hook normaliza las opciones globales de git (`-C`, `-c`, `--git-dir`, `--work-tree`…) antes de aplicar las reglas de push, reset, clean y branch, y añade el test de "falta jq". Toca una zona human_only. · DEV-46 (KR2.3, Medium). Lista `tools:` explícita en pm y verifier, con Bash acotado por prefijo. Antes hay que confirmar en la documentación que `tools` admite especificadores. · Actualizado DEV-44 (KR2.1, High). Reescrito para la opción 3 del dueño: worktree persistente `.claude/worktrees/ceo-log`, rama `ceo-log` con un único PR acumulado contra `develop`, dispatch que no cuenta ese PR y CEO que lee el log del worktree. Vuelve de Blocked a Proposed y queda blocked by DEV-45.
- Descartados y motivo: el resultado estructurado de KR2.1 espera a DEV-44, porque su formato depende del flujo del log. KR2.2 sigue bloqueado por KR2.1. KR3.1 se aplaza por capacidad: con DEV-44, DEV-45 y DEV-46 ya hay unas 6 h. La incoherencia de `agent-paused` que dejó DEV-43 (`agents/ceo.md` paso 1 y Kill-switches de linear-conventions) es cosmética y no la he convertido en issue.
- Preguntas abiertas: ninguna.
- Lecciones: (1) Antes de diseñar un flujo con git, revisa cómo lo interpreta el hook. Las reglas del guardarraíl empiezan en `git[[:space:]]+<subcomando>` y no ven las opciones globales, y la batería de tests no tenía ningún caso con `-C`. (2) Cuando el dueño elige una opción que cambia los criterios y deja preguntas abiertas, el CEO decide cada punto en la descripción con su motivo y lo confirma en un comentario. Si no, el agente dev vuelve a bloquear el issue. (3) El CEO no tiene Bash, así que cualquier dato que tenga que leer (como el log sin fusionar) tiene que estar en una ruta de disco, no solo en una rama remota.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-45 → dev-plugin · In Review · PR #11
- Lanzados: DEV-46 → dev-plugin · Blocked · sin PR
- Descartados y motivo: DEV-44 · blockedBy DEV-45 (Ready, aún no está en Done ni en Pending live)
- Lecciones: DEV-46 se bloqueó porque la documentación de subagentes no admite `Bash(prefijo:*)` en `tools`: el CEO dio por buena una sintaxis sin verificarla. DEV-45 dejó fuera algunas opciones globales de git (`--exec-path`, `--config-env`…). La integración de GitHub sigue sin mover los issues.

### 2026-11-25 · sityos-agents · live-verify
- Done: ninguno.
- Blocked y motivo: ninguno.
- Pendientes: DEV-45 sigue en Pending live, sin comentario en Linear. Esperando el merge develop→master y un run correcto de `ci.yml` en `master`. No he comprobado deploy ni checks en vivo, porque el commit no ha llegado a `master`. El issue declara `No aplica: marketplace local`, así que cuando llegue a `master` bastará con un run `success` de `ci.yml` cuyo `headSha` contenga 13c93cb.
- Lecciones: Ninguna.

### 2026-11-25T21:33Z · sityos-agents
- Creados: DEV-47 (KR2.3, Urgent por override de seguridad). Se añade una regla de cierre en el hook: si después de normalizar la llamada a git sigue empezando por `git -…` y el mismo segmento contiene push, reset, clean o branch, se bloquea. Añade 7 casos al test y una frase en `### Guardarraíl` del README. Es related de DEV-45 y DEV-44. · DEV-48 (KR3.1, Medium). Crea `AGENTS.md` (≤ 150 líneas: componentes, gate, never_run, ramas y zonas por remisión) y `CLAUDE.md` (≤ 40 líneas: `@AGENTS.md`, `--plugin-dir`, versión, puntos de entrada). · Actualizado DEV-46 (KR2.3, Medium). Reescrito para la opción 2 del dueño: `tools` con Bash entero y una lista cerrada de herramientas Linear y Chrome por agente. Pasa de Blocked a Proposed y lleva un comentario de confirmación.
- Descartados y motivo: el resultado estructurado de KR2.1 y el issue de KR2.2 esperan a DEV-44 (flujo del log y `dispatch.md`). La incoherencia de `agent-paused` en `agents/ceo.md` y en linear-conventions sigue siendo cosmética y no he creado issue.
- Preguntas abiertas: ninguna.
- Lecciones: (1) Una lista cerrada de excepciones en un guardarraíl de regex siempre deja huecos. Hay que preferir reglas que fallen cerradas ante lo que no se reconoce. (2) Antes de fijar una sintaxis de frontmatter en los criterios, hay que citar la documentación (DEV-46 se bloqueó por `Bash(prefijo:*)`). (3) Los issues del README pueden ir en paralelo si cada uno declara la sección exacta que toca. (4) Sin Glob ni Grep, la existencia de ficheros se sigue comprobando con Read.

### 2026-11-25 · sityos-agents · live-verify
- Done: DEV-45. El PR #11 se fusionó en develop con el commit 13c93cb. master lo contiene (compare = ahead). El run 45705601628 de ci.yml sobre master (383a9ec, job `gate` en success) lo incluye. La sección `## Verificación en producción` dice "No aplica: marketplace local", así que bastó con confirmar el deploy.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: ninguna. `live.url` es el repo privado de GitHub y no se puede consultar con curl. Todos los issues de este proyecto deben llevar "No aplica". Config sin `rollback_workflow`, así que no se comprobó ningún rollback.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-47 → dev-plugin · In Review · PR #12
- Lanzados: DEV-44 → dev-plugin · In Progress · PR #13
- Descartados y motivo: DEV-46 · sin hueco · DEV-48 · sin hueco
- Lecciones: la integración de GitHub sigue sin mover los issues: DEV-44 se queda en In Progress con el PR abierto. Los PR #12 y #13 tocan secciones distintas del README. Es la última entrada que se commitea en develop: cuando se fusione el PR #13, el log pasa a la rama `ceo-log`.

### 2026-11-25 · sityos-agents · live-verify
- Done: DEV-44 y DEV-47. Ambos PR están mergeados en develop y sus merge commits son ancestros de master (compare = ahead). El run 45707888759 de ci.yml en master (headSha 4b80721, 2026-11-25T21:49:51Z, success) es el primero que contiene ambos commits. Los dos issues tienen "No aplica: marketplace local" en su sección de verificación, así que con el deploy confirmado bastaba. No hay rollback_workflow configurado.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: Ninguna. Una nota menor: el campo `live.url` apunta a un repo privado y no se puede comprobar con curl. Esto no afecta mientras los issues sean "No aplica".

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-46 → dev-plugin · In Review · PR #14
- Lanzados: DEV-48 → dev-plugin · In Review · PR #15
- Descartados y motivo: ninguno
- Lecciones: (1) La integración de GitHub sigue sin mover los issues. Los dos agentes los movieron a mano a In Review. (2) El worktree aislado arrancó en 4b80721 (master) en lugar de origin/develop (89e4338). DEV-46 creó la rama desde origin/develop explícitamente; el contrato del agente debería exigirlo siempre. (3) Fuera de alcance para el dueño: `ceo.md` sigue con `disallowedTools`. El texto de KR2.3 en `goals.md` («sin Bash de escritura») ya no encaja con la opción 2 de DEV-46. `shellcheck` sigue en `gate.pending` de `.ceo/config.yml` aunque `ci.yml` ya lo ejecuta.

### 2026-11-25 · Sityos Agents · live-verify
- Done: DEV-48 (PR #15, merge 580b7c8) y DEV-46 (PR #14, merge cd081f2). Ambos mergeados a `develop`, y compare contra `master` da `ahead`. El run 45709619411 de ci.yml (d8c5020, 22:01:34Z, success) los contiene. Los runs anteriores dan `diverged`, así que ese es el primero válido. Los dos issues tienen "No aplica: marketplace local", y con el deploy confirmado basta. Comentario de verificación publicado en cada uno.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: Ninguna. `.ceo/config.yml` no define `rollback_workflow`, así que no se comprobó ningún rollback. El `live.url` es un repo privado y no se pudo hacer curl, pero no hizo falta porque ambos issues eran "No aplica".

### 2026-11-25 · sityos-agents · live-verify
- Done: ninguno
- Blocked y motivo: ninguno
- Pendientes: ninguno (0 issues en `Pending live` del project Sityos Agents, team DEV)
- Lecciones: Ninguna. Nota de contexto: `.ceo/config.yml` indica que `ci.yml` aún no existe (lo crea KR1.1), así que los próximos issues quedarán en Pending live hasta que haya workflow en master.

### 2026-11-25T22:06Z · sityos-agents
- Creados: DEV-49 (KR2.1, High). Los tres comandos añaden en el paso 4 de **Publicar el log** una línea `- Ejecución: <run_id> · ceo-system <versión> · <repo>` y otra `- Errores:` al final de la entrada. La versión sale de `claude plugin list --json`, con `desconocida` si no se obtiene. · DEV-50 (KR2.2, High, bloqueado por DEV-49). Lock con `mkdir` en `git rev-parse --git-common-dir`, que nunca caduca solo, y nueva lectura con `get_issue` justo antes de lanzar cada agente. · DEV-51 (KR2.2, Medium, bloqueado por DEV-50). `BASE_SHA` de `origin/<base>` en el prompt del agente, comprobación con `merge-base --is-ancestor` al terminar y ajuste de `dev-plugin.md` §2.
- Descartados y motivo: no he creado issues para el texto de KR2.3 en `goals.md`, `disallowedTools` en `ceo.md` ni `shellcheck` en `gate.pending`. Están en zonas human_only o fuera de los KR activos, y los aviso en el status update. No queda ningún otro trabajo dentro de los Active milestones.
- Preguntas abiertas: ninguna.
- Lecciones: (1) Los fallos de arranque que recoge el log de dispatch (el worktree que nace en `master`) son la evidencia que justifica los criterios de KR2.2, así que hay que citarlos en el issue. (2) Cuando todos los issues de un KR tocan el mismo comando, la cadena `blocked by` los serializa del todo. Hay que ordenarlos por la fecha del milestone para que lo más urgente no quede detrás. (3) Este agente sigue sin Glob ni Grep, así que la existencia de los ficheros se comprobó con Read.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-49 → dev-plugin · In Progress · PR #18
- Descartados y motivo: DEV-50 · bloqueado por DEV-49 · DEV-51 · bloqueado por DEV-50
- Lecciones: (1) El agente dejó DEV-49 en In Progress con el PR abierto, porque espera a que lo mueva la integración de GitHub, que no lo hace. En los dispatch anteriores los agentes lo movían a mano: el contrato de `dev-plugin` no deja claro quién hace In Progress → In Review. (2) Cuando los issues de un KR van en cadena `blockedBy`, cada dispatch lanza uno solo aunque haya 2 huecos.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-50 → dev-plugin · In Review · PR #20
- Descartados y motivo: DEV-51 · bloqueado por DEV-50 (Ready)
- Lecciones: (1) DEV-49 en Pending live cuenta como desbloqueante, así que DEV-50 salió en este dispatch. (2) La integración de GitHub sigue sin mover los issues: esta vez el agente movió DEV-50 a mano, la vez anterior no. El contrato de `dev-plugin` sigue sin fijarlo. (3) Este dispatch sigue el formato de log de la versión instalada del plugin, que todavía no lleva las líneas `Ejecución`/`Errores` de DEV-49 aunque ya están fusionadas en develop.

### 2026-11-25 · sityos-agents · dispatch
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3)
- Lanzados: DEV-51 → dev-plugin · In Review · PR #22
- Descartados y motivo: ninguno
- Lecciones: (1) El worktree aislado volvió a arrancar en `master` (aae3cf5) en lugar de `origin/develop` (4124de6). El agente creó la rama a mano desde develop. DEV-51 mitiga esto con la línea `Base:` y la comprobación `merge-base --is-ancestor`, pero la causa (la base que usa `isolation: worktree`) sigue sin resolver. (2) Esta vez el agente sí movió el issue a In Review a mano. (3) No quedan issues en Ready: KR2.2 queda cubierto cuando se fusione el PR #22.

### 2026-11-26 · sityos-agents · live-verify
- Ejecución: live-verify-20261125T235840Z · ceo-system 0.2.0 · tomasribes/sityos-agents
- Done: DEV-49 (PR #18, 0c73e31), DEV-50 (PR #20, 4124de6), DEV-51 (PR #22, bc35dc8). Los tres con el run 45715893450 de ci.yml (8a34b82).
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: Ninguna. Nota menor: `live.url` apunta a un repo privado que no se puede consultar con curl. Es coherente con que todos los issues usen `No aplica`.
- Errores: ninguno

### 2026-11-26 · sityos-agents · dispatch
- Ejecución: dispatch-20261126T001509Z · ceo-system 0.3.1 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 0/3) · base develop@bc35dc8
- Lanzados: DEV-52 → dev-plugin · In Review · PR #26
- Descartados y motivo: ninguno
- Lecciones: (1) Es el primer dispatch con lock y base fijada (0.3.1). El agente creó la rama desde BASE_SHA y `merge-base --is-ancestor` dio 0. (2) Al filtrar `~/.codex/config.toml`, el agente dejó salir a su transcript un token en claro. El filtro de `sed` falló. No llegó al repo, al PR ni a Linear. El contrato de `dev-plugin` debería prohibir volcar ficheros de configuración de fuera del repo.
- Errores: ninguno

### 2026-11-26 · Sityos Agents · live-verify
- Ejecución: live-verify-20261126T002058Z · ceo-system 0.3.1 · tomasribes/sityos-agents
- Done: DEV-52. La comparación `bcf2b20...master` devolvió `ahead` (13 commits por delante, 0 por detrás). El run de ci.yml es el único en master posterior al merge cuyo headSha lo contiene. No hay `rollback_workflow` en la config.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: ninguna.
- Errores: ninguno

### 2026-11-26 · sityos-agents · live-verify
- Ejecución: ceo-run-20261126T002350Z · ceo-system 0.3.1 · tomasribes/sityos-agents
- Done: ninguno
- Blocked y motivo: ninguno
- Pendientes: ninguno (0 issues en Pending live del project Sityos Agents)
- Lecciones: Ninguna

### 2026-11-26T00:24Z · sityos-agents
- Ejecución: ceo-run-20261126T002350Z · ceo-system 0.3.1 · tomasribes/sityos-agents
- Creados:
  - TOM-30 (KR1.5, Urgent, override de seguridad): rotar el token de DigitalOcean en claro de `~/.codex/config.toml` y pasarlo a `${VAR}`.
  - DEV-53 (KR2.3, High, Proposed): añadir una regla en §3 de `.claude/agents/dev-plugin.md` que prohíba mostrar valores de ficheros de configuración de fuera de la ruta de trabajo. Solo se permiten la existencia del fichero, los nombres de sección y los nombres de clave. La regla va en el contrato del agente y no en el hook, porque el hook es human_only y su enfoque de lista cerrada ya dejó huecos. Tiene relación `related` con TOM-30 y DEV-52.
  - TOM-31 (KR1.5, High, blocked by TOM-30): pruebas 1–6 de `docs/compat/codex.md`, `enabled = false` en Codex y la decisión del cambio 6.
- Descartados y motivo: los cambios 2, 3, 4, 5, 7 y 8 de `docs/compat/codex.md`. goals.md los deja para el siguiente periodo o para que los apruebe el dueño, y el 2, el 4 y el 8 son human_only. Siguen sin issue el texto de KR2.3 en goals.md, `disallowedTools` en `ceo.md` y `shellcheck` en `gate.pending`, porque son human_only.
- Preguntas abiertas: TOM-31, ceo-system en Codex: 1 solo Claude Code este periodo (recomendada) · 2 portarlo el siguiente periodo · 3 retirarlo.
- Lecciones:
  1. Los comentarios de los agentes y del verificador en issues Done pueden traer hallazgos de seguridad (DEV-52: el token en claro). Hay que leerlos antes de planificar, igual que las respuestas del dueño.
  2. Cuando todos los milestones activos están cerrados, el trabajo que queda son tareas del dueño (equipo TOM, en Backlog) y prevención de fallos que ya ocurrieron. El CEO debe avisar de que hay que activar los KRs del siguiente periodo.
  3. Esta ejecución tampoco tenía Glob ni Grep, así que comprobé la existencia de `docs/compat/codex.md` y de `.claude/agents/dev-plugin.md` con Read.
- Errores: ninguno

### 2026-11-26 00:47 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261126T004731Z · ceo-system 0.3.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@8d7f52a
- Lanzados: DEV-53 → dev-plugin · In Progress · https://github.com/tomasribes/sityos-agents/pull/29
- Descartados y motivo: ninguno
- Lecciones: Ninguna. La integración GitHub aún no había pasado DEV-53 a In Review al cerrar el dispatch.
- Errores: ninguno

### 2026-11-26T00:51Z · sityos-agents · live-verify
- Ejecución: ceo-run-20261126T005318Z · ceo-system 0.3.1 · tomasribes/sityos-agents
- Done: ninguno
- Blocked y motivo: ninguno
- Pendientes: ninguno (0 issues en `Pending live` del project Sityos Agents, team DEV)
- Lecciones: Ninguna

### 2026-11-26T00:52Z · sityos-agents
- Ejecución: ceo-run-20261126T005318Z · ceo-system 0.3.1 · tomasribes/sityos-agents
- Creados: DEV-54 (KR2.2, Medium, Proposed, bloqueado por DEV-53). Añade al §5 de `.claude/agents/dev-plugin.md` un paso que, después de `gh pr create`, relee el issue y lo mueve a In Review si no lo está. Si el PR es draft, el issue se queda en In Progress.
- Descartados y motivo:
  - El falso positivo de «secrets» en el hook: es zona human_only y no es un fallo de seguridad, porque el hook falla cerrado.
  - El texto de KR2.3 en goals.md, `disallowedTools` en ceo.md y shellcheck en `gate.pending`: son zonas human_only.
  - Los cambios 2–8 del documento de Codex: son del siguiente periodo.
  - No queda más trabajo dentro de los Active milestones.
- Preguntas abiertas: TOM-31 sigue sin respuesta (ceo-system en Codex: 1 solo Claude Code este periodo · 2 portarlo · 3 retirarlo). Hay que activar los KR del siguiente periodo.
- Lecciones:
  1. Un fallo que se repite en los logs de dispatch es deuda que ya causó un fallo. Si encaja en un KR activo, se convierte en issue en vez de seguir anotándolo como lección. La integración de GitHub falló en todos los dispatch y la transición a In Review salió de forma desigual.
  2. Un issue en In Progress con el PR abierto no cuenta en `en_revision`, así que el CEO debe buscar los PR abiertos para medir de verdad la cola de revisión del dueño.
  3. Esta ejecución tampoco tenía Glob ni Grep. La existencia de ficheros se comprobó con Read.
- Errores: ninguno

### 2026-11-30 16:51 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261130T165120Z · ceo-system desconocida · tomasribes/sityos-agents
- Huecos: 0 (PRs abiertos 2/2 · en revisión 0/3) · base develop@6359a31
- Lanzados: ninguno
- Descartados y motivo: DEV-54 · sin hueco · DEV-69 · sin hueco
- Lecciones: Los dos PRs abiertos (#32 feat/agent-battery, #33 fix/pr-contract-linear-states) no tienen issue de Linear y ocupan todo `max_open_prs`. `claude plugin list --json` devolvió seis versiones de ceo-system (0.3.1 y 0.4.0, varios scopes); se registra `desconocida` en vez de elegir una (lo resuelve DEV-69).
- Errores: ninguno

### 2026-11-30 23:52 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261130T235231Z · ceo-system desconocida · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@e08cf17
- Lanzados:
  - DEV-54 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/41
  - DEV-69 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/42
- Descartados y motivo: ninguno
- Lecciones: `claude plugin list --json` devuelve seis instalaciones de ceo-system (0.3.1 ×3, 0.4.0 ×2, 0.5.0) y el comando actual no puede elegir una, así que la versión queda `desconocida`. Es el fallo que corrige DEV-69 (PR #42). DEV-69 deja sin probar el criterio 4 en agencia-ia-trt y job-finder: el dueño tiene que ejecutarlo a mano antes de fusionar.
- Errores: ninguno

### 2026-12-01T09:33Z · sityos-agents · live-verify
- Ejecución: ceo-run-20261201T093801Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Done: DEV-53.
- Blocked y motivo: ninguno.
- Pendientes: DEV-54 y DEV-69, esperando el merge de develop a master y un run verde de ci.yml en master. El último run verde en master es f59ba2c, del 2026-11-30, y no contiene sus commits.
- Lecciones: Ninguna. El repo no tiene `rollback_workflow`, así que no se comprobaron rollbacks.

### 2026-12-01T09:38Z · sityos-agents
- Ejecución: ceo-run-20261201T093801Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Creados:
  - Milestone `KR1.7 — Guardarraíl sin huecos conocidos` (2026-12-05). No existía ninguno de los milestones del lote de la evaluación.
  - DEV-72 (KR1.7, Urgent): reglas de push para `refs/heads/master|main`, comodines y `--all`/`--mirror`. El helper `t` exige exit 0 o 2 y cualquier otro código cuenta como fallo. Cubre H01 y T07/T08.
  - DEV-73 (KR1.7, Urgent, blocked by DEV-72): `normalize_path` en Bash puro (léxica, `cd -P`/`pwd -P` y `readlink`, sin `realpath -m`). Los directorios sensibles ganan siempre, `.env.example` solo vale por nombre base exacto, y añade el helper `tj` para JSON crudo. Cubre H02 y T02/T03.
  - DEV-74 (KR1.7, Urgent, blocked by DEV-73): esquema por evento y rama `apply_patch` en el script, con `hooks.json` sin tocar según E02. Cubre H03 y T04–T06.
  - Los tres suben un patch de versión respecto a `develop` y actualizan el README en un commit aparte.
- Descartados y motivo:
  - KR2.6, KR2.5, KR1.6, KR3.3 y KR4.2: por el tope de 3 y porque el override de seguridad pone KR1.7 primero.
  - Resto de KR1.5 (`docs/compat/codex.md`): goals.md no lo lista como issue existente.
  - Desfase de la línea base de goals.md sobre `agents.reviewer`: es zona human_only y se avisa al dueño.
- Preguntas abiertas: ninguna nueva. TOM-31 sigue pendiente y TOM-30 sigue sin hacer desde el 26-11.
- Lecciones:
  1. Que goals.md declare un Active milestone no significa que exista en Linear. Hay que comprobarlo con `get_project` (includeMilestones) y crear solo los que usa el lote, con la fecha de la tabla del KR.
  2. Un KR que entero toca un mismo fichero human_only (el hook) queda en una cadena `blocked by` de N issues. Con fecha límite cercana, cada dispatch lanza solo uno, así que el riesgo de plazo hay que avisarlo en el status update.
  3. Antes de escribir un prerrequisito, contrasta la línea base de goals.md con `.ceo/config.yml`: H14 ya está resuelto en parte (`agents.reviewer` configurado).
  4. Esta ejecución tampoco tuvo Glob ni Grep, así que la existencia de los ficheros se comprobó con Read.
- Errores: ninguno

### 2026-12-01 13:05 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261201T130513Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@f7ffc75
- Lanzados:
  - DEV-72 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/45
- Descartados y motivo:
  - DEV-73 · blockedBy DEV-72 (Ready)
  - DEV-74 · blockedBy DEV-73 (Ready)
- Lecciones: la integración Git de Linear devolvió DEV-72 a In Progress al enlazar el PR (7 s después de In Review); el agente lo re-movió a In Review. Revisar la automatización Git del team DEV.
- Errores: ninguno

### 2026-12-01 14:46 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261201T144610Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@547b616
- Lanzados:
  - DEV-73 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/46
- Descartados y motivo:
  - DEV-74 · blockedBy DEV-73 (Ready)
- Lecciones: Ninguna
- Errores: ninguno

### 2026-12-01 14:56 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261201T145632Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@09d5857
- Lanzados:
  - DEV-74 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/48
- Descartados y motivo: ninguno
- Lecciones: la integración Git de Linear volvió a dejar el issue en In Progress al enlazar el PR (igual que DEV-72); el agente lo movió a In Review. Revisar la automatización Git del team DEV.
- Errores: ninguno

### 2026-12-01T15:07Z · sityos-agents · live-verify
- Ejecución: ceo-run-20261201T151311Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Done: DEV-72 (PR #45, run 46669864279), DEV-73 (PR #46, run 46674202448), DEV-74 (PR #48, run 46674202448), DEV-54 (PR #41, run 46669864279).
- Blocked y motivo: ninguno.
- Pendientes: DEV-69 (PR #42, run 46669864279) en Pending live con `needs-human`, a la espera de que el dueño confirme la línea `Ejecución` en un consumidor.
- Lecciones: la sección de verificación de DEV-69 dice "No aplica" pero añade una condición observable solo en un repo consumidor, así que el verificador no la puede cerrar solo. Conviene redactar estos issues como "No aplica" sin condiciones extra, o con un check explícito de dueño.
### 2026-12-01T15:12Z · sityos-agents
- Ejecución: ceo-run-20261201T151311Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Creados:
  - Milestones KR2.6 (2026-12-12), KR1.6 (2026-12-12) y KR2.5 (2026-12-15).
  - DEV-75 (KR2.6, High). La revisión deja una marca `<!-- ceo-review ... head=<40 hex> -->` y lee el CI del SHA revisado con `gh api .../commits/<sha>/check-runs`. Antes de pasar a Human review relee `headRefOid` y no promociona si ha cambiado. `/review` deduplica por marca, `agent` y autor `gh api user`. Cubre H04. Sube la versión a 0.5.4.
  - DEV-76 (KR1.6, High). `tools/check-release-version.sh` y su test, en `ci.yml` con `fetch-depth: 0`. Comprueba que las tres versiones coinciden y exige un bump frente al último tag si cambia `plugins/ceo-system`. `release-tag.yml` falla si el tag ya existe con otro contenido. Cubre H11. No sube versión.
  - DEV-77 (KR2.5 parte 1, High, bloqueado por DEV-75 y DEV-76). `plugins/ceo-system/scripts/ceo-doctor.sh` en bash y awk, con un subconjunto de YAML que falla cerrado. Valida el esquema mínimo y resuelve roles a agentes. Avisa si falta `agents.reviewer` o si el dev no carga `dev-protocol` (H14). Lleva fixtures, entre ellas una con la estructura de AI-Automation.
- Descartados y motivo: KR2.5 parte 2, KR3.3 y KR4.2 por el tope de 3 y el orden de los Active milestones. KR4.2 sigue bloqueado por KR2.5. El resto de KR1.5 (`docs/compat/codex.md`) no está listado como issue existente.
- Preguntas abiertas: ninguna nueva. TOM-30 sigue en In Progress desde el 26-11 y TOM-31 en Todo.
- Lecciones:
  1. Cada cambio en `plugins/ceo-system/**` sube la versión en los mismos manifiestos, así que dos issues de plugin del mismo lote siempre chocan y van encadenados con `blocked by`. Para tener dos en paralelo, uno de los dos no debe tocar el plugin (aquí DEV-76: `tools/` y `.github/`).
  2. Antes de fijar el esquema del doctor leí la config de un consumidor real (AI-Automation). Tiene roles sin label (`frontend`) y agentes `ceo-system:docs` y `ceo-system:content` que no existen. Las fixtures y los criterios tienen que reflejar las configs reales, no solo la de este repo.
  3. Para elegir el lenguaje de un script nuevo, el precedente del repo es motivo suficiente: `sync-codex-agents.sh` ya lee YAML con awk. Así se evita una pregunta al dueño.
  4. Esta ejecución tampoco tuvo Glob ni Grep, así que comprobé la existencia de los ficheros con Read.
- Errores: ninguno

### 2026-12-01T15:16Z · sityos-agents · dispatch
- Ejecución: dispatch-20261201T152027Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@4f5dd2e
- Lanzados:
  - DEV-75 → dev-plugin · In Review · PR #51
  - DEV-76 → dev-plugin · In Review · PR #52
- Descartados y motivo: ninguno
- Lecciones: `gh pr create` falló dos veces en DEV-75 con un error GraphQL de GitHub; el agente comprobó que no existía el PR y lo abrió con `gh api POST .../pulls`. DEV-76 detectó que el tag `ceo-system-v*` más alto es 0.5.1 mientras los manifiestos están en 0.5.3.
- Errores: ninguno

### 2026-12-01T15:58Z · sityos-agents · live-verify
- Ejecución: live-verify-20261201T155850Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Done: ninguno.
- Blocked y motivo: ninguno.
- Pendientes: DEV-75 y DEV-76 pendientes de master (todavía no hay merge `develop` → `master`). DEV-69 espera la confirmación del dueño (needs-human).
- Lecciones: ninguna. DEV-69 tiene un check que solo se puede comprobar en un repo consumidor, que usa el tag publicado y no master. Para estos issues de instrucciones del plugin convendría escribir `No aplica`, o un check observable en este repo.
- Errores: ninguno

### 2026-12-01 18:05 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261201T181501Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@21eeffa
- Lanzados: DEV-77 → dev-plugin · In Progress · PR #54 (draft)
- Descartados y motivo: ninguno
- Lecciones: DEV-77 superó el tope de 400 líneas (+908/-6) y el PR quedó en draft, por eso el issue sigue In Progress; el issue pedía fixtures versionados y cambios en ci.yml y manifiestos (zonas human_only), así que el tamaño estaba mal estimado. El agente propone dividirlo en (1) parser y esquema, (2) resolución de agentes, H14 y README. Pendiente del dueño: `skills: ceo-system:dev-protocol` en dev-plugin, test del doctor en `gate.commands` y en *Comprobación* de AGENTS.md; en AI-Automation el doctor da ERROR en agents.docs, content, frontend y tester.
- Errores: ninguno

### 2026-12-01T19:02Z · sityos-agents · live-verify
- Ejecución: ceo-run-20261201T190809Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Done: DEV-75 (PR #51, merge 977d5e8), DEV-76 (PR #52, merge 94e8f2e), DEV-77 (PR #54, merge 9910d42). Los tres tienen `No aplica: marketplace local`, así que bastaba con confirmar el deploy. Los tres merge commits están en master (compare contra master = ahead). El primer run de ci.yml en success que los contiene es el 46721478825 (headSha 52c1e4b, 2026-12-01T19:01Z). No hay `rollback_workflow` en la config.
- Blocked y motivo: ninguno.
- Pendientes: DEV-69 espera la respuesta del dueño (checklist ya publicada, `needs-human`).
- Lecciones: DEV-69 tiene un check observable solo en el ceo-log de un repo consumidor con el plugin publicado, y el verificador no puede comprobarlo desde fuera. Para issues de este tipo, mejor escribir `No aplica` o dar un check que se pueda ejecutar en este repo. Además, el run de ci.yml sobre master se lanza tras el merge `develop`→`master`, y los tres issues se cerraron 1 minuto después de ese run.

### 2026-12-01T19:05Z · sityos-agents
- Ejecución: ceo-run-20261201T190809Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Creados:
  - Milestone `KR3.3 — Plantilla de proyecto` (2026-12-15).
  - DEV-80 (KR2.5, High). En `ceo-doctor.sh`:
    - Resuelve las skills precargadas: ERROR si falta una `ceo-system:<x>`, WARN si una sin prefijo no está en el repo o si lleva otro prefijo.
    - Avisa con WARN si el dev declara `tools:` sin las 4 herramientas Linear de dev-protocol.
    - Avisa con WARN (H07) cuando existe `.codex/agents/<n>.toml` y el agente declara `tools`, `skills`, `model` o `maxTurns`.
    - Los casos del test van en línea, sin fixtures nuevas. Sube un patch de versión.
  - DEV-81 (KR2.5, High, blocked by DEV-80). Nuevo `commands/doctor.md` de solo lectura:
    - Ejecuta el script y para antes de Linear si hay `ERROR config` o `ERROR yaml`.
    - Comprueba que existe `refs/remotes/origin/<base>`, sin hacer fetch.
    - Con `get_project` y `list_issue_statuses` comprueba el proyecto, los estados y `agent-paused`.
    - Condición de parada: el dev debe citar la documentación de que `${CLAUDE_PLUGIN_ROOT}` se sustituye en los comandos.
  - DEV-82 (KR3.3, Medium):
    - `project-override/CLAUDE.md` pasa a una plantilla de ≤ 25 líneas con `@AGENTS.md`.
    - El ejemplo Drupal va a `project-override/examples/drupal.md`, corregido.
    - `drupal-module` toma la versión de Drupal de `composer.json`.
    - `content-page` acepta `[idiomas]`, por defecto `es,en`.
    - En el README cambian `## Estructura` y `### Proyecto`.
- Descartados y motivo:
  - El doctor en el preflight de dispatch/ceo-run: AI-Automation da ERROR hoy y se pararía.
  - Las skills sityos-* sin DDEV: tope de 3, van en el siguiente lote de KR3.3.
  - KR4.2: bloqueado por KR2.5.
  - `docs/compat/codex.md`: no existe issue.
  - Cambiar el generador del espejo: es KR1.8, del siguiente periodo.
- Preguntas abiertas: ninguna nueva. DEV-69 espera la confirmación del dueño, TOM-30 sigue en In Progress y TOM-31 en Todo.
- Lecciones:
  1. El progreso de un milestone en Linear solo cuenta los issues que existen. KR2.5 marcaba 100 % con una de sus tres partes hecha, así que el avance de un KR se mide contra su texto en goals.md, no contra el milestone.
  2. DEV-77 se pasó de tamaño por las fixtures versionadas (+908 líneas). Los casos de test de un script se piden en línea (heredoc) y el issue lo dice de forma explícita.
  3. Un issue que no toca `plugins/ceo-system/**` no sube versión y puede ir en paralelo con uno del plugin si cada uno declara su sección del README.
  4. Antes de añadir un aviso nuevo a un validador, comprueba qué fixture lo dispararía (`dev-demo.md` sin herramientas Linear) y pide ajustarla en el mismo issue.
  5. Esta ejecución tampoco tuvo Glob ni Grep, así que comprobé con Read que los ficheros existen.
- Errores: ninguno

### 2026-12-01T19:30Z · sityos-agents · dispatch
- Ejecución: dispatch-20261201T193013Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@67c1f65
- Lanzados:
  - DEV-80 → dev-plugin · In Review · PR #57
  - DEV-82 → dev-plugin · In Review · PR #56
- Descartados y motivo: ninguno
- Lecciones: Ninguna. Las dos ramas contienen la base fijada. DEV-80 sube la versión a 0.5.6 en manifiestos human_only, como pide el issue, y el dueño debe revisarla. DEV-82 detecta fuera de alcance `/content-page ... ES/EN/CA` en `## Uso de los skills` del README.
- Errores: ninguno

### 2026-12-01T20:12Z · sityos-agents · dispatch
- Ejecución: dispatch-20261201T201201Z · ceo-system 0.5.0 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@e35df58
- Lanzados:
  - DEV-81 → dev-plugin · In Review · PR #58
- Descartados y motivo: ninguno (DEV-81 era el único Ready; su bloqueante DEV-80 está en Pending live)
- Lecciones: Ninguna. La rama contiene la base fijada. El PR sube la versión a 0.5.7 en manifiestos human_only y toca `CLAUDE.md` de la raíz (Puntos de entrada y una frase contigua, declarado como desvío menor de alcance). El comando no se ha probado en una sesión real: pendiente del dueño con `--plugin-dir`. Fuera de alcance detectado: `CLAUDE.md` no lista `/ceo-system:review`.
- Errores: ninguno

### 2026-12-01 23:00 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261201T230045Z · ceo-system 0.5.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@64d15d8
- Lanzados:
  - DEV-83 → dev-plugin · In Review · PR #60
- Descartados y motivo: ninguno (DEV-83 era el único Ready)
- Lecciones: Ninguna. La rama contiene la base fijada. Solo toca `docs/compat/codex.md` y `README.md` (commit aparte); `plugins/ceo-system/` sin cambios, sin subida de versión.
- Errores: ninguno

### 2026-12-01T23:30Z · sityos-agents · live-verify
- Ejecución: ceo-run-20261201T233124Z · ceo-system 0.5.7 · tomasribes/sityos-agents
- Done: DEV-83 (PR #60, 9a8504a, run 46769731712 sobre 92c3243). DEV-81 (PR #58, b688229), DEV-80 (PR #57, e35df58) y DEV-82 (PR #56, 01715db), los tres en el run 46751181719 sobre 604ef93. Los cuatro tienen `No aplica` en su verificación. Los cuatro commits de merge están en master (compare = ahead) y el run de `ci.yml` terminó en success. `live.deploy_workflow` no tiene `rollback_workflow`.
- Blocked y motivo: ninguno.
- Pendientes: DEV-69 (needs-human, espera la respuesta del dueño).
- Lecciones: ninguna. DEV-69 tiene una verificación que depende del uso real por repos consumidores, que fijan el tag publicado. Eso no se puede comprobar desde fuera y exige al dueño. Habría sido mejor `No aplica` más un criterio de cierre automático.

### 2026-12-01T23:31Z · sityos-agents
- Ejecución: ceo-run-20261201T233124Z · ceo-system 0.5.7 · tomasribes/sityos-agents
- Creados:
  - Milestone `KR4.2 — Eventos y métricas mínimas` (2026-12-15).
  - DEV-84 (KR4.2, High). Añade la línea `- Métricas: estado=<ok|error> · inicio · fin · tokens_*=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado` en el paso 4 de **Publicar el log** de ceo-run, dispatch y live-verify. `inicio` se toma antes del primer paso. Lleva el README en un commit aparte y sube un patch de versión. Cubre H08.
  - DEV-85 (KR3.3, Medium, related con DEV-82). Quita DDEV de `sityos-drupal` y `sityos-devops`, cambia `branches: [main]` a `master` en el ejemplo de despliegue y corrige la línea de `/content-page` en el README. No toca el plugin. Cubre lo que queda de H12.
- Descartados y motivo:
  - Métricas de `/ceo-system:review`: no escribe en el log, y elegir dónde registrarlas es decisión del dueño (H06).
  - Medir los tokens de verdad: KR4.2 admite `null` con motivo y ningún fichero lee hoy el consumo.
  - Bloque *Comandos frecuentes* y ejemplos `doctl` de las skills: fuera de KR3.3.
  - No queda más trabajo en los Active milestones.
- Preguntas abiertas:
  1. Dónde registra `review` sus métricas: (a) entrada en el log, recomendada · (b) línea en el comentario del revisor en el PR · (c) fuera de KR4.2 este periodo.
  2. DEV-69 sigue esperando la confirmación del dueño.
- Lecciones:
  1. La dependencia de KR4.2 con KR2.5 ya está resuelta (KR2.5 en Done), pero el doctor no fijó ningún "resultado estructurado por ejecución". El formato de las métricas lo decide el issue de KR4.2, apoyándose en las líneas `Ejecución`/`Errores` que ya existen.
  2. Los fuera de alcance que reportan los agentes de dev en issues Done, como `/content-page` en el README de DEV-82, son trabajo listo para meter en el siguiente issue del mismo KR.
  3. Esta ejecución tampoco tuvo Glob ni Grep. Comprobé con Read que los ficheros existen, y que `sityos-frontend` y `sityos-content` no mencionan DDEV.
  4. En `save_issue`, no escapes las comillas dentro de los criterios: Linear guarda las barras invertidas tal cual.
- Errores: ninguno

### 2026-12-03 01:04 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261203T010810Z · ceo-system 0.5.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@be2bc35
- Lanzados:
  - DEV-91 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/65
  - DEV-85 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/64
- Descartados y motivo: DEV-84 · blockedBy DEV-91 (Ready)
- Lecciones: Ninguna
- Errores: ninguno

### 2026-12-03 01:37 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261203T013800Z · ceo-system 0.5.7 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 0/3) · base develop@1c7291a
- Lanzados: ninguno
- Descartados y motivo: DEV-91 · PR abierto (#65) y rama remota existente · DEV-84 · blockedBy DEV-91 (Ready)
- Lecciones: DEV-91 pasó de Human review a Ready a las 01:37 con el PR #65 abierto; según linear-conventions, pedir cambios lo devuelve a In Progress. En Ready, ningún dispatch lo relanza mientras exista la rama.
- Errores: ninguno

### 2026-12-03 01:39 UTC · sityos-agents · dispatch
- Ejecución: dispatch-20261203T013943Z · ceo-system 0.5.7 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 0/3) · base develop@1c7291a
- Lanzados: ninguno
- Descartados y motivo: DEV-91 · PR abierto (#65) y rama remota existente
- Lecciones: dispatch pedido para DEV-91, que está en Ready con el PR #65 abierto. El dispatcher no relanza un issue con PR abierto o rama remota: para rehacerlo, el dueño cierra el PR y borra la rama, o lo mueve a In Progress y pide los cambios en el PR.
- Errores: ninguno

### 2026-12-03T01:53Z · sityos-agents · live-verify
- Ejecución: ceo-run-20261203T015803Z · ceo-system 0.5.7 · tomasribes/sityos-agents
- Done: DEV-85 (PR #64, merge 1c7291a) y DEV-91 (PR #65, merge edd809b). Ambos están en master y contenidos en el run 47015186501 de ci.yml (success, e87c6d7, 2026-12-03T01:52Z). Los dos tenían "No aplica: marketplace local", así que bastó el deploy confirmado. Para DEV-85 comprobé además que los dos `grep` salen vacíos en el árbol. Para DEV-91, que `commands/goals.md` existe.
- Blocked y motivo: ninguno.
- Pendientes: DEV-69 sigue en Pending live con `needs-human`, esperando respuesta del dueño. No hay `rollback_workflow` configurado.
- Lecciones: ninguna.

### 2026-12-03T01:57Z · sityos-agents
- Ejecución: ceo-run-20261203T015803Z · ceo-system 0.5.7 · tomasribes/sityos-agents
- Creados:
  - DEV-92 (KR2.9, Medium, blocked by DEV-84, related DEV-91). En el paso 5.3 de `commands/goals.md`, el worktree con commits sin publicar se reutiliza si su rama ya tuvo un PR fusionado o cerrado. Un PR de goals abierto detiene el comando. El motivo del paso 5.4 incluye `git switch <base> && git pull --ff-only`. Lleva el README en un commit aparte y sube un patch de versión.
  - Milestone `KR2.10 — Arquitecto de soluciones` (2026-12-19).
  - DEV-93 (KR2.10, High, blocked by DEV-92). Crea `agents/architect.md`:
    - Write/Edit solo sobre `docs/architecture/**`.
    - Formato de diseño propio: Contexto, Componentes, Ficheros, Riesgos, Alternativas descartadas y Decisión, más Partición en modo `kr`.
    - Modo `issue`: deja el diseño en un comentario y mueve el issue de Ready a Human review.
    - Modo `kr`: escribe el documento y abre un PR según `pr-contract`.
    - En linear-conventions: rol `architect`, label `needs-architecture` fuera del grupo `flag` y dos transiciones nuevas.
    - Sube un minor de versión.
  - DEV-94 (KR2.10, High, blocked by DEV-93 y DEV-84). Dispatch enruta `needs-architecture` (con `Modo: issue`) y `role architect` (con `Modo: kr`) a `agents.architect`. El doctor acepta el rol `architect` sin aviso. Añade dos casos en línea en `ceo-doctor.test.sh` y sube un patch de versión.
- Descartados y motivo:
  - KR2.10 parte 3 (`agents/ceo.md` crea el issue por KR): tope de 3.
  - KR2.4, KR4.1 y KR3.2: van después en el orden de Active milestones.
  - Avisar en el doctor si falta `agents.architect`: es opcional por repo y daría ruido en los consumidores.
- Preguntas abiertas: ninguna nueva. Quedan como tareas del dueño crear los labels `architect` (grupo role) y `needs-architecture` (sin grupo), añadir `agents.architect` a `.ceo/config.yml`, confirmar DEV-69 y hacer la sesión real de `/ceo-system:goals`.
- Lecciones:
  1. Los hallazgos menores que el dueño pide corregir en un comentario pueden quedar sin hacer si el PR se fusiona igual (DEV-91). Hay que leer los comentarios de los issues Done recientes y convertir esos hallazgos en un issue del mismo KR.
  2. Un label que tiene que enrutar un issue y no pararlo (`needs-architecture`) no puede ir en el grupo `flag`, porque ese grupo saca el issue de la cola del dispatcher. Hay que decidir el grupo de un label nuevo en el mismo issue que lo introduce.
  3. El CEO no puede crear labels en Linear. Los labels nuevos que exige un KR son tareas del dueño y hay que nombrarlas en el status update.
  4. Esta ejecución tampoco tuvo Glob ni Grep, así que comprobé con Read que los ficheros existen.
- Errores: ninguno

### 2026-12-03T02:09Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T020940Z · ceo-system 0.5.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@0818d4b
- Lanzados: DEV-84 → dev-plugin · In Review · PR #68
- Descartados y motivo: DEV-92 · blockedBy DEV-84 (Ready) · DEV-93 · blockedBy DEV-92 (Ready) · DEV-94 · blockedBy DEV-93 y DEV-84 (Ready)
- Lecciones: la cadena DEV-84 → DEV-92 → DEV-93 → DEV-94 deja un hueco libre sin usar en cada dispatch; KR2.10 (2026-12-19) depende de fusionar cada PR antes del siguiente dispatch.
- Errores: ninguno

### 2026-12-03T02:19Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T022139Z · ceo-system 0.6.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@17d2761
- Lanzados: DEV-92 → dev-plugin · In Review · PR #69
- Descartados y motivo: DEV-93 · blockedBy DEV-92 (Ready) · DEV-94 · blockedBy DEV-93 (Ready)
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-03T02:19:17Z · fin=2026-12-03T02:21:46Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T02:26Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T022948Z · ceo-system 0.6.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@db50f1e
- Lanzados: DEV-93 → dev-plugin · In Review · PR #70
- Descartados y motivo: DEV-94 · blockedBy DEV-93 (Ready)
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-03T02:26:19Z · fin=2026-12-03T02:29:56Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T02:38Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T023823Z · ceo-system 0.6.1 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 0/3) · base develop@db50f1e
- Lanzados: ninguno
- Descartados y motivo: DEV-94 · blockedBy DEV-93 (In Progress, PR #70 abierto)
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-03T02:38:13Z · fin=2026-12-03T02:38:31Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T02:45Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T024840Z · ceo-system 0.6.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@b87f91d
- Lanzados: DEV-94 → dev-plugin · In Review · PR #71
- Descartados y motivo: ninguno
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-03T02:45:32Z · fin=2026-12-03T02:48:48Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T03:05Z · Sityos Agents · live-verify
- Ejecución: ceo-run-20261203T030823Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Done: DEV-94 (PR #71, 03fbac0), DEV-93 (PR #70, b87f91d), DEV-92 (PR #69, db50f1e), DEV-84 (PR #68, 17d2761). Los cuatro están en master, y el run 47023382840 de ci.yml (ec3f797, 2026-12-03T02:53Z, success) los contiene (compare = ahead). Su sección de verificación dice "No aplica: marketplace local", así que bastó con el deploy confirmado. DEV-69 (PR #42, 2599ad3): contenido en el run 46669864279 de ci.yml (e733cc5, 2026-12-01T14:39Z). El dueño confirmó en un comentario del 2026-12-03T02:14Z que la línea `Ejecución` muestra una sola versión (`ceo-system 0.5.7`).
- Blocked y motivo: ninguno.
- Pendientes: ninguno. No hay `rollback_workflow` en la config.
- Lecciones: la sección "Verificación en producción" de DEV-69 pedía un check que ningún verificador puede hacer desde fuera: leer el log de un repo consumidor. Eso lo dejó semanas en Pending live con `needs-human`. Los issues que cambian instrucciones del plugin deberían escribir `No aplica` o dar un check observable en `master`. Aparte de eso, `live.url` apunta a un repo privado y no se puede consultar con curl, así que todos los checks fueron `gh` más CI.

### 2026-12-03T03:08Z · sityos-agents
- Ejecución: ceo-run-20261203T030823Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Creados:
  - Milestone `KR2.4 — Verificación por artefacto activo` (2026-12-23).
  - DEV-95 (KR2.10, High, related DEV-93 y DEV-94). Arregla dos cosas:
    - En `architect.md` §4.1 separa "para sin mover el issue" (no está en Ready o no tiene el label `architect`) de "mueve a Blocked" (solo desde Ready).
    - La relectura de `dispatch.md` descarta con `cambió antes de lanzar (needs-architecture)` un issue elegido por su `role` que ha ganado el label `needs-architecture`.
    - Lleva el README en un commit aparte y sube un patch de versión.
  - DEV-96 (KR2.10, High, blocked by DEV-95). Añade a `ceo.md` el paso **Arquitectura por KR**:
    - Se aplica si existe `agents.architect`, el KR no tiene ningún issue y goals.md no lo exime.
    - Sin `docs/architecture/<KR>.md`, el CEO crea un único issue `Diseñar la arquitectura de <KR>`. Con el documento, crea los issues copiando su `Partición`.
  - DEV-97 (KR2.4 parte H14, Medium, blocked by DEV-96). Primera línea `<!-- ceo-verify result=<PASS|FAIL|PENDING_OWNER|ERROR> issue merge run -->` en cada comentario del verificador. CEO (paso 2) y PM (Atascado) leen la marca en vez del texto `**Verificación en producción** · FAIL`.
- Descartados y motivo:
  - KR2.4 parte H10 (modos `live-http`/`ci-only`/`manual` y artefacto activo), KR4.1 y KR3.2: tope de 3 y orden de Active milestones.
  - Issue de arquitectura por KR para KR2.4, KR4.1 y KR3.2: regla 5 de goals.md (no retroactivo para el lote 2).
  - Métrica de KR2.9 y prueba de KR2.10: son tareas del dueño, no issues.
- Preguntas abiertas: ninguna.
- Lecciones:
  1. Lo que el dueño pide en un comentario que se trate "en el próximo ceo-run" (DEV-93) va primero en el lote, por delante del trabajo nuevo del mismo KR.
  2. Un hallazgo menor del reviewer en un issue del mismo KR y en ficheros cercanos (DEV-94) puede ir en el mismo issue que el importante si los dos juntos no pasan de unas 40 líneas. Así no se gasta otro hueco de la cadena de versión.
  3. Antes de fijar el formato de un contrato nuevo, contrasta el texto que emite el productor con el que busca el consumidor. Los comentarios del verificador en Linear confirmaron el desajuste de H14 (`**Verificación en producción · <fecha>** · FAIL` frente a `**Verificación en producción** · FAIL`).
  4. Esta ejecución tampoco tuvo Glob ni Grep, así que la existencia de los ficheros se comprobó con Read.
- Métricas: estado=ok · inicio=2026-12-03T03:03:35Z · fin=2026-12-03T03:08:24Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T03:11Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T031143Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@f612603
- Lanzados: DEV-95 → dev-plugin · In Review · PR #75
- Descartados y motivo: DEV-96 · blockedBy DEV-95 (Ready, no Done ni Pending live)
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-03T03:09:22Z · fin=2026-12-03T03:11:43Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T03:19Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T031901Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@68010e8
- Lanzados: DEV-96 → dev-plugin · In Review · PR #76
- Descartados y motivo: ninguno
- Lecciones: el primer criterio de aceptación de DEV-96 ("solo KR sin ningún issue") impedía crear los issues desde la Partición; el agente lo amplió al KR cuyo único issue es el de arquitectura y lo marcó en Riesgos para el dueño. Al redactar criterios de pasos en cadena, contemplar el estado intermedio.
- Métricas: estado=ok · inicio=2026-12-03T03:16:31Z · fin=2026-12-03T03:19:02Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T03:27Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T032703Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@165c4a3
- Lanzados: DEV-97 → dev-plugin · In Review · PR #77
- Descartados y motivo: ninguno
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-03T03:24:46Z · fin=2026-12-03T03:27:04Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03 · sityos-agents · live-verify
- Ejecución: ceo-run-20261203T033717Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Done: DEV-95 (merge 68010e8), DEV-96 (merge 165c4a3), DEV-97 (merge e34b4b6). Run 47028392590 de `ci.yml` en 79bbc60.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: Ninguna.

### 2026-12-03T03:37Z · sityos-agents
- Ejecución: ceo-run-20261203T033717Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Creados:
  - DEV-98 (KR2.10, High, related con DEV-96 y DEV-95). El paso 6 de `ceo.md` se aplica a un KR sin issues o con un issue `architect` en cualquier estado.
    - Un elemento de la Partición ya creado se reconoce porque su título coincide exactamente con el de un issue del milestone.
    - `Blocked by` se traduce también entre ejecuciones distintas.
    - Se corrige la línea de `architect.md` §4.1 que contradecía a §4.4, y `linear-conventions` gana la fila `In Progress → Blocked` para el arquitecto en modo kr.
    - Lleva el README en un commit aparte y sube un patch de versión.
  - DEV-99 (KR2.4 H10, High, blocked by DEV-98, related con DEV-97). En `verifier.md`:
    - Lee `live.mode`, que vale `live-http` por defecto.
    - El artefacto activo es el run `success` más reciente de `deploy_workflow`, siempre que no haya un rollback posterior.
    - `ci-only` no hace peticiones a `live.url`, y `manual` siempre termina en `PENDING_OWNER`.
    - La marca suma `mode` y `sha`, y la plantilla humana incluye el caso `ERROR`.
    - Lleva el README en un commit aparte y sube un patch de versión.
  - DEV-100 (KR2.4, Medium, blocked by DEV-99). `ceo-doctor.sh` valida `live.mode` y las claves que exige cada modo.
    - Sin bloque `live` no imprime nada. Si falta el modo da WARN; si el modo no existe o falta una clave da ERROR.
    - Cinco casos en línea en el test, sin fixtures nuevas.
- Descartados y motivo:
  - KR3.2 y KR4.1, por el tope de 3 y el orden de los Active milestones. KR4.1 además va después de KR2.4.
  - El issue de arquitectura por KR para KR4.1 y KR3.2: la regla 5 de goals.md dice que no es retroactivo para el lote 2.
  - La config `live` de AI-Automation y la de este repo: van en el proyecto Sityos-AI y en manos del dueño, en zona human_only.
- Preguntas abiertas: ninguna.
- Lecciones:
  1. Los hallazgos "importantes" de review-code en issues que se fusionan igual (DEV-96) son trabajo del mismo KR. Van primero en el siguiente lote, por delante del trabajo nuevo.
  2. Si un contrato nuevo se lee con un valor por defecto (`live.mode` ausente = `live-http`), los consumidores actuales no se rompen y el doctor puede avisar con WARN en vez de ERROR. Antes de fijar el criterio del test hay que comprobar qué fixtures traen el bloque (`valid.yml` no lo trae y `ai-automation.yml` sí).
  3. Los tres issues de este lote suben la versión del plugin y forman una cadena. Para el siguiente lote conviene incluir KR3.2, que no toca el plugin y puede ir en paralelo.
  4. Esta ejecución tampoco tuvo Glob ni Grep, así que comprobé con Read que los ficheros existen.
- Métricas: estado=ok · inicio=2026-12-03T03:32:34Z · fin=2026-12-03T03:37:23Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T09:35Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T093539Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@6d8ad93
- Lanzados: DEV-98 → dev-plugin · In Review · PR #79
- Descartados y motivo: DEV-100 · blockedBy DEV-99 (Proposed)
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-03T09:33:17Z · fin=2026-12-03T09:35:47Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T09:45Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T094517Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 1/3) · base develop@6d8ad93
- Lanzados: ninguno
- Descartados y motivo: DEV-99 · blockedBy DEV-98 (Human review) · DEV-100 · blockedBy DEV-99 (Ready)
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-03T09:44:59Z · fin=2026-12-03T09:45:18Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T09:51Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T095334Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@9625ee9
- Lanzados: DEV-99 → dev-plugin · In Review · PR #80
- Descartados y motivo: DEV-100 · blockedBy DEV-99 (Ready)
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-03T09:50:59Z · fin=2026-12-03T09:53:35Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T10:09Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T101218Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@8cdda3f
- Lanzados: DEV-100 → dev-plugin · In Review · PR #81
- Descartados y motivo: ninguno
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-03T10:09:25Z · fin=2026-12-03T10:12:20Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T10:21:23Z · Sityos Agents · live-verify
- Ejecución: ceo-run-20261203T102644Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Done: DEV-98, DEV-99 y DEV-100.
  - PR #79, #80 y #81, fusionados en `develop` con los commits 9625ee9, 8cdda3f y 7be8795.
  - Los tres commits están en `master`: el compare con `master` da `ahead`.
  - El run 47085147803 de `ci.yml` en `master` (headSha 09454a7, 2026-12-03T10:21:00Z) terminó con success y contiene los tres commits.
  - La config no define `rollback_workflow`, así que no hay reversión que comprobar.
  - Los tres issues tienen `No aplica: marketplace local`, y el deploy confirmado basta.
  - Cada issue tiene su comentario `ceo-verify result=PASS`.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: este repo no tiene web pública (`live.url` apunta al repo privado), así que todo se cierra por el run de `ci.yml` y el `No aplica`.
  - DEV-99 añade `live.mode` y los campos `mode` y `sha` a la marca. Este verificador aún no los usa: la marca de los comentarios lleva solo `result`, `issue`, `merge` y `run`.
  - DEV-99 propone añadir `mode: ci-only` al bloque `live` de `.ceo/config.yml` de este repo. Lo hace el dueño: sin esa clave el modo sigue siendo `live-http`, y DEV-100 hará que el doctor avise con `WARN` de que falta.

### 2026-12-03T10:26Z · sityos-agents
- Ejecución: ceo-run-20261203T102644Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Creados:
  - Milestones `KR4.1 — Evals del plugin` y `KR3.2 — Global < 200 líneas`, los dos con fecha 2026-12-31.
  - DEV-101 (KR4.1, High, `needs-architecture`): crea `plugins/ceo-system/evals/` con tres casos (`pausa-ceo-run`, `dispatch-rol-ausente`, `dispatch-needs-architecture`).
    - Solo graders deterministas, con mocks versionados. Las evals no entran en `ci.yml`.
    - Ejecución de prueba: `--ablation none --runs 1 --max-cost-usd 3`.
    - Excluye `evals/results/` en `.gitignore`, lleva el README `### Evals` en un commit aparte y sube un patch de versión.
    - El diseño decide cómo se simula Linear.
  - DEV-102 (KR3.2, Medium): mueve los estándares por lenguaje a `global/rules/{drupal-php,scss,python,typescript}.md` con `paths`.
    - El inventario, STACK y la marca pasan a `global/references/` sin `@`.
    - `--link-claude-md` enlaza las reglas en `~/.claude/rules/`. README y AGENTS.md se actualizan y no sube versión.
- Descartados y motivo:
  - La parte 2 de KR4.1 espera al diseño de DEV-101.
  - El issue de arquitectura por KR para KR4.1 y KR3.2: regla 5 de goals.md (no retroactivo para el lote 2).
  - Los hallazgos menores de DEV-98 (un `Blocked by` que apunta a un elemento Canceled) y de DEV-100 (el caso `valid` no fija la ausencia de `OK live`): no tienen impacto.
- Preguntas abiertas: ninguna. Al dueño le quedan las medidas de KR2.9 y KR2.10 y, si quiere, `live.mode: ci-only` en `.ceo/config.yml`.
- Lecciones:
  1. Antes de fijar la herramienta de medida de un KR (`claude plugin eval`), lee su documentación. Los mocks solo sustituyen servidores MCP que declara el plugin, y los conectores claude.ai no se cargan en una ejecución de evals. Eso convierte KR4.1 en un problema de diseño.
  2. Un KR que la regla 5 exime del documento por KR puede pasar por el arquitecto en modo issue con `needs-architecture`. Así se resuelve la incertidumbre técnica sin preguntar al dueño, y además sirve como prueba de KR2.10.
  3. Un import `@` en CLAUDE.md no reduce contexto. Para bajar líneas, usa reglas con `paths` o referencias sin import.
  4. Este agente sigue sin Glob ni Grep. La existencia de ficheros se comprobó con Read, y la documentación con WebFetch.
- Métricas: estado=ok · inicio=2026-12-03T10:21:23Z · fin=2026-12-03T10:27:03Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T10:29:30Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T103240Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@a38dbb7
- Lanzados:
  - DEV-101 → ceo-system:architect (Modo: issue) · Human review · sin PR (diseño en comentario; el arquitecto pide al dueño que elija A o B: Linear y `gh` no se pueden simular en las evals de dispatch)
  - DEV-102 → dev-plugin · In Review · PR #83 (la rama contiene la base a38dbb7)
- Descartados y motivo: ninguno
- Lecciones: Ninguna en el arranque. DEV-101 es la primera prueba real del arquitecto en modo issue (medida de KR2.10).
- Métricas: estado=ok · inicio=2026-12-03T10:29:30Z · fin=2026-12-03T10:32:47Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T10:40:51Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T104357Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 1/3) · base develop@a38dbb7
- Lanzados:
  - DEV-101 → ceo-system:architect (Modo: issue) · Human review · sin PR (diseño revisado con la opción B que eligió el dueño; sustituye al anterior)
- Descartados y motivo: ninguno
- Lecciones: El dueño devolvió DEV-101 a Ready con `needs-architecture` puesto tras contestar al diseño, así que dispatch relanzó al arquitecto en vez de al dev. Para pasar al dev, el dueño quita el label. Para pedir un diseño revisado, el contrato del arquitecto debería contemplar el caso explícitamente: ahora lo resolvió por su cuenta.
- Métricas: estado=ok · inicio=2026-12-03T10:40:51Z · fin=2026-12-03T10:43:57Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T11:17:31Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T111913Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 1/3) · base develop@a38dbb7
- Lanzados:
  - DEV-101 → ceo-system:architect (Modo: issue) · Human review · sin PR (diseño final; recoge las respuestas del dueño de las 11:16 y no deja preguntas abiertas)
- Descartados y motivo: ninguno
- Lecciones: Tercera vuelta de DEV-101 por el arquitecto, porque el dueño lo devuelve a Ready sin quitar `needs-architecture`. El ciclo pregunta → respuesta → Ready funciona como rediseño, pero no está en el contrato. O se documenta, o el dueño quita el label al aprobar.
- Métricas: estado=ok · inicio=2026-12-03T11:17:31Z · fin=2026-12-03T11:19:13Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-03T11:20:22Z · sityos-agents · dispatch
- Ejecución: dispatch-20261203T112732Z · ceo-system 0.7.1 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 1/3) · base develop@a38dbb7
- Lanzados:
  - DEV-101 → dev-plugin · In Review · PR #84 (la rama contiene la base a38dbb7; versión 0.7.8; la suite de evals no se ha ejecutado: el criterio 4 lo ejecuta el dueño en Human review)
- Descartados y motivo: ninguno
- Lecciones: El aislamiento del worktree del agente rechaza cualquier comando que contenga `eval`, incluido `claude plugin eval --help`. Un dev agent no puede ejecutar la medida de KR4.1; la ejecuta siempre el dueño.
- Métricas: estado=ok · inicio=2026-12-03T11:20:22Z · fin=2026-12-03T11:27:39Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-04 · Sityos Agents · live-verify
- Ejecución: ceo-run-20261204T154948Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Done: DEV-102 (PR #83, merge 33dc832) y DEV-101 (PR #84, merge 598d52e). Ambos merges están en `master` (`compare` da `ahead`). El run 47368001317 de `ci.yml` en `master` (success, artefacto 51983f7, 2026-12-04T15:43:40Z) los contiene. `.ceo/config.yml` no define `rollback_workflow`. El modo es `live-http` por defecto, y los dos issues dicen "No aplica: marketplace local", así que bastó el artefacto activo sin peticiones a `live.url`.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: la sección "Verificación en producción" de DEV-101 y DEV-102 dice "No aplica". Con ese texto el verificador no comprueba criterios que dependen del dueño, como la ejecución de `run.sh` en DEV-101 o el instalador en DEV-102. Esos criterios deberían quedar en un check aparte, por ejemplo como `needs-human`, antes de pasar a Pending live. `config.yml` mantiene `live.url` apuntando a un repo privado y no define `live.mode`. Convendría fijar `live.mode: ci-only` para que el modo sea explícito.

### 2026-12-04T15:49Z · sityos-agents
- Ejecución: ceo-run-20261204T154948Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Creados:
  - DEV-117 (KR2.10, High). Cambia `architect.md` §3 paso 2:
    - Si el último `🤖 architect · Diseño` no tiene ninguna respuesta posterior sin `🤖`, el arquitecto pasa al paso 4.
    - Si la tiene, publica un diseño nuevo con la línea `Revisión: sustituye al diseño del <fecha>…`.
    - Incluye la viñeta README `Modo: issue` en un commit aparte y sube un patch de versión.
  - DEV-118 (KR4.1, High, blocked by DEV-117, related DEV-101). Añade dos casos:
    - `dispatch-lock-huerfano`: mide la "reserva caducada" con el contrato vigente, sin caducidad, porque eso es KR2.7.
    - `review-head-cambiado`: lo mide en el lanzador `review.md`, porque review-code usa el conector, que no carga en las evals.
    - `gh` simulado lee respuestas por caso en `.eval/gh/<a1>-<a2>.json` y les aplica `jq -r` si la llamada trae `--jq`.
    - Prerrequisito del dueño: ejecutar `run.sh` con los tres casos de DEV-101.
  - DEV-119 (KR4.1, Medium, `needs-architecture`, blocked by DEV-118, related DEV-99/DEV-101): casos de artefacto activo y rollback de live-verify. Lo que tiene que resolver el diseño es que el verificador solo tiene el conector `mcp__claude_ai_Linear__*` en `tools:`.
- Descartados y motivo:
  - Issue de arquitectura por KR: los milestones activos ya tienen issues y la regla 5 no es retroactiva.
  - Medidas de KR2.9 y KR2.10 e instalación de las reglas de DEV-102: tareas del dueño.
  - Hallazgo sin verificar de `allowed_tools` en DEV-101: se queda como prerrequisito del dueño (`run.sh`). Si falla, sale un Bug que va antes que DEV-118.
- Preguntas abiertas: ninguna nueva que bloquee. Pendiente del dueño: ejecutar `run.sh` y `--link-claude-md`, y activar el siguiente KR, porque el lote 2 ya está planificado entero.
- Lecciones:
  1. Una lección que se repite en el log de dispatch y contradice un contrato (el arquitecto republicó el diseño en contra de su §3.2) es deuda que ya causó un fallo. Va en un issue del KR del contrato, no en otra lección.
  2. Las evals solo ven el servidor `linear` del plugin. Un caso que pasa por un subagente con el conector en `tools:` (verifier, review-code) es un problema de diseño, así que va con `needs-architecture`. Si el contrato está en el comando lanzador, se mide ahí sin diseño.
  3. Antes de ampliar una suite cuyo primer run lo debe hacer el dueño, ese run va como prerrequisito del issue siguiente. Si no, cualquier fallo de base se multiplica.
  4. Esta ejecución tampoco tuvo Glob ni Grep, así que la existencia de los ficheros se comprobó con Read.
- Métricas: estado=ok · inicio=2026-12-04T15:44:47Z · fin=2026-12-04T15:49:52Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-04T15:51Z · sityos-agents · dispatch
- Ejecución: dispatch-20261204T155341Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@8113db4
- Lanzados: DEV-117 → dev-plugin · In Review · PR #86
- Descartados y motivo: ninguno
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-04T15:51:15Z · fin=2026-12-04T15:53:52Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-04T15:59Z · sityos-agents · dispatch
- Ejecución: dispatch-20261204T160417Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@bde8a2f
- Lanzados: DEV-118 → dev-plugin · In Review · PR #87
- Descartados y motivo: DEV-119 · blockedBy DEV-118 (Ready)
- Lecciones: Al enlazar el PR, la integración GitHub de Linear devolvió DEV-118 de In Review a In Progress 0,7 s después de que el agente lo moviera. Un `save_issue` con el nombre del estado no se aplicó y otro con el ID sí. El agente tuvo que releer y repetir el cambio. Además, el aislamiento del worktree impide `git init` fuera de él, así que los `scaffold.sh` nuevos de las evals solo se prueban con el `run.sh` del dueño. Ese `run.sh` sigue sin ejecutarse, y el prerrequisito que puso el CEO no frenó el lanzamiento porque el dispatcher no comprueba prerrequisitos del dueño.
- Métricas: estado=ok · inicio=2026-12-04T15:59:21Z · fin=2026-12-04T16:04:29Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-04T16:21Z · sityos-agents · dispatch
- Ejecución: dispatch-20261204T162138Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 0/3) · base develop@bde8a2f
- Lanzados: ninguno
- Descartados y motivo: DEV-119 · blockedBy DEV-118 (In Progress)
- Lecciones: review-code dejó DEV-118 en Human review y ahora el issue está en In Progress con el PR #87 abierto. Puede que sea un cambio pedido por el dueño o la integración GitHub de Linear al recibir el comentario de revisión. No lo he comprobado.
- Métricas: estado=ok · inicio=2026-12-04T16:21:10Z · fin=2026-12-04T16:21:40Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-04T16:31Z · sityos-agents · dispatch
- Ejecución: dispatch-20261204T163522Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@e4b43b1
- Lanzados: DEV-119 → ceo-system:architect (Modo: issue) · Human review · sin PR
- Descartados y motivo: ninguno
- Lecciones: El worktree aislado del arquitecto arrancó en 51983f7, el artefacto de master, en vez de en la base fijada e4b43b1. El arquitecto lo vio y leyó la base con `git show`/`git archive`. En modo issue no hay rama que comprobar en 4b, así que un arranque desde master solo se detecta si el agente lo comprueba. El diseño deja tres preguntas al dueño: añadir las herramientas de Linear del plugin a `tools:` del verificador, el formato de la línea de pendientes y el prefijo real de esas herramientas.
- Métricas: estado=ok · inicio=2026-12-04T16:31:26Z · fin=2026-12-04T16:35:23Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T16:51:16Z · sityos-agents · dispatch
- Ejecución: dispatch-20261209T165312Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@f183c56
- Lanzados: DEV-119 → ceo-system:architect (Modo: issue) · Human review · sin PR
- Descartados y motivo: ninguno
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-09T16:51:16Z · fin=2026-12-09T16:53:20Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T17:09:42Z · sityos-agents · dispatch
- Ejecución: dispatch-20261209T171528Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@f183c56
- Lanzados: DEV-119 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/89
- Descartados y motivo: ninguno
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-09T17:09:42Z · fin=2026-12-09T17:15:30Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T17:39:43Z · sityos-agents · dispatch
- Ejecución: dispatch-20261209T174006Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 0/3) · base develop@f183c56
- Lanzados: ninguno
- Descartados y motivo: DEV-119 · PR abierto (#89) y rama remota sito/dev-119-anadir-a-las-evals-la-seleccion-de-artefacto-y
- Lecciones: DEV-119 está en Ready con su PR #89 abierto: el estado en Linear no refleja el PR (lo esperado es Human review o In Progress)
- Métricas: estado=ok · inicio=2026-12-09T17:39:43Z · fin=2026-12-09T17:40:07Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T17:40:51Z · sityos-agents · dispatch
- Ejecución: dispatch-20261209T174111Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 1 (PRs abiertos 1/2 · en revisión 0/3) · base develop@f183c56
- Lanzados: ninguno
- Descartados y motivo: ninguno
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-09T17:40:51Z · fin=2026-12-09T17:41:12Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T18:00:13Z · Sityos Agents · live-verify
- Ejecución: ceo-run-20261209T180303Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Done: DEV-117 (merge bde8a2f), DEV-118 (merge e4b43b1), DEV-119 (merge b0fb1ef). Los tres PRs (#86, #87, #89) están MERGED en develop. Los tres merges están en master y en el artefacto activo: run 48368182898 de ci.yml, headSha 6e514da, 2026-12-09T17:58Z, job gate en success. El compare de cada merge contra master y contra 6e514da dio `ahead`. Los tres issues dicen "No aplica: marketplace local", así que bastaba el artefacto activo. Comentarios con `result=PASS`.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: `live.mode` no está en `.ceo/config.yml`, así que se aplicó `live-http` por defecto. Como los tres checks eran "No aplica", no se hizo ninguna petición a `live.url`, que además es un repo privado y no se puede consultar con curl. Conviene declarar `live.mode: ci-only` en el config. No hay `rollback_workflow`, así que no se comprobó rollback.

### 2026-12-09T18:00Z · sityos-agents
- Ejecución: ceo-run-20261209T180303Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Creados: DEV-133 (KR4.1, Medium, L0, related DEV-118 y DEV-119). Añade `evals/run.sh`, `evals/bin/gh`, `evals/scaffold/*.sh` y `evals/*/scaffold.sh` a los pasos `bash -n` y `Shellcheck (errors only)` de `ci.yml`, y actualiza el bloque de shellcheck de `AGENTS.md`. Sube la versión solo si shellcheck obliga a corregir scripts del plugin. Zona human_only: `.github/**`. Cierra el criterio 5 de DEV-118, que quedó abierto al fusionar.
- Descartados y motivo:
  - Paso 6 de `commands/live-verify.md` ("tal cual"): depende de que el dueño vuelva a ejecutar los casos de DEV-119 sobre 68e2e36.
  - Arquitectura por KR: todos los milestones activos ya tienen issues y la regla 5 no es retroactiva.
  - Menor de DEV-117 (último párrafo de §3 de `architect.md`): no tiene impacto.
  - Tope `--max-cost-usd` de `run.sh`: nadie ha pedido cambiarlo.
  - `gate.commands`: es `.ceo/**` y lo cambia el dueño.
- Preguntas abiertas:
  1. Resultado de los casos de DEV-119 sobre 68e2e36.
  2. Activar el siguiente KR con `/ceo-system:goals`.
- Lecciones:
  1. Un hallazgo "importante" de review-code que no se arregló antes de fusionar (DEV-118, criterio 5) sigue siendo trabajo pendiente aunque el issue esté en Done. Hay que leer los comentarios de revisión de todos los Done del lote, no solo los del último.
  2. Un criterio de aceptación que depende de una ejecución del dueño (`run.sh`, shellcheck en local) se puede fusionar sin cumplir. Cuando CI puede hacer la comprobación, el criterio tiene que pedirla en CI.
  3. Con todo el lote en Done, mido cada KR contra su texto y su "Medido con" de goals.md. Las medidas que quedan son tareas del dueño y no generan issues.
  4. En esta ejecución tampoco tuve Glob ni Grep (ToolSearch no los encuentra). Comprobé con Read que los ficheros existen y conté las líneas de `global/CLAUDE.md` con Read y offset.
- Métricas: estado=ok · inicio=2026-12-09T18:00:13Z · fin=2026-12-09T18:03:07Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T18:07Z · sityos-agents · continuación
- Ejecución: ceo-run-20261209T180303Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Creados: DEV-134 (KR4.1, High, L0, Bug, related DEV-119). El paso 6 de `commands/live-verify.md` muestra el bloque `## Informe` del subagente tal cual, sin reformatear, resumir ni traducir. Sube un patch de versión. No toca el README ni los graders. El criterio de medida lo ejecuta el dueño: los dos casos de live-verify dan 1.00. Actualizado DEV-133: blocked by DEV-134, porque comparten los manifiestos de versión.
- Descartados y motivo: arreglar los graders en lugar del comando, porque el formato `<ID> (<motivo>)` ya está aprobado en el diseño de DEV-119.
- Preguntas abiertas: ninguna. El dueño confirmó que los casos siguen en 0.80 (opción b) y que activará el siguiente KR con `/ceo-system:goals`.
- Lecciones:
  1. Cuando un arreglo deja una segunda causa sin tocar porque queda fuera del diseño, y la medida sigue fallando, esa causa es el siguiente issue del KR.
  2. Si un issue nuevo desbloquea la medida de un KR y otro ya creado solo sube la versión de forma condicional, el que desbloquea la medida va primero en la cadena `blocked by`, aunque se haya creado después.
- Métricas: estado=ok · inicio=2026-12-09T18:00:13Z · fin=2026-12-09T18:07:39Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T18:08:05Z · sityos-agents · dispatch
- Ejecución: dispatch-20261209T180946Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@1f15957
- Lanzados: DEV-134 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/91
- Descartados y motivo: DEV-133 · blockedBy DEV-134 (Ready, no done ni live)
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-09T18:08:05Z · fin=2026-12-09T18:09:55Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T18:20:51Z · sityos-agents · dispatch
- Ejecución: dispatch-20261209T182331Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@b45bd63
- Lanzados: DEV-133 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/92
- Descartados y motivo: ninguno
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-09T18:20:51Z · fin=2026-12-09T18:23:38Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T19:49:23Z · Sityos Agents · live-verify
- Ejecución: ceo-run-20261209T195118Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Done: DEV-133 (PR #92, merge bf26d81) y DEV-134 (PR #91, merge b45bd63). Ambos están en master, que va `ahead` de cada merge commit. El artefacto activo es el run 48390316935 de ci.yml (success, 86238e9, 19:48:54Z), que también va `ahead` de ambos. Los dos issues dicen "No aplica: marketplace local", así que bastaba el artefacto activo. Comenté `result=PASS` en cada uno. Los dos quedaron en Done y Linear lo confirmó.
- Blocked y motivo: ninguno.
- Pendientes: ninguno. No hay `rollback_workflow` configurado.
- Lecciones: en `.ceo/config.yml` falta `live.mode`, así que usé `live-http` por defecto y puse `mode=live-http` en las marcas. Como no hay web pública, `ci-only` encaja mejor. Conviene que el dueño añada `live.mode: ci-only`. Además, la API de compare de GitHub dio un 500 transitorio una vez y lo resolví reintentando.

### 2026-12-09T19:51Z · sityos-agents
- Ejecución: ceo-run-20261209T195118Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Creados: ninguno. Publiqué el status update del project con el estado de cada KR activo.
- Descartados y motivo:
  - Trabajo nuevo: todos los milestones activos tienen sus issues en Done. Activar el siguiente lote le toca al dueño, según la regla 2 de goals.md.
  - Arquitectura por KR: ningún milestone activo está vacío y la regla 5 no es retroactiva.
  - El hallazgo menor de review-code en DEV-133 (AGENTS.md:54-55): no tiene impacto.
  - `live.mode` y las rutas de las evals en `gate.commands`: son `.ceo/**`, una zona human_only del dueño.
- Preguntas abiertas:
  1. Activar el siguiente lote con `/ceo-system:goals`. Esa sesión sirve también como medida de KR2.9.
  2. Resultado de las evals de live-verify sobre develop (medida de KR4.1 y DEV-134).
- Lecciones:
  1. Cuando el live-verify de arranque cierra lo último del lote y no quedan medidas que pueda hacer un agente, el ceo-run termina sin crear nada. La única salida útil es pedir al dueño que active el siguiente lote.
  2. goals.md sigue diciendo "DEV-91 ya en Ready" en Active milestones. La línea base va por detrás de Linear, así que el estado se mide en Linear y no en el texto de goals.md.
  3. Esta ejecución tampoco tuvo Glob ni Grep. Conté las líneas de `global/CLAUDE.md` con Read y offset.
- Métricas: estado=ok · inicio=2026-12-09T19:49:23Z · fin=2026-12-09T19:51:22Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T20:17:19Z · Sityos Agents · live-verify
- Ejecución: ceo-run-20261209T201920Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Done: ninguno.
- Blocked y motivo: ninguno.
- Pendientes: ninguno (0 issues en Pending live).
- Lecciones: Ninguna.

### 2026-12-09T20:17Z · sityos-agents
- Ejecución: ceo-run-20261209T201920Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Creados:
  - Milestones `KR1.4 — Instalador con preflight` y `KR2.11 — Agentes dev por stack`, con fecha 2026-12-31.
  - DEV-135 (KR1.4, High, L0, role architect). Pide `docs/architecture/KR1.4.md` con los siete entregables de H13, la prueba en un perfil temporal sin tocar `~/.claude` y la sección Partición.
  - DEV-136 (KR2.11, Medium, L0, role architect). Pide `docs/architecture/KR2.11.md` con el plugin `sityos-dev` y su versión aparte, `dev-drupal` y `dev-typescript` sobre `dev-protocol`, cómo los valida CI, cómo resuelven el doctor y dispatch `sityos-dev:<agente>`, y la sección Partición. El patrón tiene que servir también para KR2.12.
- Descartados y motivo:
  - Issues de implementación: el paso 6 no los permite hasta que exista el documento de cada KR.
  - El tercer hueco del tope queda libre: no hay más trabajo permitido.
  - `live.mode` en la config: es `.ceo/**`, una zona del dueño.
- Preguntas abiertas: ninguna nueva. El dueño tiene que aprobar DEV-135 y DEV-136.
- Lecciones:
  1. Cuando el dueño activa un lote nuevo, los milestones no existen en Linear. Hay que crearlos con `save_milestone` antes de aplicar el paso 6, que exige un milestone sin issues.
  2. Es el primer lote en el que el arquitecto por KR se aplica desde el principio (regla 5). Los dos documentos solo escriben en `docs/architecture/`, así que pueden ir en paralelo sin `blocked by`.
  3. Esta ejecución tampoco tuvo Glob ni Grep. Comprobé con Read que los ficheros existen.
- Métricas: estado=ok · inicio=2026-12-09T20:17:19Z · fin=2026-12-09T20:19:32Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T20:21:21Z · sityos-agents · dispatch
- Ejecución: dispatch-20261209T211256Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@f8bc7d9
- Lanzados:
  - DEV-135 → ceo-system:architect (Modo: kr) · In Review · https://github.com/tomasribes/sityos-agents/pull/96
  - DEV-136 → ceo-system:architect (Modo: kr) · In Review · https://github.com/tomasribes/sityos-agents/pull/97
- Descartados y motivo: ninguno
- Lecciones: los dos agentes se cortaron por el límite de uso de la API (HTTP 429) a mitad de ejecución. Se retomaron con SendMessage tras el reset y cada uno comprobó en Linear y git lo ya hecho antes de seguir, sin repetir pasos. Las dos ramas contienen la base fijada.
- Métricas: estado=ok · inicio=2026-12-09T20:21:21Z · fin=2026-12-09T21:13:04Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T21:21:45Z · Sityos Agents · live-verify
- Ejecución: ceo-run-20261209T212531Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Done: ninguno.
- Blocked y motivo: ninguno.
- Pendientes: DEV-135 y DEV-136, a la espera del merge `develop` → `master` por el dueño. Después harán falta un `ci.yml` verde en `master` y una nueva ejecución del verificador. Ambos tienen `No aplica: documento de diseño`, así que bastará el artefacto activo. Los dos tienen además comentarios del architect con preguntas abiertas de `### Decisión` para el dueño (no bloquean el cierre del issue).
- Lecciones: Ninguna.

### 2026-12-09T21:25Z · sityos-agents
- Ejecución: ceo-run-20261209T212531Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Creados:
  - DEV-137 (KR1.4, elemento 1, High, L0, `needs-human`): la prueba del instalador actual en un `HOME` temporal con un `claude` falso y un guard que sale con 99. El falso responde 0 a `mcp get` porque, si falla, el instalador actual aborta en `add-json` por `set -e` antes de la sección de attribution.
  - DEV-138 (KR2.11, elemento 1, Medium, L0): el plugin `sityos-dev` 0.1.0 con `dev-drupal` y `dev-typescript` y su entrada en el catálogo, sin subir la versión de ceo-system. Condición de parada: el dev tiene que citar la documentación que confirma que `skills:` admite skills de otro plugin.
  - DEV-139 (KR2.11, elemento 2, Medium, L0): `check-release-version.sh` recorre `plugins[]` con un prefijo de tag por plugin.
- Descartados y motivo:
  - KR1.4, elementos 2 a 9: dependen de la pregunta 1 y del elemento 1.
  - KR2.11, elementos 3 a 7: no caben en el tope de 3 y dependen de 1 y 2.
  - Di por aprobadas por la fusión las decisiones de diseño sin respuesta (`metadata.version`, colisiones con `--backup`).
- Preguntas abiertas:
  1. Si un agente puede ejecutar la prueba del instalador (DEV-137).
  2. Repos piloto de KR2.11.
  3. Versiones `npx` y repos que usan los MCP de KR1.4.
- Lecciones:
  1. El dueño fusiona el documento del arquitecto sin responder las preguntas de `### Decisión`. Si una pregunta bloquea el primer elemento de la Partición, ese issue nace con `needs-human` y la pregunta con opciones. Las que solo afectan a elementos posteriores se dejan en el status update.
  2. Antes de escribir los criterios de una prueba sobre un script existente, léelo entero. El `claude` falso "que falla" del diseño habría abortado el instalador actual antes del comportamiento que hay que probar.
  3. Un elemento de la Partición que cambia el catálogo antes de que se adapte `release-tag.yml` rompe el job de tags en master. Hay que avisarlo en el issue y en el status update para que el dueño ordene la fusión develop→master.
  4. Al crear varios elementos en un lote, prioriza los que pueden avanzar en paralelo frente a los que quedan aparcados en cadena (KR2.11, elementos 1 y 2, frente a KR1.4, elemento 2).
  5. Esta ejecución tampoco tuvo Glob ni Grep, así que la existencia de los ficheros se comprobó con Read.
- Métricas: estado=ok · inicio=2026-12-09T21:21:39Z · fin=2026-12-09T21:25:37Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T21:32:17Z · sityos-agents · dispatch
- Ejecución: dispatch-20261209T213733Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@a720886
- Lanzados:
  - DEV-138 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/100
  - DEV-139 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/99
- Descartados y motivo: ninguno
- Lecciones: shellcheck no está instalado en local, así que el criterio `shellcheck -S error` de DEV-139 solo se comprueba en el CI del PR. DEV-138 no encontró en la documentación una frase literal que confirme que un agente de plugin precarga skills de otro plugin: lo dedujo de tres fuentes y lo probó con un plugin desechable.
- Métricas: estado=ok · inicio=2026-12-09T21:32:00Z · fin=2026-12-09T21:37:42Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T21:50:11Z · Sityos Agents · live-verify
- Ejecución: ceo-run-20261209T215437Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Done: DEV-138, DEV-139, DEV-135, DEV-136.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: `.ceo/config.yml` no declara `live.mode`. Conviene fijar `mode: ci-only` en el bloque `live`, porque el repo no tiene web pública y la `url` es de GitHub, que no se puede consultar con curl.

### 2026-12-09T21:55Z · sityos-agents
- Ejecución: ceo-run-20261209T215437Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Creados:
  - DEV-140 (KR2.11, elemento 3, High, L0, Bug). `release-tag.yml` recorre `plugins[]` y busca cada entrada por nombre. Un tag existente se compara solo con `plugins/<name>` y con su entrada del catálogo. Si un plugin falla, los demás se etiquetan igual. `ci.yml` añade `Validate sityos-dev`. Blocked by DEV-138 y DEV-139.
  - DEV-141 (KR2.11, elemento 4, Medium, L0). El doctor resuelve `<plugin>:<agente>` en `$plugin_dir/../<plugin>/agents/`. Si no lo encuentra, da WARN "no comprobable". También da WARN si falta `"<plugin>@sityos-agents"` en settings. La fixture usa `sityos-dev:dev-drupal`, el agente real, en lugar de un `dev-fixture` que se publicaría con el plugin. Sube un patch de ceo-system. Blocked by DEV-138.
  - DEV-142 (KR1.4, elemento 2, Medium, L0). Paso `Installer tests` en `ci.yml`, el fichero de prueba en `bash -n` y el texto correspondiente en AGENTS.md. Blocked by DEV-137 y DEV-140 porque comparten `ci.yml`.
  - Actualizado DEV-137: la pregunta respondida pasa a decisión del dueño (opción 1).
- Descartados y motivo:
  - KR2.11, elementos 5 a 7: tope de 3 y cadena tras DEV-141.
  - KR1.4, elementos 3 a 9: tope de 3 y cadena tras DEV-137.
  - Elegí el elemento 3 de KR2.11 primero porque probablemente hay algo roto en master (job de tags), aunque KR1.4 va antes en el orden de milestones.
- Preguntas abiertas: ninguna nueva. Pendiente del dueño: pasar DEV-137 a Ready y comprobar el último run de `release-tag` en master.
- Lecciones:
  1. Un aviso del dev del tipo "no fusionar develop→master antes del elemento N" no frena la fusión del dueño. Cuando el aviso protege master (release-tag), el elemento N pasa a ser lo roto en producción y va el primero del siguiente lote, con prioridad High.
  2. Cuando el dueño responde la pregunta de un issue en Proposed y quita `needs-human`, el CEO cambia en la descripción la pregunta por la decisión, para que el dev no lea una pregunta ya cerrada.
  3. Los elementos de KRs distintos que tocan el mismo fichero (`ci.yml` en KR1.4-2 y KR2.11-3) se encadenan con `blocked by` aunque el diseño de cada KR no lo declare.
  4. Esta ejecución tampoco tuvo Glob ni Grep, así que comprobé con Read que los ficheros existen.
- Métricas: estado=ok · inicio=2026-12-09T21:50:11Z · fin=2026-12-09T21:54:40Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-09T22:44:14Z · sityos-agents · dispatch
- Ejecución: dispatch-20261209T224821Z · ceo-system 0.7.7 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@15b94fe
- Lanzados:
  - DEV-140 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/103
  - DEV-137 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/102
- Descartados y motivo: DEV-141 · sin hueco · DEV-142 · blockedBy DEV-137, DEV-140 (no en done ni live)
- Lecciones: shellcheck no está instalado en local: el criterio shellcheck de DEV-137 y el script en línea de release-tag.yml (DEV-140, que además no pasa por el shellcheck del CI) quedan sin comprobar en local. El guardarraíl bloqueó el borrado recursivo de los clones temporales de DEV-140 en el scratchpad.
- Métricas: estado=ok · inicio=2026-12-09T22:44:14Z · fin=2026-12-09T22:48:23Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-10T10:44:36Z · sityos-agents · dispatch
- Ejecución: dispatch-20261210T104818Z · ceo-system 0.7.12 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@b51a7ef
- Lanzados:
  - DEV-142 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/104
  - DEV-141 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/105
- Descartados y motivo: ninguno
- Lecciones: shellcheck sigue sin estar instalado en local: los dos PR solo lo comprueban en CI. En DEV-142, una automatización de Git de Linear devolvió el issue a In Progress unos 2 s después de moverlo a In Review, al enlazar el PR; el agente lo volvió a mover. Los dos PR tocan zonas human_only (DEV-142: .github/workflows/ci.yml; DEV-141: el bump de versión en plugin.json y marketplace.json) y lo indican en Riesgos.
- Métricas: estado=ok · inicio=2026-12-10T10:44:36Z · fin=2026-12-10T10:48:28Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-10T11:21:07Z · Sityos Agents · live-verify
- Ejecución: ceo-run-20261210T112540Z · ceo-system 0.7.13 · tomasribes/sityos-agents
- Done: DEV-137 (PR #102, merge 3cee35a), DEV-140 (PR #103, merge 4a89916), DEV-142 (PR #104, merge d12b9af), DEV-141 (PR #105, merge b7f31b2). Los cuatro PR están MERGED en `develop`.
- Deploy: cada merge commit está en `master` (compare = ahead). El artefacto activo es el run 48534013227 de `ci.yml` en `master` (success, 2026-12-10T11:18:12Z, headSha 1386d75530aed1396cb5040ddab1657ea5e50d23), y contiene los cuatro merge commits.
- Rollback: no hay `rollback_workflow` configurado y `rollback.yml` no existe, así que no hay rollback activo.
- Checks: los cuatro issues dicen `No aplica: marketplace local` en `## Verificación en producción`. Con el artefacto activo confirmado basta, y no hice ninguna petición a `live.url`. Dejé un comentario `result=PASS` en cada issue y los moví a Done. Linear devolvió `status: Done` en los cuatro.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: `.ceo/config.yml` no tiene la clave `live.mode`, así que apliqué el valor por defecto `live-http`. El repo es una herramienta local sin web pública y `live.url` apunta a un repo privado de GitHub que no se puede consultar con curl. Convendría poner `mode: ci-only` en `.ceo/config.yml` (zona del dueño). El resultado de hoy no cambia: los checks eran `No aplica`.

### 2026-12-10T11:25Z · sityos-agents
- Ejecución: ceo-run-20261210T112540Z · ceo-system 0.7.13 · tomasribes/sityos-agents
- Creados:
  - DEV-143 (KR1.4, elemento 3, High, L0, medium, blocked by DEV-137, que ya está en Done). Subcomandos `profile`, `skills` y `project <ruta>`. Sin argumentos, o con las opciones antiguas sin subcomando, imprime el uso y sale con 2 sin efectos. `register_mcp` se queda en `skills` hasta el elemento 8. Zona human_only.
  - DEV-144 (KR2.11, elemento 5, Medium, L0, blocked by DEV-141). El paso 3 de dispatch acepta `<plugin>:<nombre>` si el tipo de agente está disponible en la sesión. Si no lo está, el motivo de descarte es `plugin <plugin> no habilitado o requiere reiniciar la sesión`. Cambia el README (*Ciclo de trabajo*) y sube la versión a 0.7.14.
  - TOM-48 (KR2.11, elemento 7, Backlog, blocked by DEV-138). `claude plugin validate --strict ./plugins/sityos-dev` en `gate.commands`. La descripción sugiere aprovechar para el elemento 9 de KR1.4, `live.mode: ci-only` y `shellcheck`.
- Descartados y motivo:
  - KR1.4, elementos 4 a 9: tope de 3 y cadena detrás de DEV-143. El 9 va al siguiente lote.
  - KR2.11, elemento 6: depende del 5, que aún no existe como issue hecho.
- Preguntas abiertas:
  1. Versiones `npx` y repos de los MCP de KR1.4 (bloquea el elemento 7).
  2. Repos piloto de KR2.11.
  3. Si `global/CLAUDE.md` entra en el elemento 8.
- Lecciones:
  1. Un elemento de la Partición que rompe la interfaz pública (el instalador sin argumentos deja de instalar) deja la documentación desfasada hasta un elemento posterior. El issue lo declara en Agent notes y el status update avisa al dueño del comando nuevo.
  2. Cuando el diseño no dice dónde queda una pieza transitoria (el registro MCP entre los elementos 3 y 8), el CEO decide el sitio en el criterio con su motivo, para que el dev no lo elija.
  3. Si un elemento de la Partición (TOM) depende de una respuesta del dueño que ya llegó, se puede crear sin pregunta. Juntar en la descripción las otras tareas pendientes del mismo fichero `.ceo/config.yml` le ahorra al dueño una segunda edición.
  4. En esta ejecución tampoco tuve Glob ni Grep (ToolSearch no los encuentra). Comprobé con Read que los ficheros existen.
- Métricas: estado=ok · inicio=2026-12-10T11:21:07Z · fin=2026-12-10T11:25:46Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-10T11:36:56Z · sityos-agents · dispatch
- Ejecución: dispatch-20261210T114013Z · ceo-system 0.7.13 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@b3590c6
- Lanzados:
  - DEV-143 → dev-plugin · In Review · PR #109
  - DEV-144 → dev-plugin · In Review · PR #108
- Descartados y motivo: ninguno
- Lecciones: Ninguna. Las dos ramas contienen la base fijada. DEV-143 toca una zona human_only (`install-sityos-agents.sh`) y DEV-144 sube la versión en `plugin.json` y `marketplace.json`; los dos lo declaran en Riesgos. DEV-143 deja `README.md`, `AGENTS.md` y la cabecera de `global/CLAUDE.md` citando `--link-claude-md` y `--project` hasta el elemento 8 de KR1.4. Shellcheck sigue sin estar instalado en local.
- Métricas: estado=ok · inicio=2026-12-10T11:36:56Z · fin=2026-12-10T11:40:23Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-10T12:02:13Z · sityos-agents · dispatch
- Ejecución: dispatch-20261210T120232Z · ceo-system 0.7.13 · tomasribes/sityos-agents
- Huecos: 0 (PRs abiertos 2/2 · en revisión 1/3) · base develop@b3590c6
- Lanzados: ninguno
- Descartados y motivo: DEV-144 · sin hueco (además está en In Progress, no en Ready, con el PR #108 abierto)
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-10T12:02:13Z · fin=2026-12-10T12:02:34Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-10T12:04:31Z · sityos-agents · dispatch
- Ejecución: dispatch-20261210T120445Z · ceo-system 0.7.13 · tomasribes/sityos-agents
- Huecos: 0 (PRs abiertos 2/2 · en revisión 1/3) · base develop@b3590c6
- Lanzados: ninguno
- Descartados y motivo: DEV-144 · sin hueco (además está en In Progress, no en Ready, con el PR #108 y la rama remota abiertos)
- Lecciones: Ninguna
- Métricas: estado=ok · inicio=2026-12-10T12:04:31Z · fin=2026-12-10T12:04:46Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-10T12:19:04Z · Sityos Agents · live-verify
- Ejecución: ceo-run-20261210T122234Z · ceo-system 0.7.13 · tomasribes/sityos-agents
- Done: DEV-143 (PR #109, merge 85443e19b3dffb9a57e7fe5025bdb06a81391794) y DEV-144 (PR #108, merge 8112018ad07db556d32e987fcbb28d6709931c65). Ambos commits están en master (compare: ahead). El artefacto activo es el run 48544186165 de ci.yml en master (headSha 0e93d921fc231434f729529b420a621d64021902, 2026-12-10T12:18:20Z, success), y ambos commits están contenidos en él (compare: ahead). Los dos issues dicen "No aplica: marketplace local", así que bastó con el artefacto activo. Linear devolvió el estado Done en los dos tras releerlos. No hay `rollback_workflow` configurado.
- Blocked y motivo: ninguno.
- Pendientes: ninguno.
- Lecciones: `.ceo/config.yml` no define `live.mode`, así que se aplicó el valor por defecto `live-http`. `live.url` es un repo privado que no se puede consultar con curl, pero con "No aplica" no hizo falta. Conviene declarar `mode: ci-only` en el config, que es lo que describe este repo.

### 2026-12-10T12:22Z · sityos-agents
- Ejecución: ceo-run-20261210T122234Z · ceo-system 0.7.13 · tomasribes/sityos-agents
- Creados:
  - DEV-145 (KR1.4, elemento 4, High, L0, medium, blocked by DEV-143): preflight, plan de acciones (`link`, `skip`, `copy`, `json-merge`, `backup`, `collision`), aborta ante colisiones salo con `--backup` (solo en `profile` y `skills`) y `--dry-run` en los tres subcomandos. Las decisiones que tomé: las colisiones solo afectan a los enlaces (la copia de la plantilla es del elemento 6), y `register_mcp` queda fuera del plan hasta el elemento 8.
  - DEV-146 (KR2.11, elemento 6, Medium, L0, low, blocked by DEV-140 y DEV-144): sección `## Plugin sityos-dev` del README, `### Versiones` por plugin con la regla del `ref`, criterio en `docs/agents-battery.md`, la fila de *Componentes* en AGENTS.md y `jq` por nombre en CLAUDE.md. Sin cambios en `plugins/**`.
  - TOM-49 (KR1.4, elemento 9, Backlog, blocked by DEV-137, related TOM-48): `bash tools/tests/install-sityos-agents.test.sh` en `gate.commands`. El dueño ya lo había aprobado (DEV-137, opción 1).
- Descartados y motivo: KR1.4, elementos 5 a 8: cadena detrás de DEV-145 (el 5 depende del 4, que aún no está hecho). KR2.11 no tiene más elementos pendientes de crear.
- Preguntas abiertas: (1) versiones de `npx` y repos de los MCP de KR1.4 (bloquea el elemento 7); (2) si `global/CLAUDE.md` entra en el elemento 8.
- Lecciones:
  1. Un elemento de la Partición condicionado a una respuesta del dueño ("solo si responde que sí") se crea en cuanto la respuesta consta en otro issue (DEV-137, citado en TOM-48). No hace falta volver a preguntar.
  2. Cuando un elemento posterior (KR1.4-8) va a compartir ficheros con uno que se crea ahora en otro KR (KR2.11-6), conviene anotar la futura dependencia `blocked by` en Agent notes y en el status update, para no olvidarla al crearlo.
  3. Esta ejecución tampoco tuvo Glob ni Grep, así que comprobé con Read que los ficheros existen.
- Métricas: estado=ok · inicio=2026-12-10T12:19:04Z · fin=2026-12-10T12:22:39Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-10T12:23:27Z · sityos-agents · dispatch
- Ejecución: dispatch-20261210T123121Z · ceo-system 0.7.13 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@da40491
- Lanzados:
  - DEV-145 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/112
  - DEV-146 → dev-plugin · In Review · https://github.com/tomasribes/sityos-agents/pull/111
- Descartados y motivo: ninguno
- Lecciones: Ninguna. Ambas ramas contienen la base fijada. Fuera de alcance reportado: `.claude/settings.json` fija `ref: ceo-system-v0.7.1` pero habilita `sityos-dev` (falta tag 0.7.14); README aún no documenta `--dry-run`/`--backup` (KR1.4-8).
- Métricas: estado=ok · inicio=2026-12-10T12:23:27Z · fin=2026-12-10T12:31:22Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-10T13:05:39Z · Sityos Agents · live-verify
- Ejecución: ceo-run-20261210T130841Z · ceo-system 0.7.14 · tomasribes/sityos-agents
- Done: DEV-145 (PR #112, merge 1d856b6c7e27fe120ad96514f939db15aa4b6e1e) y DEV-146 (PR #111, merge 53190201ccfd1b6c957b70e898f2a63a6652d15b). Los dos PR están fusionados en develop. Las comparaciones contra master dan `ahead`, así que ambos commits están en master. El run 48551315776 de ci.yml en master (success, 2026-12-10T12:59:13Z, headSha 22113ef477f4be0a98ae5fb391c61a9d453a2423) los contiene, también con estado `ahead`. Los dos issues tienen `No aplica: marketplace local`, así que basta el artefacto activo. Comentarios `result=PASS` publicados y estado Done confirmado al releerlos.
- Blocked y motivo: ninguno.
- Pendientes: ninguno. No hay `rollback_workflow` en la config (el workflow `rollback.yml` no existe).
- Lecciones: `live.mode` no está en `.ceo/config.yml`, así que se aplicó `live-http` por defecto, aunque este repo no tiene web pública. `live.url` apunta a un repo privado. Conviene añadir `mode: ci-only` al bloque `live`. Es una zona human_only, así que lo decide el dueño. Esto no cambió el resultado.
### 2026-12-10T13:08Z · sityos-agents
- Ejecución: ceo-run-20261210T130841Z · ceo-system 0.7.14 · tomasribes/sityos-agents
- Creados:
  - DEV-147 (KR1.4, elemento 5, High, L0, low, blocked by DEV-145). `write_json_atomic` como función Python embebida: `realpath`, temporal en el mismo directorio, `fsync`, conserva el modo y termina con `os.replace`. Sin temporales huérfanos. Pruebas: `settings.json` como symlink, y modo 600 con otras claves. Zona human_only.
  - DEV-148 (KR1.4, elemento 6, Medium, L0, low, blocked by DEV-147). `run_plan` aplica `copy` y desaparecen `install_project` y su `cp -n ... || true`. El preflight comprueba que se puede escribir en `.claude` y `.claude/commands`. Pruebas: `commands` en modo 555, y un comando que ya existe y se queda intacto. Zona human_only.
- Descartados y motivo:
  - KR1.4, elemento 7: aparcado por el dueño hasta la máquina nueva (comentario en DEV-135).
  - KR1.4, elemento 8: está blocked by el 7.
  - KR2.11: no le quedan elementos de la Partición por crear.
- Preguntas abiertas:
  1. Partir KR1.4-8 para que la documentación salga este periodo: (a) partir, recomendada; (b) esperar; (c) pasar el KR al siguiente periodo.
  2. Repos piloto de KR2.11.
- Lecciones:
  1. Cuando el dueño aparca un elemento de la Partición, todos los que dependen de él quedan aparcados también. Hay que avisar del riesgo de plazo del KR y proponer partir el elemento dependiente, no esperar en silencio.
  2. DEV-145 se pasó a 461 líneas (tope 400) tras una ronda de revisión. Los issues que tocan el instalador citan el precedente y piden PR en draft si se acercan al límite.
  3. Un elemento posterior puede encontrar código transitorio que dejó el anterior (`install_project` y el comentario "copy is applied by install_project"). Antes de escribir los criterios hay que leer el script en `develop`, para nombrar exactamente qué desaparece.
  4. Esta ejecución tampoco tuvo Glob ni Grep, así que comprobé con Read que los ficheros existen.
- Métricas: estado=ok · inicio=2026-12-10T13:05:39Z · fin=2026-12-10T13:08:47Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno

### 2026-12-10T13:15:36Z · sityos-agents · dispatch
- Ejecución: dispatch-20261210T131819Z · ceo-system 0.7.14 · tomasribes/sityos-agents
- Huecos: 2 (PRs abiertos 0/2 · en revisión 0/3) · base develop@e864126
- Lanzados: DEV-147 → dev-plugin · In Review · PR #114
- Descartados y motivo: ninguno
- Lecciones: Ninguna. La rama de DEV-147 contiene la base fijada. El criterio 2 (fallo al escribir) se verificó a mano, no en la suite; shellcheck no está en local y queda para el CI del PR.
- Métricas: estado=ok · inicio=2026-12-10T13:15:36Z · fin=2026-12-10T13:18:26Z · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado
- Errores: ninguno
