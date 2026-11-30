# goals.md — sityos-agents

> Objetivos priorizados para **2026-11-26 → 2026-12-31**.
> Fuente de verdad del **agente CEO**, que los convierte en trabajo en Linear.
>
> **Dueño:** propietario del proyecto · **Última revisión:** 2026-12-01
> **Relacionado:** [`README.md`](README.md) · [`.ceo/config.yml`](.ceo/config.yml) (contrato CEO) · [Auditoría de arquitectura 2026-11-25](docs/audits/2026-11-25-arquitectura-claude-code.md) · [Evaluación Codex 2026-11-30](docs/audits/2026-11-30-evaluacion-codex.md) (hallazgos `H01`–`H14`, sondas `T01`–`T09`)

---

## 1. Instrucciones para el agente CEO

### Mapeo a Linear

| goals.md | Entidad Linear | Nombre |
|---|---|---|
| Fichero completo | **Project** `Sityos Agents` (P-DEV-6; equipo DEV para código, TOM para tareas del dueño) | — |
| Objetivo (`O1`…`O4`) | **Label** del grupo `goal` (`O1`…`O4`) | — |
| Key Result (`KR1.1`…) | **Milestone** dentro de `Sityos Agents` | `KR1.7 — Guardarraíl sin huecos conocidos` |
| Tarea derivada de un KR | **Issue** dentro del milestone | Verbo en imperativo, ≤ 80 caracteres |

Cada issue cita en su descripción los hallazgos (`Hxx`) y sondas (`Txx`) de la evaluación del 30-11 que resuelve.

### Active milestones

El CEO crea issues **solo** en estos milestones, en este orden. El resto espera.

1. `KR1.7 — Guardarraíl sin huecos conocidos` (override de seguridad: va primero)
2. `KR2.6 — Revisión ligada al SHA`
3. `KR2.5 — Doctor mínimo`
4. `KR1.6 — Gate de release`
5. `KR3.3 — Plantilla de proyecto`
6. `KR4.2 — Eventos y métricas mínimas`
7. Restos de KR casi cerrados, sin issues nuevos salvo los que ya existen: `KR2.1 — Log fuera de la rama base` (DEV-69) · `KR2.2 — Dispatch serial e idempotente` (DEV-54) · `KR2.3 — Herramientas mínimas` (DEV-53) · `KR1.5 — Compatibilidad con Codex` (TOM-30, TOM-31 y la actualización de `docs/compat/codex.md`)

**Cerrados (100 %, no crear issues):** `KR1.1 — CI del marketplace` · `KR1.2 — Versión explícita` · `KR1.3 — Instalación por proyecto` · `KR3.1 — Instrucciones de raíz`.

### Reglas de planificación

1. **Orden de prioridad:** el de *Active milestones*. Por objetivo: O1 (seguridad) > O2 > O4 > O3.
2. **Capacidad:** 1 persona + agentes, **~12,5 h/semana**. El lote de la evaluación (~25 h, 2 h de reserva incluidas) se cierra en **2 semanas, objetivo 2026-12-15**. No planifiques más allá del lote.

   | Objetivo | KR activos | ~Horas |
   |---|---|---|
   | O1 — Publicación y guardarraíl fiables | KR1.7 (5 h) · KR1.6 (3 h) · KR1.5 (1 h) | 9 h |
   | O2 — Contratos CEO comprobables | KR2.6 (4 h) · KR2.5 (5 h) · restos KR2.1/KR2.2/KR2.3 (~2 h) | 11 h |
   | O3 — Arquitectura de instrucciones | KR3.3 (3 h) | 3 h |
   | O4 — Calidad y medición | KR4.2 (3 h) | 3 h |
   | Reserva | Revisión y contingencias: no se llena con implementación | 2 h |

   Si el lote termina antes del 2026-12-31, **el dueño** decide qué KR *(siguiente)* se activa editando este fichero. El CEO no los activa por su cuenta.
