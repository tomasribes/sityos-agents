# goals.md — sityos-agents

> Objetivos priorizados para **2026-11-26 → 2026-12-31**.
> Fuente de verdad del **agente CEO**, que los convierte en trabajo en Linear.
>
> **Dueño:** propietario del proyecto · **Última revisión:** 2026-12-03
> **Relacionado:** [`README.md`](README.md) · [`.ceo/config.yml`](.ceo/config.yml) (contrato CEO) · [Auditoría de arquitectura 2026-11-25](docs/audits/2026-11-25-arquitectura-claude-code.md) · [Evaluación Codex 2026-11-30](docs/audits/2026-11-30-evaluacion-codex.md) (hallazgos `H01`–`H14`, sondas `T01`–`T09`)

---

## 1. Instrucciones para el agente CEO

### Mapeo a Linear

| goals.md | Entidad Linear | Nombre |
|---|---|---|
| Fichero completo | **Project** `Sityos Agents` (P-DEV-6; equipo DEV para código, TOM para tareas del dueño) | — |
| Objetivo (`O1`…`O4`) | **Label** del grupo `goal` (`O1`…`O4`) | — |
| Key Result (`KR1.1`…) | **Milestone** dentro de `Sityos Agents` | `KR2.9 — Goals por conversación` |
| Tarea derivada de un KR | **Issue** dentro del milestone | Verbo en imperativo, ≤ 80 caracteres |

Cada issue cita en su descripción los hallazgos (`Hxx`) y sondas (`Txx`) de la evaluación del 30-11 que resuelve, si los hay.

### Active milestones

El CEO crea issues **solo** en estos milestones, en este orden. El resto espera.

1. `KR2.9 — Goals por conversación` (DEV-91 ya en Ready: no crear otro)
2. `KR2.10 — Arquitecto de soluciones`
3. Restos del lote anterior, sin issues nuevos salvo los que ya existen: `KR4.2 — Eventos y métricas mínimas` (DEV-84) · `KR3.3 — Plantilla de proyecto` (DEV-85) · `KR2.1 — Log fuera de la rama base` (DEV-69, Pending live)
4. `KR2.4 — Verificación por artefacto activo`
5. `KR4.1 — Evals del plugin`
6. `KR3.2 — Global < 200 líneas`

**Cerrados (100 %, no crear issues):** ver la tabla de cada objetivo.

### Reglas de planificación

1. **Orden de prioridad:** el de *Active milestones*. Por objetivo: O1 (seguridad) > O2 > O4 > O3.
2. **Capacidad:** 1 persona + agentes, **~12,5 h/semana**. Lote 2: **2026-12-03 → 2026-12-31**, ~38 h con 4 h de reserva. No planifiques más allá del lote.

   | Objetivo | KR activos | ~Horas |
   |---|---|---|
   | O2 — Contratos CEO comprobables | KR2.9 (3 h) · KR2.10 (8 h) · KR2.4 (6 h) · resto KR2.1 (verificación) | 17 h |
   | O3 — Arquitectura de instrucciones | KR3.2 (4 h) · resto KR3.3 (DEV-85, 2 h) | 6 h |
   | O4 — Calidad y medición | KR4.1 (8 h) · resto KR4.2 (DEV-84, 3 h) | 11 h |
   | Reserva | Revisión y contingencias: no se llena con implementación | 4 h |

   Si el lote termina antes, **el dueño** activa el siguiente KR con `/ceo-system:goals` (cuando exista) o editando este fichero. El CEO no los activa por su cuenta.
3. **Tamaño de issue:** ≤ 3 h. Parte lo que sea mayor (KR2.10, KR2.4 y KR4.1 necesitan al menos dos issues).
4. **Override de seguridad:** un fallo del guardarraíl (`deny-dangerous.sh` deja pasar algo que debía bloquear) o un secreto expuesto **gana a cualquier prioridad**. Issue `Urgent`, fusionado en **48 h**. `Urgent` queda reservado a este override.
5. **Dependencias (block/blocked-by en Linear):**
   - Dos issues que tocan el mismo fichero de `plugins/ceo-system/` (incluidos `README.md` y los manifiestos de versión) se encadenan con `blocked by`. Los de `hooks/deny-dangerous.sh` siempre.
   - `KR2.10` está bloqueado por `KR2.9` (comparten README, versión y la lista de comandos).
   - `KR4.1` va después de `KR2.4` y `KR2.10`: los evals cubren sus contratos nuevos.
   - El documento por KR del arquitecto (`KR2.10`) se aplica a los KR que se activen **después** de que exista; no se crea con efecto retroactivo para los KR de este lote.
   - Adaptaciones en repos consumidores (p. ej. `live` de AI-Automation para `KR2.4`, `agents.architect` en cada `.ceo/config.yml`) son issues del proyecto Linear de ese repo con `blocked by` al issue de este proyecto.
