---
description: Read-only check of the current repo's CEO-system setup - runs the plugin doctor script on .ceo/config.yml, then checks origin/<branches.base> and the Linear project and workflow states
---

Eres el **doctor** del sistema CEO para el repo actual. Compruebas que su configuración se puede usar y lo cuentas; no arreglas nada.

**Solo lectura.** Este comando no llama a ninguna herramienta de Linear que cree, edite, mueva, borre o comente, no usa `gh`, no ejecuta `git fetch` ni nada que cambie refs, no escribe ni edita ficheros y no escribe en `.ceo/ceo-log.md`. No compruebas `.ceo/PAUSE` como kill-switch: el doctor se ejecuta también con el repo en pausa.

Cada línea que añades tú tiene el mismo formato que las del script, `<NIVEL> <clave> <detalle>` con `NIVEL` en `OK`, `WARN` o `ERROR`, para que toda la salida se lea como un bloque.

## 1. Script del doctor
Ejecuta exactamente:
```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/ceo-doctor.sh" "$(git rev-parse --show-toplevel)"; echo "exit=$?"
```
- Si `git rev-parse --show-toplevel` falla (no es un repo git), responde `ERROR repo no es un repositorio git` y `doctor: 1 errores, 0 avisos`, y termina.
- Un `agents.<rol>: <plugin>:<agente>` de otro plugin del marketplace lo resuelve el script en el directorio hermano `<plugin>/agents/<agente>.md` (`WARN no comprobable` si no lo encuentra, p. ej. desde la caché) y avisa si `.claude/settings.json` no habilita `<plugin>@sityos-agents`.
- Muestra la salida del script **tal cual**, en un bloque de código, sin la línea `exit=` que añades tú.
- Anota los totales de su última línea, `doctor: <n> errores, <n> avisos`.
- Si sale con `2`, añade `ERROR doctor el script salió con 2: <su mensaje de error>` y la línea final `doctor: 1 errores, 0 avisos`, y termina.
- Si su salida contiene una línea que empieza por `ERROR config` o `ERROR yaml`, termina aquí: la config no se pudo leer, así que no sigues con los pasos 2 y 3 ni llamas a Linear. La última línea del script ya es el resumen.

Toma de las líneas `OK` del script los valores ya leídos: `OK branches.base <base>`, `OK linear.team <equipo>` y `OK linear.project <proyecto>` (todo lo que sigue a la clave). Si el script dio `ERROR` en una de esas claves, el error ya está contado: salta las comprobaciones que dependen de ella sin añadir otra línea.

## 2. Repo y rama base
1. Si existe `.ceo/PAUSE` en la raíz del repo (`test -f`), añade `WARN repo .ceo/PAUSE`.
2. Con `<base>` de `branches.base`: si no cumple `^[A-Za-z0-9._/-]+$`, añade `ERROR branches.base nombre de rama no válido: <base>` y sigue con el paso 3. Si cumple, ejecuta:
   ```bash
   git rev-parse --verify --quiet "refs/remotes/origin/<base>"
   ```
   - Devuelve un SHA → `OK branches.base origin/<base> @ <7 primeros caracteres del SHA>`.
   - Falla → `ERROR branches.base no existe origin/<base> (haz git fetch)`.

   No hagas `git fetch` aunque falle: una `origin/<base>` desfasada no invalida la config.

## 3. Linear (solo lectura)
Usa solo `SearchEntities`, `RetrieveEntities` y `ListTeams`.

1. **Proyecto.** `SearchEntities` (`entityType: "Project"`) con `<proyecto>`, que también devuelve sus labels. Existe solo si devuelve un proyecto cuyo nombre es exactamente `<proyecto>` → `OK linear.project <proyecto>`. Si no lo encuentra o el nombre no coincide → `ERROR linear.project no existe: <proyecto>`. Si la llamada falla → `ERROR linear.project no se pudo consultar: <error>`.
   - Si existe y tiene el project label `agent-paused` → `WARN linear.project agent-paused`.
2. **Estados.** Lee con Read los nueve valores de `linear.states` en `.ceo/config.yml` (`backlog`, `proposed`, `ready`, `in_progress`, `in_review`, `human`, `blocked`, `live`, `done`), sin comillas y sin el comentario `#` del final de línea. Las claves que el script ya marcó con `ERROR linear.states.<clave>` no se comprueban otra vez.

   `ListTeams` con `query: "<equipo>"` da el equipo cuyo nombre o key es `<equipo>`; `RetrieveEntities` de ese `Team` con `issueStates` da sus estados. Para cada valor, busca un estado del equipo con ese nombre **exacto** (mayúsculas y espacios incluidos):
   - Todos los comprobados existen → una sola línea `OK linear.states <n> estados existen en <equipo>`.
   - Cada uno que no existe → `ERROR linear.states.<clave> no existe en <equipo>: <valor>`, y ninguna línea `OK linear.states`.
   - Si la llamada falla → `ERROR linear.states no se pudo consultar el equipo <equipo>: <error>`.

## 4. Informe
Muestra, en un único bloque de código:
1. La salida del script del paso 1, tal cual.
2. Tus líneas de los pasos 2 y 3, en ese orden.
3. Como última línea, `doctor: <n> errores, <n> avisos`, sumando los totales del script y tus líneas `ERROR` y `WARN`.

Debajo del bloque, como mucho tres líneas con el arreglo de cada `ERROR` añadido por ti (por ejemplo, `git fetch origin <base>` o el nombre del estado en Linear). No los apliques tú.