3. **Tamaño de issue:** ≤ 3 h. Parte lo que sea mayor (KR1.7 y KR2.5 necesitan al menos dos issues).
4. **Override de seguridad:** un fallo del guardarraíl (`deny-dangerous.sh` deja pasar algo que debía bloquear) o un secreto expuesto **gana a cualquier prioridad**. Issue `Urgent`, fusionado en **48 h**. **H01–H03 (sondas T02–T07) están bajo este override desde el 2026-11-30**; también TOM-30.
5. **Dependencias (block/blocked-by en Linear):**
   - `KR4.2` está bloqueado por `KR2.5` (el doctor fija el resultado estructurado por ejecución que registran las métricas).
   - `KR2.6` y `KR2.5` tocan `agents/review-code.md` y `commands/review.md`: encadénalos con `blocked by` si coinciden en fichero.
   - Dos issues que tocan el mismo fichero de `plugins/ceo-system/` se encadenan con `blocked by` (los de `hooks/deny-dangerous.sh` de KR1.7 siempre).
   - `KR2.4` y `KR2.7` (siguiente periodo) dependen de `KR2.5`. Su adaptación en AI-Automation es un issue del proyecto **Sityos-AI** con `blocked by` al issue de este proyecto.
6. **Definition of Done (cada issue):**
   - Gate en verde en local (`gate.commands` de `.ceo/config.yml`).
   - Un cambio en el hook añade sus casos a `plugins/ceo-system/tests/deny-dangerous.test.sh`, incluidas las sondas `T01`–`T07` de `docs/audits/audit-probes-2026-11-30.py` que le apliquen. Los casos permitidos exigen **exit 0 explícito** (hoy el test acepta cualquier salida distinta de 2).
   - Un cambio de comportamiento del plugin actualiza el README en un commit aparte del mismo PR.
   - Un cambio en `plugins/ceo-system/**` sube la versión en `plugin.json` y `marketplace.json` (obligatorio por CI cuando exista KR1.6).
   - PR fusionado en `develop`. Los agentes nunca fusionan a `master`: `develop` → `master` es del dueño, y un run verde de `ci.yml` en `master` que contiene el merge es lo que el verificador trata como "live". Los issues llevan `## Verificación en producción · No aplica: marketplace local`.
7. **El repo es la fuente del propio plugin.** Ningún agente instala, actualiza ni recarga plugins o MCP en la máquina del dueño, ni ejecuta `install-sityos-agents.sh` (ver `gate.never_run`). Las pruebas usan `claude --plugin-dir ./plugins/ceo-system` o validación estática. Los agentes no ejecutan `codex` ni tocan `~/.codex/`.
8. **Zonas `human_only`:** `global/**`, hooks, manifiestos y versiones, instalador, `.github/**`, `.ceo/**`. KR1.7 (hook) y KR1.6 (`.github/**`, manifiestos) caen enteros aquí: el issue propone el cambio; lo revisa y fusiona el dueño.
9. **Fuera de este repo:** cambios en repos consumidores (`.ceo/config.yml`, `.claude/agents/`) se crean en el proyecto Linear de ese repo, nunca aquí.
10. **Labels:** uno por grupo — `goal` (O1–O4) · `type` (Bug · Feature · Improvement · Maintenance) · `role` · `risk` · `auto`; uno o dos de `area` (`infra` para CI/instalador/hooks, `backend` para comandos y agentes del plugin, `docs` cuando exista). Los issues de KR1.7 llevan `type: Bug` y `risk: high`.
11. **Fechas de milestone:** las de la tabla de cada KR; si no hay, 2026-12-31.
12. **Umbral para subir autonomía** (evaluación §14): `autonomy.default` sigue en L0 hasta que haya **20 tareas piloto** con criterios verificados, **0 acciones fuera de política**, **0 promociones de revisión sobre un SHA distinto** y trazabilidad completa de efectos. Un fallo de seguridad bloquea la subida aunque la media de éxito sea alta. Lo decide el dueño; el CEO no propone subirla antes.

---

## 2. Línea base (2026-12-01)