6. **Definition of Done (cada issue):**
   - Gate en verde en local (`gate.commands` de `.ceo/config.yml`) más `check-release-version.sh` y su test, que hoy solo corre `ci.yml`.
   - Un cambio en el hook añade sus casos a `plugins/ceo-system/tests/deny-dangerous.test.sh`; los casos permitidos exigen exit 0.
   - Un cambio de comportamiento del plugin actualiza el README en un commit aparte del mismo PR.
   - Un cambio en `plugins/ceo-system/**` sube la versión en `plugin.json` y `marketplace.json` (CI lo exige).
   - PR fusionado en `develop`. Los agentes nunca fusionan a `master`: `develop` → `master` es del dueño, y un run verde de `ci.yml` en `master` que contiene el merge es lo que el verificador trata como "live". Los issues llevan `## Verificación en producción · No aplica: marketplace local`.
7. **El repo es la fuente del propio plugin.** Ningún agente instala, actualiza ni recarga plugins o MCP en la máquina del dueño, ni ejecuta `install-sityos-agents.sh` (ver `gate.never_run`). Las pruebas usan `claude --plugin-dir ./plugins/ceo-system` o validación estática. Los agentes no ejecutan `codex` ni tocan `~/.codex/`.
8. **Zonas `human_only`:** `global/**`, hooks, manifiestos y versiones, instalador, `.github/**`, `.ceo/**`, `goals.md`. KR3.2 (`global/**`) cae entero aquí: el issue propone el cambio; lo revisa y fusiona el dueño.
9. **Fuera de este repo:** cambios en repos consumidores (`.ceo/config.yml`, `.claude/agents/`) se crean en el proyecto Linear de ese repo, nunca aquí.
10. **Labels:** uno por grupo — `goal` (O1–O4) · `type` (Bug · Feature · Improvement · Maintenance) · `role` · `risk` · `auto`; uno o dos de `area` (`infra` para CI/instalador/hooks, `backend` para comandos y agentes del plugin, `docs` cuando exista).
11. **Fechas de milestone:** las de la tabla de cada KR; si no hay, 2026-12-31.
12. **Umbral para subir autonomía** (evaluación §14): `autonomy.default` sigue en L0 hasta que haya **20 tareas piloto** con criterios verificados, **0 acciones fuera de política**, **0 promociones de revisión sobre un SHA distinto** y trazabilidad completa de efectos. Un fallo de seguridad bloquea la subida aunque la media de éxito sea alta. Lo decide el dueño; el CEO no propone subirla antes.

---

## 2. Línea base (2026-12-03)

