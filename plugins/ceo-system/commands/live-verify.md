---
description: Verify on the live site the issues merged and deployed (Pending live -> Done or Blocked)
---

Ejecuta la verificación en producción sobre el repo actual. Pasos, en orden:

0. Toma `inicio` una sola vez con `date -u +%Y-%m-%dT%H:%M:%SZ`, antes de cualquier otra comprobación, y guárdalo para la línea `- Métricas:` de **Publicar el log**. No lo recalcules en esta ejecución.
1. Si existe `.ceo/PAUSE` en la raíz del repo, responde `Repo en pausa (.ceo/PAUSE)` y termina.
2. Si no existe `.ceo/config.yml`, responde `Falta .ceo/config.yml` y termina.
3. Lee `linear.project` de `.ceo/config.yml`. Si el proyecto de Linear tiene el **project label** `agent-paused`, responde `Proyecto en pausa (agent-paused)` y termina. No delegues en el verificador ni escribas el log.
4. Delega en el subagente `ceo-system:verifier`. Pásale la ruta absoluta del repo y la fecha actual en UTC. No añadas instrucciones propias ni reinterpretes las suyas.
5. Cuando termine, toma literalmente el bloque bajo `## Log` de su respuesta. Esa es la entrada: publícala con el bloque **Publicar el log** (al final de este fichero).
6. Muéstrame el bloque `## Informe` del subagente tal cual, copiado literalmente: no lo reformatees, resumas ni traduzcas, y no añadas texto antes ni después.

Si el subagente falla o no devuelve los dos bloques, añade igualmente al log una entrada `### <fecha> · live-verify · ERROR` con el motivo y dímelo.

Las entradas de ERROR también se publican con **Publicar el log**.

## Publicar el log

La entrada nunca se escribe ni se commitea en el checkout principal ni en la rama base. Va como commit nuevo en la rama `ceo-log`, que tiene un único PR abierto contra la base y acumula las entradas hasta que el dueño lo fusiona con merge commit. `<base>` es `branches.base` de `.ceo/config.yml` (`develop` si no está). `WT` es `.claude/worktrees/ceo-log`, relativo a la raíz del repo. Ejecuta los comandos desde la raíz del repo, en este orden. Si un paso falla (salvo el segundo `git fetch` del paso 1), ve al paso 8.

1. `git fetch origin <base>` y después `git fetch origin ceo-log`. El segundo falla si la rama remota no existe: no es un error.
2. `gh pr list --head ceo-log --base <base> --state open --json number --jq length`. Si da `1` o más, hay PR abierto y el punto de partida es `origin/ceo-log`. Si da `0`, no hay PR y el punto de partida es `origin/<base>`.
3. Prepara `WT`:
   - Si no existe: `git worktree add -B ceo-log .claude/worktrees/ceo-log <punto de partida>`.
   - Si existe y `git -C .claude/worktrees/ceo-log status --porcelain` no está vacío, o la rama tiene upstream y `git -C .claude/worktrees/ceo-log rev-list @{u}..HEAD` no está vacío (commits sin publicar): no toques nada y ve al paso 8 con el motivo `worktree ceo-log con cambios o commits sin publicar`.
   - Si existe y está limpio: `git -C .claude/worktrees/ceo-log switch -C ceo-log <punto de partida>`.
4. Completa la entrada con tres líneas y añádela al final de `.claude/worktrees/ceo-log/.ceo/ceo-log.md` (créalo con el encabezado `# CEO log` si no existe). Es el único fichero que tocas. Nunca escribas en `.ceo/ceo-log.md` del checkout principal. Las entradas `ERROR` también llevan las tres líneas.
   - Justo debajo de cada encabezado `###` de la entrada, la línea `- Ejecución: <run_id> · ceo-system <versión> · <repo>`. Calcula los valores una sola vez: si la entrada tiene varios encabezados (en `ceo-run`, el del verificador y el del CEO), todos llevan la misma línea.
     - `<run_id>` = `<comando>-<UTC>`. `<comando>` es el de este fichero (`ceo-run`, `dispatch` o `live-verify`) y `<UTC>` es la salida de `date -u +%Y%m%dT%H%M%SZ`. Ejemplo: `dispatch-20261126T091500Z`.
     - `<versión>` = salida de `claude plugin list --json | jq -r --arg root "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")" 'map(select(.id == "ceo-system@sityos-agents" and .enabled == true)) | (map(select(.scope != "user" and .projectPath == $root)) + map(select(.scope == "user"))) | .[0].version // "desconocida"'`, desde el checkout del repo. Da una sola línea: la versión de la instalación habilitada del proyecto actual (`projectPath` igual a la raíz del checkout principal, calculada desde el directorio común de git para que valga también en un worktree); si no la hay, la de usuario; si no hay ninguna, `desconocida`. Si el comando falla o la salida está vacía, `desconocida`; nunca la deduzcas de otro sitio.
     - `<repo>` = salida de `gh repo view --json nameWithOwner -q .nameWithOwner`.
   - Al final de la entrada, una sola vez aunque tenga varios encabezados y justo antes de `- Errores:`, la línea `- Métricas: estado=<ok|error> · inicio=<ISO> · fin=<ISO> · tokens_no_cacheados=null · tokens_cacheados=null · tokens_salida=null · motivo_tokens=no expuesto al comando · presupuesto_diario=no aplicado`. Los campos de tokens, `motivo_tokens` y `presupuesto_diario` se escriben tal cual: nunca estimes el consumo.
     - `estado` = `ok` si la línea `- Errores:` de esta entrada es `ninguno`; `error` en cualquier otro caso, incluidas las entradas `ERROR`.
     - `inicio` = el valor tomado en el primer paso de este comando. `fin` = salida de `date -u +%Y-%m-%dT%H:%M:%SZ`, tomada en este paso.
   - Al final de la entrada, una sola vez aunque tenga varios encabezados, la línea `- Errores: <lista o "ninguno">`. Recoge, separados por ` · `, el fallo de un subagente, un bloque `## Log` ausente y cada `ERROR:` de `Lanzados`. Nunca incluye `ceo-log sin publicar`: ese caso no llega al fichero.
5. `git -C .claude/worktrees/ceo-log add .ceo/ceo-log.md` y `git -C .claude/worktrees/ceo-log commit -m "Update CEO log: live-verify <fecha UTC>" -- .ceo/ceo-log.md`. Solo ese fichero. Sin trailers.
6. `git -C .claude/worktrees/ceo-log push -u origin ceo-log`. Nunca forzado y nunca a otra rama. Si se rechaza (por ejemplo, el PR anterior se fusionó con squash y la rama remota sigue ahí), ve al paso 8.
7. Si en el paso 2 no había PR: `gh pr create --base <base> --head ceo-log --title "CEO log" --body "Entradas de .ceo/ceo-log.md escritas por ceo-run, dispatch y live-verify. Fusionar con merge commit."`.
8. Si algo falla: no reintentes, no fuerces nada y no toques el checkout principal. Añade al final de tu respuesta `ceo-log sin publicar: <motivo>` y muestra la entrada completa para que no se pierda.