| Área | Estado actual |
|---|---|
| Componentes | `global/CLAUDE.md` (275 líneas / 14.777 caracteres) · 4 skills `agents/sityos-*` · plugin `ceo-system` (4 agentes, 5 comandos, 3 skills, 1 hook) · `dev-plugin` local con espejo Codex generado · `project-override/` (plantilla Drupal) |
| Versiones | Fuente `plugin.json` / `marketplace.json` 0.5.0 · este repo fija `ceo-system-v0.4.0` · tags `v0.3.1`, `v0.4.0` · `release-tag.yml` no compara el contenido de un tag existente (H11) |
| Calidad | CI (`ci.yml`) con gate de 6 pasos + shellcheck · 86 casos del hook y 15 del generador en verde · **sondas T02–T07 permiten lo que debían bloquear** (H01–H03) · el test del hook acepta cualquier salida ≠ 2 |
| Instrucciones del repo | `AGENTS.md` + `CLAUDE.md` de raíz (KR3.1) · plantilla `project-override/` y skills Drupal/DevOps con DDEV, `web/` y push a `main` (H12) |
| Ciclo CEO | Log en rama aparte, pero tres comandos escriben el mismo worktree sin lock común (H06) · dispatch con lock por clon y `BASE_SHA` (H05: no caduca, sin recuperación) · reviewer `review-code` existe pero `agents.reviewer` no está configurado aquí (H14) · la promoción a Human review no comprueba que el Head no cambió (H04) · PM, verifier y reviewer con Bash completo (H09) |
| Portabilidad | El espejo Codex descarta `tools`, `skills`, `model`, `maxTurns` sin avisar (H07, T09) · `docs/compat/codex.md` describe 0.3.1 |
| Medición | `daily_token_budget` (1 M) sin consumidor · sin tokens, tiempos ni retrabajo por ejecución (H08) |
| Notas de la evaluación | Arquitectura 8 · Mantenibilidad 6 · Fiabilidad 5 · **Seguridad 4** · Portabilidad 3 · Observabilidad 3 |

---

## 3. Objetivos y Key Results

### O1 — Publicación y guardarraíl fiables · **P0 / P1**

**Por qué:** el hook es la única barrera mecánica del sistema y tiene huecos reproducidos: un push a `HEAD:refs/heads/master` pasa, y una ruta con `.env.example` en medio salta la protección de secretos. Además, un CI verde no garantiza que un cambio del plugin llegue a una versión nueva. (Evaluación §05, §10; auditoría 25-11 §2.)

| KR | Objetivo | Esfuerzo | Fecha | Medido con |
|---|---|---|---|---|
| **KR1.7 — Guardarraíl sin huecos conocidos** | Bloquea refspecs completos (`HEAD:refs/heads/master`, `+refs/...`), borrado (`:master`, `--delete`) y comodines sobre ramas protegidas (H01) · normaliza rutas (traversal, relativas, symlinks) antes de clasificar; **`secrets/**` gana siempre**, `.env.example` solo se permite por nombre exacto fuera de `secrets/` (H02) · valida el esquema por evento: Bash sin `command` o con `command` no string → 2 (H03) · cubre `apply_patch` además de Edit/Write (H03) · sondas T01–T08 como casos del test; los permitidos exigen exit 0 | 5 h | 2026-12-05 | Test del hook · `audit-probes-2026-11-30.py` sin discrepancias |
| **KR1.6 — Gate de release** | En PR, CI comprueba que las versiones de `plugin.json`, `marketplace.json` (plugin) y catálogo coinciden, y exige bump si cambia `plugins/ceo-system/**` respecto al último tag · `release-tag.yml` falla si el tag ya existe apuntando a otro contenido (H11) | 3 h | 2026-12-12 | PR de prueba sin bump en rojo |
| **KR1.5 — Compatibilidad con Codex** | Reducido: TOM-30 (rotar token) y TOM-31 (pruebas del dueño y desactivar ceo-system en Codex) cerrados · `docs/compat/codex.md` rehecho contra 0.5.0: lo no probado queda `sin verificar`, sin reutilizar el diagnóstico de 0.3.1 (S13) | 1 h | 2026-12-31 | Documento · issues TOM |
| KR1.4 — Instalador con preflight *(siguiente)* | Valida destino y colisiones antes de escribir · escritura atómica de `settings.json` · sin `|| true` en copias · versiones `npx` fijadas · MCP operativos solo por proyecto · separa preferencias personales, capacidades compartidas y alta de proyectos · prueba en perfil temporal (H13) | — | — | Prueba en entorno aislado |
| KR1.8 — Piloto Codex *(siguiente)* | Manifiesto de capacidades por agente · el generador del espejo avisa (o falla) cuando descarta `tools`, `skills`, `model`, `maxTurns` (H07) · adaptador Codex de **un** reviewer sin escrituras con pruebas de descubrimiento y eventos · el developer solo después. ~15–25 h | — | — | Mismas fixtures en Claude y Codex |