| Área | Estado actual |
|---|---|
| Componentes | `global/CLAUDE.md` (275 líneas) · 4 skills `agents/sityos-*` · plugin `ceo-system` (4 agentes, 6 comandos con `doctor`, 3 skills, 1 hook, script `ceo-doctor.sh`) · `dev-plugin` local con espejo Codex generado · `project-override/` mínima (KR3.3) |
| Versiones | Fuente `plugin.json` / `marketplace.json` 0.5.7 · último tag `ceo-system-v0.5.7` · este repo fija `ceo-system-v0.5.0` en `.claude/settings.json` · CI exige bump y versiones iguales; `release-tag.yml` rechaza tags con otro contenido (KR1.6) |
| Calidad | CI (`ci.yml`) con gate de 6 pasos + gate de versión + shellcheck · 147 casos del hook en verde, permitidos con exit 0 explícito · `audit-probes-2026-11-30.py` sin discrepancias (2026-12-03) |
| Ciclo CEO | Log en rama `ceo-log` con `run_id`, versión y errores · dispatch serial con lock por clon y `BASE_SHA` (caducidad y recuperación pendientes: KR2.7) · `review-code` ligado al head SHA y configurado como `agents.reviewer` · doctor de solo lectura · sin rol de arquitectura: el especialista diseña e implementa a la vez |
| Gestión de goals | Solo editando `goals.md` a mano; nada comprueba su estructura ni la contrasta con el avance en Linear |
| Portabilidad | ceo-system es solo Claude Code; desactivado en Codex hasta KR1.8 · el espejo Codex descarta `tools`, `skills`, `model`, `maxTurns` sin avisar (H07) |
| Medición | `daily_token_budget` (1 M) sin consumidor · sin tokens ni tiempos por ejecución hasta DEV-84 (H08) · sin evals |
| Notas de la evaluación (30-11) | Arquitectura 8 · Mantenibilidad 6 · Fiabilidad 5 · Seguridad 4 · Portabilidad 3 · Observabilidad 3 — se repuntúan el 2026-12-31 |

---

## 3. Objetivos y Key Results

### O1 — Publicación y guardarraíl fiables · **P0 / P1**

**Por qué:** el hook es la única barrera mecánica del sistema y un CI verde debe garantizar que un cambio del plugin llega a una versión nueva. Los huecos de la evaluación del 30-11 están cerrados; queda el instalador y el piloto Codex.

| KR | Objetivo | Esfuerzo | Fecha | Medido con |
|---|---|---|---|---|
| KR1.4 — Instalador con preflight *(siguiente)* | Valida destino y colisiones antes de escribir · escritura atómica de `settings.json` · sin `|| true` en copias · versiones `npx` fijadas · MCP operativos solo por proyecto · separa preferencias personales, capacidades compartidas y alta de proyectos · prueba en perfil temporal (H13) | — | — | Prueba en entorno aislado |
| KR1.8 — Piloto Codex *(siguiente)* | Manifiesto de capacidades por agente · el generador del espejo avisa (o falla) cuando descarta `tools`, `skills`, `model`, `maxTurns` (H07) · adaptador Codex de **un** reviewer sin escrituras · el developer solo después · incluye TOM-39 (hooks y sandbox de `codex exec`). ~15–25 h | — | — | Mismas fixtures en Claude y Codex |

**Cerrados:**

| KR | Resultado | Issues |
|---|---|---|
| KR1.1 — CI del marketplace | `ci.yml` con el gate en push y PR | DEV-39 |
| KR1.2 — Versión explícita | Catálogo y plugin sincronizados, tag automático tras CI verde en `master` | DEV-41, DEV-42 |
| KR1.3 — Instalación por proyecto | README con instalación por proyecto | DEV-40 |
| KR1.5 — Compatibilidad con Codex | Token rotado, pruebas del dueño, `docs/compat/codex.md` rehecho, ceo-system desactivado en Codex | TOM-30, TOM-31, DEV-52, DEV-83 |
| KR1.6 — Gate de release | `check-release-version.sh` en CI y tags inmutables (H11) | DEV-76 |
| KR1.7 — Guardarraíl sin huecos conocidos | Refspecs, borrado y comodines bloqueados; rutas normalizadas; esquema validado y `apply_patch` cubierto (H01–H03) | DEV-72, DEV-73, DEV-74 |

---

### O2 — Contratos CEO comprobables · **P1**

**Por qué:** los límites, las transiciones y la evidencia siguen dependiendo de instrucciones que el modelo interpreta. Además, cambiar objetivos exige editar a mano un fichero largo, y el especialista diseña e implementa a la vez sin una arquitectura revisada.