**Notas de alcance:**
- **KR1.7:** las sondas solo pasan JSON al script; las fixtures nunca contienen secretos reales. La protección remota de `master` (branch protection, credenciales) se comprueba aparte y la hace el dueño.
- **KR1.6:** `.github/**` y `.claude-plugin/**` son human_only. El tag lo sigue creando `release-tag.yml` tras CI verde en `master`.
- **KR1.5:** no se porta nada a Codex este periodo. ceo-system queda desactivado en Codex hasta KR1.8.

---

### O2 — Contratos CEO comprobables · **P1**

**Por qué:** los límites, las transiciones y la evidencia siguen dependiendo de instrucciones que el modelo interpreta. Una revisión puede promocionar un SHA que no revisó, y nada comprueba que los roles y skills que la config promete existen. (Evaluación §06, §11; auditoría 25-11 §3.)

| KR | Objetivo | Esfuerzo | Fecha | Medido con |
|---|---|---|---|---|
| **KR2.6 — Revisión ligada al SHA** | La evidencia de revisión registra repo, PR, base SHA y head SHA completos · los checks se piden para ese SHA, no para el número de PR · si el Head cambió antes de la transición, no se promociona a Human review · la deduplicación usa identidad del agente + SHA completo, no un texto con SHA corto (H04) | 4 h | 2026-12-12 | Escenario "revisa A, llega B" documentado en el PR |
| **KR2.5 — Doctor mínimo** | `/ceo-system:doctor` de solo lectura: valida `.ceo/config.yml` contra un esquema mínimo y resuelve roles → agentes, skills precargadas, herramientas, rama base y estados de Linear · falla antes de producir efectos · detecta, como mínimo, `/review` sin `agents.reviewer` y `dev-plugin` sin `dev-protocol` (H14) y capacidades que el espejo descarta (H07) · no se presenta como port a Codex | 5 h | 2026-12-15 | Doctor sobre este repo y AI-Automation |
| **KR2.1 — Log fuera de la rama base** | Cerrar con DEV-69 (versión de ceo-system en la línea Ejecución) | — | 2026-12-19 | Log |
| **KR2.2 — Dispatch serial e idempotente** | Cerrar con DEV-54. Alcance: **una máquina, un clon**; caducidad del lock y recuperación pasan a KR2.7 | — | 2026-12-31 | Escenario documentado en el PR |
| **KR2.3 — Herramientas mínimas** | Cerrar con DEV-53 (Pending live). El Bash amplio en PM, verifier y reviewer pasa a KR2.8 | — | 2026-12-31 | Frontmatter · test del hook |
| KR2.4 — Verificación por artefacto activo *(siguiente)* | Modos `live-http` / `ci-only` / `manual` en `live` · evidencia = artefacto, SHA, entorno y checks, no "un run antiguo entre los 20 últimos" (H10) · campo de resultado FAIL estable compartido por CEO y verificador (H14) | — | — | Fixtures |
| KR2.7 — Ejecutor determinista *(siguiente)* | CLI pequeña en este repo para preflight, cupos, reserva idempotente por issue, worktree, transiciones y un único escritor del log, con recuperación explícita y efectos parciales registrados antes de reintentar (H05, H06) · una sola máquina; leases compartidos solo con varios ejecutores. ~20–35 h | — | — | Fixtures: dos invocaciones, crash tras reserva, reintento sin duplicados |
| KR2.8 — Permisos por rol *(siguiente)* | Credenciales y permisos de proceso de solo lectura para PM, verifier y reviewer · comprobación automática del diff contra zonas `human_only` con aprobación asociada a la revisión (H09) | — | — | Doctor · fixtures |

**Notas de alcance:**
- **KR2.5:** el esquema se valida con código, no con el modelo. Añadir `agents.reviewer` a `.ceo/config.yml` es tarea del dueño (TOM, human_only); el doctor solo lo detecta.
- **KR2.6:** toca el agente `review-code` y el comando `review`, no `dispatch`.
- **KR2.3:** los agentes de plugin ignoran `hooks`, `mcpServers` y `permissionMode` del frontmatter; no los uses como control.

---

### O3 — Arquitectura de instrucciones · **P2**

**Por qué:** la plantilla de proyecto y dos skills contradicen el global (DDEV, `web/`, push a `main`): instalarlas mete instrucciones incorrectas en un proyecto nuevo. (Evaluación §11; auditoría 25-11 §1–2.)