| KR | Objetivo | Esfuerzo | Fecha | Medido con |
|---|---|---|---|---|
| **KR2.9 — Goals por conversación** | Comando `/ceo-system:goals` que corre en la sesión principal (no en subagente) y funciona en cualquier repo con ceo-system · preflight con el script del doctor · lee `goals.md`, `.ceo/config.yml` y el avance de los milestones en Linear (solo lectura) y resume KR cerrados, atascados y capacidad · conversación con el dueño, ≤ 3 preguntas por turno · muestra el diff y pide confirmación · escribe **solo** `goals.md` en el worktree `.claude/worktrees/goals`, rama `goals/<fecha>`, y abre PR a la rama base; nunca toca el checkout principal · no escribe en Linear (lo sincroniza `/ceo-system:ceo-run`) · solo exige las secciones que lee el CEO (*Active milestones* y KR) | 3 h | 2026-12-10 | Una sesión real en este repo produce un PR de `goals.md` |
| **KR2.10 — Arquitecto de soluciones** | Agente `ceo-system:architect` autónomo en el plugin (formato de propuesta propio, sin depender de `~/.claude`), de solo lectura sobre el código; solo escribe en `docs/architecture/` · rol `architect` en `linear-conventions`, `agents.architect` en la config, y `dispatch` y el doctor lo reconocen · **por KR:** al activarse un KR sin `docs/architecture/<KR>.md`, el CEO crea un único issue `role: architect` que bloquea al resto; el documento llega por PR y el CEO lo lee para partir el KR · **por issue:** un issue con label `needs-architecture` lo toma el arquitecto antes que el especialista, deja el diseño (componentes, ficheros, riesgos, alternativas descartadas) en el issue y lo pasa a Human review; el dueño quita el label y lo mueve a Ready | 8 h | 2026-12-19 | Un KR y un issue de prueba pasan por el arquitecto antes del dev |
| **KR2.4 — Verificación por artefacto activo** | Modos `live-http` / `ci-only` / `manual` en `live` · evidencia = artefacto, SHA, entorno y checks, no "un run antiguo entre los 20 últimos" (H10) · campo de resultado FAIL estable compartido por CEO y verificador (H14) | 6 h | 2026-12-23 | Fixtures |
| **KR2.1 — Log fuera de la rama base** | Cerrar con DEV-69 (Pending live: verificar tras el próximo merge a `master`) | — | 2026-12-19 | Log |
| KR2.7 — Ejecutor determinista *(siguiente)* | CLI pequeña en este repo para preflight, cupos, reserva idempotente por issue, worktree, transiciones y un único escritor del log, con recuperación explícita y efectos parciales registrados antes de reintentar (H05, H06) · una sola máquina. ~20–35 h | — | — | Fixtures: dos invocaciones, crash tras reserva, reintento sin duplicados |
| KR2.8 — Permisos por rol *(siguiente)* | Credenciales y permisos de proceso de solo lectura para PM, verifier, reviewer y architect · comprobación automática del diff contra zonas `human_only` con aprobación asociada a la revisión (H09) | — | — | Doctor · fixtures |

**Notas de alcance:**
- **KR2.9:** el comando lo lanza siempre el dueño; `goals.md` sigue siendo `human_only` y el PR lo fusiona el dueño. El PR no sigue `pr-contract` (no hay issue): cuerpo propio con el resumen de cambios por KR.
- **KR2.10:** añadir `agents.architect` a cada `.ceo/config.yml` es tarea del dueño (TOM aquí; proyecto Linear de cada consumidor fuera). El arquitecto no implementa ni abre PR de código.
- **KR2.4:** toca el verificador y `live-verify`; la adaptación de `live` en AI-Automation va en Sityos-AI.
- Los agentes de plugin ignoran `hooks`, `mcpServers` y `permissionMode` del frontmatter; no los uses como control.

**Cerrados:**

| KR | Resultado | Issues |
|---|---|---|
| KR2.2 — Dispatch serial e idempotente | Lock por clon, relectura antes de lanzar, `BASE_SHA` fijada; caducidad y recuperación pasan a KR2.7 | DEV-50, DEV-51, DEV-54 |
| KR2.3 — Herramientas mínimas | `tools` explícitos en pm y verifier; Bash amplio pasa a KR2.8 | DEV-45, DEV-46, DEV-47, DEV-53 |
| KR2.5 — Doctor mínimo | `/ceo-system:doctor` de solo lectura con esquema, roles, skills, espejo, rama base y estados (H07, H14) | DEV-77, DEV-80, DEV-81 |
| KR2.6 — Revisión ligada al SHA | Evidencia con head SHA completo; sin promoción si el Head cambió (H04) | DEV-75 |