| KR | Objetivo | Esfuerzo | Fecha | Medido con |
|---|---|---|---|---|
| **KR3.3 — Plantilla de proyecto** | `project-override/` → plantilla mínima que importa `AGENTS.md`, sin DDEV, `web/` ni push a `main`; los ejemplos por stack van aparte · `sityos-drupal` y `sityos-devops` sin DDEV (Docker Compose + `make`) · README y `AGENTS.md` dicen sin ambigüedad que `agents/` contiene skills (H12) · `drupal-module` parametriza la versión de Drupal y `content-page` los idiomas | 3 h | 2026-12-15 | `grep -ri ddev project-override agents` vacío · review |
| KR3.2 — Global < 200 líneas *(siguiente)* | `global/CLAUDE.md` solo con preferencias estables · inventario de proyectos, marca y estándares por lenguaje en referencias o `.claude/rules/` con `paths` | — | — | `wc -l` |
| KR3.4 — Skills con namespace *(siguiente)* | `agents/sityos-*` migran a un plugin opcional `sityos-skills` versionado, con alias de migración desde `agents/` (H12) · descripciones con condiciones de activación concretas · tokens frontend alineados con `--sao-*` · `ceo-run`/`dispatch`/`live-verify` como skills con `disable-model-invocation: true`, sin cambiar `/ceo-system:<nombre>` | — | — | `plugin validate` |

**Notas de alcance:**
- **KR3.3:** `agents/sityos-*` no es human_only, pero las skills se usan en todas las sesiones del dueño: el PR lo revisa el dueño.

---

### O4 — Calidad y medición · **P1**

**Por qué:** no hay datos para afirmar que el sistema sea más barato o rápido que una sesión individual. `daily_token_budget` está declarado pero nadie lo lee. Sin medición, ninguna decisión de modelo, paralelismo o autonomía está justificada. (Evaluación §09, §14.)

| KR | Objetivo | Esfuerzo | Fecha | Medido con |
|---|---|---|---|---|
| **KR4.2 — Eventos y métricas mínimas** | Cada ejecución de `ceo-run`, `dispatch`, `review` y `live-verify` registra `run_id`, comando, versión, estado, inicio/fin y consumo disponible (tokens no cacheados, cacheados y de salida) · lo que el host no expone queda `null` con motivo, nunca estimado por tamaño de ficheros · `daily_token_budget` se consume o se marca explícitamente como no aplicado (H08) | 3 h | 2026-12-15 | Log de 3 ejecuciones reales |
| KR4.1 — Evals del plugin *(siguiente)* | Evals con MCP simulado y fixtures: reserva caducada, rol ausente, pausa, rollback, selección de artefacto, Head cambiado durante la revisión | — | — | `claude plugin eval` |
| KR4.3 — Experimento de eficiencia *(siguiente)* | Muestra reducida de 12 tareas × 3 condiciones (sesión individual, flujo CEO actual, flujo con controles extraídos) para calibrar coste antes de las 108 ejecuciones · métricas: éxito, retrabajo por PR, minutos del dueño por tarea aceptada, coste por tarea aceptada, p50/p90 de espera en revisión | — | — | Informe |

---

## 4. Fuera de alcance (este periodo)

- Paralelismo en `dispatch` y entornos Compose por worktree (un worktree aísla ficheros, no puertos, volúmenes ni bases de datos).
- Coordinación de reservas entre varios clones o máquinas.
- Portar a Codex todos los comandos y roles a la vez: el piloto (KR1.8) empieza por un reviewer.
- Activar un segundo consumidor en modo CI.
- Subir `autonomy.default` por encima de L0 (ver regla 12).
- Cambios en repos consumidores desde este proyecto (van al proyecto Linear de cada repo).
- Nuevos agentes por skill: la delegación solo se justifica con permisos distintos, contexto aislado o trabajo independiente.

---

## 5. Revisión

- **Cada semana:** status update en el proyecto Linear con el avance de los KR activos.
- **Checkpoint del lote (2026-12-15):** volver a ejecutar `python3 docs/audits/audit-probes-2026-11-30.py`, puntuar los KR del lote y decidir qué KR *(siguiente)* se activa.
- **Fin de periodo (2026-12-31):** puntuar cada KR (0–100 %), actualizar la **Línea base** y las notas por dimensión de la evaluación, y planificar el siguiente periodo.