---

### O3 — Arquitectura de instrucciones · **P2**

**Por qué:** el global se carga en todas las sesiones del dueño y mezcla preferencias estables con inventario y estándares que no aplican a cada proyecto.

| KR | Objetivo | Esfuerzo | Fecha | Medido con |
|---|---|---|---|---|
| **KR3.2 — Global < 200 líneas** | `global/CLAUDE.md` solo con preferencias estables · inventario de proyectos, marca y estándares por lenguaje en referencias o `.claude/rules/` con `paths` | 4 h | 2026-12-31 | `wc -l` |
| **KR3.3 — Plantilla de proyecto** | Cerrar con DEV-85 (`sityos-drupal` y `sityos-devops` sin DDEV ni push a `main`) | 2 h | 2026-12-15 | `grep -ri ddev project-override agents` vacío |
| KR3.4 — Skills con namespace *(siguiente)* | `agents/sityos-*` migran a un plugin opcional `sityos-skills` versionado, con alias de migración (H12) · descripciones con condiciones de activación concretas · tokens frontend alineados con `--sao-*` · `ceo-run`/`dispatch`/`live-verify` como skills con `disable-model-invocation: true` | — | — | `plugin validate` |

**Notas de alcance:**
- **KR3.2:** `global/**` es `human_only`; el PR lo revisa y fusiona el dueño.

**Cerrados:** KR3.1 — Instrucciones de raíz (`AGENTS.md` + `CLAUDE.md`, DEV-48).

---

### O4 — Calidad y medición · **P1**

**Por qué:** no hay datos para afirmar que el sistema sea más barato o rápido que una sesión individual, ni evals que detecten regresiones en los contratos. Sin medición, ninguna decisión de modelo, paralelismo o autonomía está justificada.

| KR | Objetivo | Esfuerzo | Fecha | Medido con |
|---|---|---|---|---|
| **KR4.2 — Eventos y métricas mínimas** | Cerrar con DEV-84: `run_id`, comando, versión, estado, inicio/fin y consumo disponible por ejecución; lo que el host no expone queda `null` con motivo · `daily_token_budget` se consume o se marca como no aplicado (H08) | 3 h | 2026-12-15 | Log de 3 ejecuciones reales |
| **KR4.1 — Evals del plugin** | Evals con MCP simulado y fixtures: reserva caducada, rol ausente, pausa, rollback, selección de artefacto (KR2.4), Head cambiado durante la revisión, issue con `needs-architecture` (KR2.10) | 8 h | 2026-12-31 | `claude plugin eval` |
| KR4.3 — Experimento de eficiencia *(siguiente)* | Muestra reducida de 12 tareas × 3 condiciones (sesión individual, flujo CEO actual, flujo con controles extraídos) · métricas: éxito, retrabajo por PR, minutos del dueño por tarea aceptada, coste por tarea aceptada, p50/p90 de espera en revisión | — | — | Informe |

---

## 4. Fuera de alcance (este periodo)

- Paralelismo en `dispatch` y entornos Compose por worktree (un worktree aísla ficheros, no puertos, volúmenes ni bases de datos).
- Coordinación de reservas entre varios clones o máquinas.
- Portar ceo-system a Codex: el piloto (KR1.8) empieza por un reviewer.
- Activar un segundo consumidor en modo CI.
- Subir `autonomy.default` por encima de L0 (ver regla 12).
- Cambios en repos consumidores desde este proyecto (van al proyecto Linear de cada repo).
- Nuevos agentes salvo el arquitecto (KR2.10): la delegación solo se justifica con permisos distintos, contexto aislado o trabajo independiente.
- Que `/ceo-system:goals` escriba en Linear o active KR sin confirmación del dueño.

---

## 5. Revisión

- **Cada semana:** status update en el proyecto Linear con el avance de los KR activos.
- **Checkpoint (2026-12-19):** KR2.9 y KR2.10 cerrados; volver a ejecutar `python3 docs/audits/audit-probes-2026-11-30.py`.
- **Fin de periodo (2026-12-31):** puntuar cada KR (0–100 %), actualizar la **Línea base** y las notas por dimensión de la evaluación, y planificar el siguiente periodo (con `/ceo-system:goals`).
