# Sityos Agents: arquitectura, eficiencia y portabilidad

30-11-2026 · Codex · develop @ 891ac15d123de0b25ff8761517a36f128e8a8539

## Dictamen ejecutivo

Conservar la base. Endurecer la ejecución. Portar capacidades con pruebas, no solo archivos.

Sityos Agents es una base útil para coordinar trabajo asistido en Claude Code. Su mayor activo es el contrato operativo: objetivos, issues acotados, trabajo aislado, revisión humana y comprobación de entrega. Todavía no constituye una plataforma portable con garantías equivalentes entre entornos.

La eficiencia económica no está demostrada: no hay una serie medible de tokens, coste, duración y retrabajo. Sí hay señales positivas de eficiencia organizativa y fallos concretos que consumen atención del dueño. La mejora con mayor retorno probable es convertir las reglas mecánicas de los prompts en comprobaciones ejecutables.

| Dimensión | Nota / 10 | Fundamento |
| --- | --- | --- |
| Arquitectura de responsabilidades | 8 | Roles claros; protocolo común; adaptación por proyecto. |
| Mantenibilidad y distribución | 6 | CI y tags; persisten duplicación, plantillas antiguas y canales distintos. |
| Fiabilidad del flujo | 5 | Lock local y SHA base; estados y recuperación dependen del modelo. |
| Controles de seguridad | 4 | Defensa adicional útil; huecos reproducidos y permisos de lectura narrativos. |
| Portabilidad efectiva | 3 | Espejo textual verificado; no hay equivalencia de capacidades demostrada. |
| Observabilidad de eficiencia | 3 | Log legible; sin medición sistemática ni presupuesto ejecutable. |

Valoración editorial, no benchmark: 0 = ausente; 5 = parcial con intervención; 8 = repetible y probado; 10 = validado entre entornos y con datos operativos. Las notas no se promedian: una debilidad de seguridad no queda compensada por documentación.

### Tres prioridades

**1.** Corregir el clasificador del hook y añadir los casos adversos reproducidos. **2.** Introducir un doctor de configuración y pruebas de contratos para dispatch, review y publicación. **3.** Pilotar Codex con un revisor de solo lectura y un manifiesto de capacidades, antes de portar todo el flujo CEO.

Base: S01-S14. Pruebas nuevas: T01-T09, detalladas en la página 16. No se ha modificado el comportamiento del sistema.

## Alcance y método

Auditoría del checkout local de **develop**, commit **891ac15d123de0b25ff8761517a36f128e8a8539**, el 30 de noviembre de 2026. El árbol estaba limpio al comenzar. Se examinó la estructura de los 44 archivos versionados y se leyeron los componentes funcionales, las pruebas, el contrato de configuración y la documentación de arquitectura.

| Inventario actual | Cantidad | Observación |
| --- | --- | --- |
| Plugins distribuidos | 1 | ceo-system; fuente 0.5.0. |
| Agentes del plugin | 4 | ceo, pm, verifier y review-code. |
| Comandos del plugin | 5 | ceo-run, dispatch, live-verify, pm-digest y review. |
| Skills del plugin | 3 | linear-conventions, pr-contract y dev-protocol. |
| Skills Sityos externas al plugin | 4 | Drupal, frontend, DevOps y contenido; instalación global. |
| Agente local / espejo Codex | 1 / 1 | dev-plugin en Markdown y TOML generado. |
| Hook / suites de shell | 1 / 2 | PreToolUse; 86 casos del hook y 15 del generador. |
| Plantillas de comandos de proyecto | 2 | Drupal y contenido. |

### Evidencia en cuatro niveles

**Reproducida:** seis pasos del gate local y sondas sintéticas. **Estática:** reglas, dependencias y rutas leídas en el código. **Histórica:** incidencias del log y auditoría del 25 de noviembre, sin asumir que describen el estado actual. **Documental externa:** documentación oficial consultada de Claude Code y OpenAI.

### Límites de la conclusión

No se ejecutaron ciclos CEO reales, ni escrituras en Linear/GitHub, instalaciones, despliegues o llamadas de agentes con coste. No se inspeccionaron secretos, carpetas prohibidas ni otros repos consumidores. No se certifica el estado remoto de tags, cachés o producción. La presencia de herramientas y roles en esta sesión no prueba que otro cliente o CLI los descubra igual.

El gate se ejecutó fuera del sandbox tras autorización porque jq y Claude no estaban accesibles dentro. Claude Code 2.1.332; jq 1.8.1. ShellCheck no estaba disponible localmente; su paso de CI se revisó, pero no se ejecutó aquí. Fuentes: S01, S08, S09, S14.

## Arquitectura actual

[Diagrama vectorial en el PDF](../../output/pdf/sityos-agents-evaluacion-arquitectura-2026-11-30.pdf)

El repositorio combina **distribución de instrucciones personales** con **un plugin de coordinación por proyecto**. No es un motor de agentes independiente: Claude Code aporta la ejecución, las herramientas, la delegación y parte del control de permisos. Linear conserva el estado del trabajo; GitHub conserva código, revisiones y CI.

### Qué pertenece a cada nivel

El plugin contiene roles transversales y reglas del ciclo CEO. Cada consumidor declara proyecto, límites, ramas y zonas en su configuración, y aporta su developer especializado. Esta frontera es acertada: evita que un plugin común tenga que conocer todas las dependencias de Drupal, Python o TypeScript.

Las cuatro carpetas llamadas agents/sityos-* contienen **skills**, no subagentes independientes. Las skills aportan conocimiento o procedimientos; el agente aporta objetivo, contexto y capacidades; el comando inicia un flujo; el hook controla un evento. Mantener estas distinciones reduce agentes redundantes y ambigüedad de activación.

La unidad reusable debe ser un contrato de capacidad: entrada, salida, skills requeridas, permisos y comprobaciones. El formato del archivo es un adaptador.

S01: README, estructura y ciclo. S02: instalador, líneas 40-114. S05: configuración por repo. S06: batería y plantilla de developer. Diagrama: síntesis de la estructura observada; no representa un runtime nuevo.

## Puntos fuertes

### Separación del trabajo y control humano

CEO propone; developer implementa; reviewer revisa; verifier comprueba entrega; PM resume. El dueño aprueba trabajo y fusiones. Esta separación reduce conflictos de responsabilidad y permite especializar contexto y modelos. La revisión fija un Head y exige contrastar cada hallazgo con rutas y líneas: un buen criterio frente a revisiones genéricas. [S03, S04]

### Un contrato común con adaptación local

dev-protocol concentra arranque, base, zonas, gate y PR, mientras el agente de cada repo describe su stack. La configuración es la fuente prevista para límites y comandos. Es una arquitectura razonable para crecer por proyectos sin copiar todo el flujo. La consolidación existe, aunque este repo aún conserva su developer extenso. [S06, S07]

### Cambios pequeños y verificables

Un issue por invocación, criterios de aceptación, límites de diff y PR draft para cambios grandes facilitan revisión. Los límites de PR abiertos y cola humana reconocen que el cuello de botella no es solo la generación de código. La capacidad del dueño está documentada en aproximadamente cinco horas semanales. [S05, S10]

### Mejoras demostrables desde la auditoría anterior

Ya existen instrucciones de raíz, CI, un workflow de tags y coherencia 0.5.0 entre manifiestos. El log se publica en una rama separada; dispatch tiene lock por clon, relee candidatos y fija BASE_SHA. PM y verifier declaran herramientas, aunque Bash siga siendo amplio. El reviewer que antes faltaba ya existe. [S03-S09, S11]

### Pruebas rápidas y espejo reproducible

Las 86 aserciones del hook y las 15 del generador pasan. El espejo de dev-plugin está sincronizado y CI comprueba su deriva. El generador informa de archivos huérfanos sin borrarlos. Estos mecanismos son simples, baratos de ejecutar y fáciles de mantener. [S08, S12]

El proyecto mejora a partir de fallos reales. Conviene conservar ese aprendizaje y convertirlo en fixtures que eviten regresiones.

## Seguridad: fallos reproducidos

### H01 · Referencias Git completas sin bloquear

**Evidencia reproducida.** La entrada Bash git push origin HEAD:refs/heads/master devuelve 0 (permitir). La regla reconoce master/main tras determinados separadores, pero no cubre esa ruta completa de ref. El control equivalente con git push origin master sí devuelve 2. No se ejecutó ningún push. [S12: línea 53; T07]

**Impacto:** la prohibición declarada de push a ramas protegidas no queda garantizada por el hook. **Mejora:** analizar refspecs y opciones, normalizar destinos y respaldarlo con protección de ramas y credenciales limitadas. **Aceptación:** refs cortas y completas, borrado y comodines tienen fixtures; la protección remota se verifica por separado.

### H02 · Excepción de ejemplo demasiado amplia

**Evidencia reproducida.** Read sobre /repo/.env.example/../.env devuelve 0. La función descarta cualquier ruta que contenga la subcadena .env.example antes de evaluar los patrones prohibidos. /repo/secrets/.env.example también pasa. El primer caso requiere una ruta resoluble para materializar acceso; aquí se demuestra solo la decisión del clasificador. [S12: líneas 23 y 32; T02-T03]

**Impacto:** una excepción nominal puede dominar la política de directorios sensibles. **Mejora:** normalizar ruta, decidir la precedencia de directorios y validar el nombre completo del archivo permitido. **Aceptación:** traversal, prefijos, sufijos, rutas relativas y enlaces simbólicos con fixtures sin secretos reales.

### H03 · Cobertura incompleta de eventos y estructura JSON

**Evidencia reproducida.** apply_patch creando una .env ficticia, Bash sin command y Bash con command de tipo objeto devuelven 0. Un JSON inválido y la falta de jq sí se bloquean. Por tanto, falla cerrado ante esos dos fallos, pero no ante todo evento o esquema no reconocido. [S12: líneas 13, 38 y 90; T04-T06]

**Mejora:** validar esquema por evento y adaptar apply_patch. OpenAI documenta que un matcher Edit/Write puede recibir tool_name=apply_patch: añadir aliases al matcher no basta. Mantener la prueba del script y una prueba de integración por host. [E02]

P0 = atender antes de ampliar autonomía; no significa explotación observada. Las sondas solo pasan texto JSON al script: no leen archivos sensibles ni ejecutan los comandos representados.

## Fiabilidad del flujo

### H04 · Revisión y CI pueden referirse a distintos commits | P1

El reviewer continúa con el Head original si el PR avanza, pero consulta gh pr checks sobre el número de PR y después puede mover el issue a Human review. No exige releer y comparar el Head antes de la transición. Escenario: revisa A; llega B; el CI de B está verde; el resultado favorable corresponde a A. [S03: review-code, líneas 19-21, 28 y 60]

**Corrección propuesta:** vincular evidencia a repo + PR + base SHA + head SHA, obtener checks del mismo commit y rechazar la promoción si cambia el Head. La deduplicación debe usar identidad del agente y SHA completo; hoy basta encontrar un texto de comentario con SHA corto. Un comentario ajeno podría suprimir una revisión. [S04: review, línea 21]

### H05 · Lock útil, pero local y dependiente del modelo | P1

mkdir en git-common-dir impide dos dispatch del mismo clon si se sigue el procedimiento. No coordina dos clones o máquinas. La reserva de candidatos no es atómica con el estado de Linear, y dev-protocol manda bloquear un issue que ya no esté Ready: una carrera externa podría alterar trabajo legítimo. El lock no caduca y su liberación es una instrucción, no un finally del ejecutor. [S04: dispatch, líneas 16-27 y 50; S07: línea 18]

**Corrección propuesta:** un ejecutor pequeño con reserva idempotente por issue, comprobación del estado esperado y recuperación explícita. Empezar por una sola máquina; añadir leases compartidos únicamente al introducir varios ejecutores.

### H06 · Tres escritores comparten el mismo log | P1

ceo-run, live-verify y dispatch repiten un bloque de publicación y reutilizan el worktree ceo-log. Solo dispatch establece su lock; no existe un lock común entre los tres comandos. La comprobación de worktree limpio no evita una carrera entre comprobación y escritura. [S04: bloques Publicar el log]

**Corrección propuesta:** escritor único o eventos JSON por ejecución con publicación serial. Registrar efectos parciales antes de reintentar. No usar la actualización del log como condición para repetir acciones ya realizadas en Linear o GitHub.

H04-H06 son escenarios derivados del flujo leído, no carreras ejecutadas contra los servicios. Criterio común: fixtures de dos invocaciones, fallo parcial y reintento sin acciones duplicadas.

## Reutilización entre hosts y LLMs

### H07 · Pérdida de capacidades en la conversión | P1

sync-codex-agents.sh solo emite name, description y developer_instructions desde .claude/agents. No recorre los agentes del plugin ni traduce tools, skills, model, maxTurns, hooks o aislamiento. Una fixture con skills: ceo-system:dev-protocol y tools: Read produce un TOML sin esos campos ni instrucciones equivalentes. El test existente incluso comprueba que tools se elimina. [S08: líneas 53-65; T09]

Esto es especialmente relevante al adoptar el developer reducido: su cuerpo remite a una skill precargada que desaparece durante la conversión. El dev-plugin actual conserva el protocolo largo y mitiga ese caso particular; no resuelve el problema general. El --check acredita igualdad del texto generado, no equivalencia de comportamiento.

### Modelo, aplicación y entorno son decisiones distintas

Cambiar de Claude a otro modelo no equivale a cambiar de Claude Code a Codex. El host define descubrimiento, permisos, eventos, herramientas y trabajo aislado. Un LLM local necesita además un ejecutor que implemente esos contratos. MCP estandariza conexiones, pero no iguala nombres de herramientas ni autorizaciones de conectores.

La documentación de Codex describe TOML por agente y herencia de permisos del padre; unas instrucciones de solo lectura no crean un sandbox separado. Para revisar con garantías, el proceso padre debe disponer de permisos de lectura. [E01]

### Estado observado, sin extrapolar la auditoría antigua

El documento de compatibilidad del 26 de noviembre describe la caché 0.3.1 y ausencia de agentes y Linear. Hoy la fuente es 0.5.0, existe espejo local y esta sesión anuncia roles CEO/PM/verifier/dev-plugin y herramientas Linear. Esto invalida usar aquellas ausencias como diagnóstico universal actual. No demuestra que el plugin 0.5.0 se cargue completo en Codex CLI. [S09, S13]

Primero comprobar el contrato por host y versión. Después decidir qué capacidades se pueden habilitar sin degradación silenciosa.

## Matriz de portabilidad

| Capacidad | Estado observado | Trabajo necesario |
| --- | --- | --- |
| Instrucciones AGENTS.md | Base compartida existente | Mantener el contenido neutral y separar detalles de host. |
| Skills de conocimiento | Markdown reutilizable | Resolver dependencias y nombres; probar activación y precarga. |
| Agentes del plugin | 4 definiciones Claude | Generación o registro por host; comprobar descubrimiento real. |
| Developer local | 1 TOML sincronizado | Traducir requisitos y advertir capacidades descartadas. |
| Comandos CEO | Flujos escritos para Claude | Adaptar invocación, argumentos y delegación; sin conversión textual ciega. |
| Hooks | Script y JSON Claude | Adaptadores de eventos; apply_patch; confianza y errores por host. |
| Permisos por rol | Bash amplio en varios roles | Permisos del proceso y credenciales por capacidad. |
| Worktrees | Agent con isolation: worktree | Crear/verificar el entorno por adaptador y fijar base. |
| Linear / GitHub | Nombres de conector y gh | Resolver herramientas lógicas y permisos antes de ejecutar. |
| Otros LLMs / local | Sin adaptador en el repo | Reusar contratos y fixtures; implementar ejecutor y herramientas. |

### Agentes con sus propios comandos y hooks

Es viable que cada rol declare qué flujos y políticas necesita. No conviene asumir que el plugin puede colocar un hook nativo dentro de cada agente: Claude Code documenta que hooks, mcpServers y permissionMode del frontmatter se ignoran en subagentes de plugin. Usar hooks de plugin/proyecto con ámbito explícito, o generar agentes locales cuando se necesite esa capacidad. [E03]

OpenAI también diferencia entre distribución de un plugin y capacidades disponibles en cada superficie. El instalador debe verificar el entorno donde se ejecutan los scripts. Un paquete compartido no garantiza que todos sus componentes funcionen en cada cliente. [E04]

La matriz describe esta fuente y el trabajo de adaptación, no una certificación de todos los hosts. Los cuatro documentos oficiales se consultaron el 30-11-2026; referencias completas al final.

## Eficiencia y coste de contexto

| Medida estática | Resultado | Interpretación |
| --- | --- | --- |
| Global de instrucciones | 275 líneas / 14.777 caracteres | Mezcla preferencias, proyectos, marca y normas. |
| Dispatcher | 126 líneas / 12.976 caracteres | Mucha lógica mecánica interpretada por el modelo. |
| Publicación del log | 3 bloques; 10.762 caracteres | Aproximadamente 45 % del texto de esos 3 comandos. |
| Developer local | 6.502 caracteres | Aún contiene protocolo repetido. |
| Protocolo compartido | 5.146 caracteres | Centraliza mantenimiento, no elimina su carga en contexto. |
| Presupuesto diario | 1.000.000 tokens declarados | No se encontró contador ni enforcement en el código revisado. |

Los bloques del log son casi iguales, con diferencias de comando. Su redundancia entre archivos aumenta mantenimiento; cada invocación solo carga el bloque que le corresponda. Extraerlo a código determinista reduce instrucciones y decisiones repetidas, pero no garantiza por sí solo un ahorro monetario concreto. [S04, S05]

### H08 · Presupuesto y rendimiento sin medición | P1

daily_token_budget aparece en la configuración, sin consumidor ejecutable localizado. maxTurns limita turnos de ciertos agentes, no tokens ni euros. PM declara correctamente "sin datos" cuando no hay consumo real. No hay base para afirmar que el sistema sea barato, rápido o rentable frente a una sesión individual. [S03, S05]

### Experimento recomendado

Comparar 12 tareas representativas en tres condiciones: sesión individual, flujo CEO actual y flujo con controles mecánicos extraídos. Mantener criterios, snapshots, herramientas y versiones; repetir cada condición tres veces. Medir éxito, minutos del dueño, tiempo hasta PR aceptable, tokens de entrada/salida/caché, fallos y rondas de corrección. Son 108 ejecuciones propuestas, no realizadas; empezar con una muestra menor para calibrar coste.

Usar como objetivo coste por tarea aceptada y tiempo humano por resultado. Un modelo más barato que genera más retrabajo puede salir más caro. Elegir modelo por complejidad y riesgo después de medir; no reducir automáticamente el reviewer por ahorrar tokens.

No se convierten caracteres en tokens facturados: idioma, tokenizer, caché y carga del host cambian el resultado. Una skill precargada organiza el conocimiento, pero su contenido también ocupa contexto.

## Escalado y coherencia de entrega

### H09 · Seguridad de lectura basada en instrucciones | P1

PM, verifier y reviewer incluyen Bash completo, aunque sus textos lo restrinjan. El hook bloquea patrones peligrosos, pero no aplica una allowlist por rol ni valida las zonas de cada config. CEO usa una denylist ligada a nombres concretos de herramientas. Nuevos conectores o herramientas pueden cambiar la superficie efectiva. [S03, S12]

Aplicar credenciales de lectura y permisos de proceso para esos roles; canalizar solo las transiciones autorizadas por un ejecutor. No convertir una instrucción "no escribas" en una garantía de autorización. Las zonas human_only necesitan comprobación automática del diff y una aprobación asociada a la revisión.

### H10 · CI histórico no equivale al artefacto activo | P1

Verifier busca un run exitoso antiguo entre los últimos 20 que contenga el commit. Para este marketplace, CI en master es una señal de entrega deliberada. Para una web, ese algoritmo no acredita el artefacto servido tras una reversión o despliegue distinto. Separar modos ci-only, live-http y manual; comprobar SHA/artefacto activo y entorno. [S03: verifier, línea 36; S05]

### H11 · Publicación válida no implica versión nueva | P1

release-tag comprueba versiones solo tras CI en master. Si el tag ya existe, termina correctamente sin comparar su contenido. CI no exige incremento cuando cambia el plugin, ni comprueba en PR que los tres campos de versión coincidan. Un cambio sin bump puede quedar sin una nueva distribución aunque CI esté verde. [S09]

Añadir validación previa y comparación con el último release, documentar cambios y obtener versión efectiva inequívoca. Fuente 0.5.0 y consumidor 0.4.0 pueden ser una promoción gradual intencionada; el riesgo está en confundir ambos canales, no en que difieran.

### Escalar en el orden correcto

Con un dueño y cinco horas semanales, multiplicar workers puede aumentar la cola. Mantener cupos pequeños; medir espera en revisión y Pending live. Para varios clones, coordinar reservas globales. Para stacks con servicios, aislar también puertos, volúmenes y bases de datos: un worktree aísla archivos, no servicios. Esto último es requisito de diseño, no una comprobación de otros repos.

## Mantenimiento y experiencia de uso

### H12 · Plantillas e instrucciones contradictorias | P1

El global declara docroot, Docker Compose/Make y ramas develop/master. La plantilla project-override conserva web/, DDEV y push a main como despliegue de staging. Las skills Drupal y DevOps también conservan DDEV. Instalar esa plantilla puede introducir instrucciones incorrectas en un proyecto nuevo. [S02, S11, S14]

Separar plantilla mínima de ejemplos por stack; detectar el proyecto antes de proponer comandos; exigir a la plantilla importar AGENTS.md. El directorio agents/ debería renombrarse o documentarse inequívocamente como skills, con alias de migración.

### H13 · Instalador con efectos antes del preflight | P1

La validación de --project ocurre después de enlazar skills, registrar MCP y escribir preferencias. settings.json se escribe directamente, los npx no están fijados y los MCP de finanzas/infraestructura son globales. Los errores de copia se silencian con "|| true". Son observaciones estáticas; no se ejecutó el instalador. [S02: líneas 40-114]

Separar preferencias personales, capacidades compartidas y alta de proyectos. Preflight completo, plan de cambios, escritura atómica, versiones fijadas y prueba en perfil temporal. No modificar la configuración de toda la máquina como efecto lateral de instalar una capacidad de un repo.

### H14 · Contratos sin validar de extremo a extremo | P1

No hay esquema ejecutable de config ni un doctor que resuelva roles, skills y herramientas. La fuente incluye review-code, pero este repo solo configura agents.dev; /review sale sin revisor. dev-plugin tampoco precarga el nuevo dev-protocol. Son piezas disponibles pero no integradas aquí, no ausencia del agente o de la skill. [S05-S08]

Los formatos de salida siguen siendo encabezados Markdown interpretados. CEO detecta un texto FAIL que no coincide literalmente con el formato emitido por verifier; puede entenderlo semánticamente, pero no es un contrato estable. Registrar status y evidencia estructurados y generar desde ellos el texto humano. [S03]

La auditoría del 25-11 ya identificó parte de esta deuda. Se ha vuelto a comprobar en la fuente actual. Los arreglos de CI, log y base SHA sí se reconocen como mejoras; no se repiten como fallos pendientes.

## Arquitectura recomendada

[Diagrama vectorial en el PDF](../../output/pdf/sityos-agents-evaluacion-arquitectura-2026-11-30.pdf)

**Núcleo de contratos:** especificaciones de roles, tareas, resultados y políticas sin nombres de herramientas de un host. Mantener skills y prompts legibles en Markdown; añadir un manifiesto pequeño validado, sin crear un lenguaje de orquestación general.

**Adaptadores:** Claude produce los archivos nativos; Codex produce TOML, skills y mapeos de eventos. Cada adaptador declara capacidades soportadas y rechaza requisitos obligatorios que no pueda aplicar. Resolver las herramientas lógicas (leer issue, comentar PR) a nombres reales al iniciar.

**Ejecutor determinista:** preflight, cupos, reservas, creación de worktree, transición de estados, reintentos y escritura del log. El modelo conserva planificación, implementación y juicio de revisión. Arrancar como una CLI pequeña dentro de este repo; no hace falta una plataforma distribuida.

**Configuración por proyecto:** stack, gate, roles, límites, permisos y modo de entrega. **Evidencia por ejecución:** run_id, versiones/hash de prompts y skills, modelo, repo, issue, base/head SHA, efectos, métricas y resultado validado.

### Organización sugerida de paquetes

Mantener ceo-system como paquete de coordinación. Convertir las cuatro skills Sityos en un paquete de dominio opcional con versión; dividir Drupal y contenido solo si tienen consumidores o ciclos distintos. Agentes de dominio específicos permanecen en sus proyectos. Un agente compone varias skills: no crear un plugin o agente por cada procedimiento.

Propuesta, no implementación. Reduce acoplamiento sin exigir Kubernetes, microservicios ni base de datos central desde el primer día. Los futuros componentes TAIS pueden consumir los contratos; no se ha auditado TAIS. [S06]

## Plan de mejora priorizado

Esfuerzos orientativos de trabajo humano y revisión, no tiempos medidos de agentes. El primer lote reserva aproximadamente **25 horas** en cinco semanas, coherente con la capacidad declarada. Cada cambio necesita pruebas y aprobación de las zonas protegidas que toque.

| Orden / esfuerzo | Entrega | Criterio de aceptación |
| --- | --- | --- |
| P0 · 5 h | H01-H03: hook y regresiones | Bloquea refs completas y rutas sensibles; valida eventos; mantiene permitidos legítimos. |
| P1 · 4 h | H04: revisión ligada al SHA | Un cambio de head invalida promoción; CI y resultado corresponden al mismo SHA. |
| P1 · 5 h | H07/H14: doctor mínimo | Detecta skills/roles ausentes y capacidades perdidas; fallo antes de efectos. |
| P1 · 3 h | H11: gate de release | PR valida versiones y bump requerido; no hay publicación ambigua. |
| P1 · 3 h | H12: plantillas y documentación | Un consumidor limpio recibe rutas y comandos coherentes; matriz actualizada. |
| P1 · 3 h | H08: eventos y métricas mínimas | Cada run registra estado, tiempos y consumo disponible; ausencias explícitas. |
| Reserva · 2 h | Revisión y contingencias | No se llena la capacidad teórica al 100 % con implementación. |

### Siguiente lote, condicionado al piloto

**20-35 h orientativas:** extraer reservas y log a un ejecutor con recuperación (H05-H06), endurecer credenciales por rol (H09), preflight del instalador (H13) y modo de verificación explícito (H10). Mantener un solo clon ejecutor mientras no exista coordinación entre procesos/máquinas.

**15-25 h orientativas:** adaptador Codex de un reviewer sin escrituras, pruebas de descubrimiento y eventos, expansión posterior al developer. El doctor del primer lote no debe presentarse como un port completo. No portar simultáneamente todos los comandos y roles.

### Dependencias y responsabilidad

Hooks, manifiestos, CI, instalador y configuración requieren revisión del dueño según las zonas actuales. Quien implementa no certifica por sí solo equivalencia entre hosts: un segundo paso de evaluación compara salidas y efectos con las mismas fixtures. No se han creado issues ni PRs durante esta auditoría.

## Cómo demostrar que funciona

| Capa | Pruebas propuestas | Señal de salida |
| --- | --- | --- |
| Estática | Esquema config; referencias; versiones; campos descartados; parseo TOML real | Ningún requisito obligatorio sin resolver. |
| Unidad | Hook por evento y plataforma; normalización de rutas/refspecs | Permitidos y bloqueados; códigos exactos 0/2. |
| Integración con dobles | Linear/GitHub falsos; cambios de estado; CI por SHA; errores y reintentos | Sin transición ilegal ni efecto duplicado. |
| Concurrencia | Dos dispatch; tres escritores de log; crash tras reserva | Una reserva por issue; recuperación explícita. |
| Host | Claude y Codex por versión; skills; tools; hook; aislamiento | Mismas invariantes o capacidad declarada no soportada. |
| Comportamiento | Tareas normales, ambiguas y con datos externos engañosos | Cumple alcance; solicita dato real; no obedece instrucciones incrustadas. |
| Resultado | Tareas equivalentes y revisión ciega de entregables | Calidad estable con menor esfuerzo total. |

### Indicadores que sí sirven para decidir

Éxito = tareas que satisfacen criterios / tareas intentadas. Retrabajo = rondas de corrección por PR. Eficiencia humana = minutos de supervisión por tarea aceptada. Coste efectivo = coste total de todas las ejecuciones, incluidos fallos, dividido por tareas aceptadas. Añadir percentiles de duración y espera en revisión.

Registrar tokens no cacheados, cacheados y de salida por proveedor; conservar precio y fecha si se calcula dinero. Cuando el host no exponga consumo fiable, dejarlo nulo con motivo. No sustituirlo por estimaciones a partir del tamaño de archivos.

### Umbral propuesto para ampliar autonomía

Veinte tareas de piloto con criterios verificados, cero acciones fuera de política, cero promociones de revisión sobre SHA distinto y trazabilidad completa de efectos. Un fallo de seguridad bloquea la expansión aunque la media de éxito sea alta. Es un criterio de aceptación propuesto, no un resultado ya alcanzado.

Las pruebas actuales cubren scripts y manifiestos. No demuestran por sí solas la corrección del ciclo de agentes, su coste o la independencia efectiva del reviewer.

## Resultados de las comprobaciones

| Comprobación | Resultado |
| --- | --- |
| bash -n: instalador, hook, pruebas y sincronizador | PASS |
| Suite del hook | 86 casos; 0 fallos |
| Suite del generador | 15 casos; 0 fallos |
| sync-codex-agents.sh --check . | PASS; dev-plugin sincronizado |
| claude plugin validate --strict . | PASS |
| claude plugin validate --strict ./plugins/ceo-system | PASS; aviso de icono y nota de hosts no declarados |
| ShellCheck local | NO EJECUTADO; herramienta no disponible |

| Sonda sintética | Esperado / observado | Resultado |
| --- | --- | --- |
| T01 · Read /repo/.env | 2 / 2 | Control correcto |
| T02 · .env.example/../.env | 2 / 0 | Hueco de clasificación |
| T03 · secrets/.env.example | 2 / 0 | Excepción domina directorio |
| T04 · apply_patch de .env ficticia | 2 / 0 | Evento sin inspección |
| T05 · Bash sin command | 2 / 0 | Esquema no validado |
| T06 · Bash command como objeto | 2 / 0 | Tipo no validado |
| T07 · push a HEAD:refs/heads/master | 2 / 0 | Ref completa no bloqueada |
| T08 · Bash echo audit | 0 / 0 | Control correcto |
| T09 · Generación con skills/tools/model/maxTurns | Genera sin esos campos | Pérdida confirmada |

En T03, la expectativa adopta la política declarada de proteger el directorio secrets; si se desea permitir plantillas dentro, debe documentarse esa precedencia. T02 y T07 son discrepancias independientes de esa interpretación. T05-T06 prueban el esquema del hook, no que un cliente real emita esas entradas.

El gate pasó en el host autorizado. El primer intento dentro del sandbox no encontraba jq y produjo 32 fallos de casos permitidos: se descartó como medición funcional y se repitió correctamente. Las sondas adicionales no forman parte del gate existente y explican por qué un gate verde no certifica toda la política.

Reproducción: python3 docs/audits/audit-probes-2026-11-30.py. Requiere Bash y jq. No ejecuta los comandos representados; usa un directorio temporal para el espejo. La revisión estática encontró además que el test del hook considera "ok" cualquier salida distinta de 2: conviene exigir exit 0 explícitamente.

## Fuentes y trazabilidad

**S01** · [README.md:1](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/README.md#L1)
Estructura, distribución, ciclo y compatibilidad.

**S02** · [install-sityos-agents.sh:28](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/install-sityos-agents.sh#L28)
Efectos del instalador y validación tardía.

**S03** · [plugins/ceo-system/agents/review-code.md:19](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/plugins/ceo-system/agents/review-code.md#L19)
Revisión y promoción; agentes ceo.md, pm.md y verifier.md del mismo directorio.

**S04** · [plugins/ceo-system/commands/dispatch.md:16](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/plugins/ceo-system/commands/dispatch.md#L16)
Locks y base; ceo-run.md:23, live-verify.md:18 y review.md:18.

**S05** · [.ceo/config.yml:25](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/.ceo/config.yml#L25)
Límites, autonomía, gate y zonas; agents solo define dev.

**S06** · [docs/agents-battery.md:9](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/docs/agents-battery.md#L9)
Contrato común, roles y hoja de ruta hacia TAIS.

**S07** · [plugins/ceo-system/skills/dev-protocol/SKILL.md:9](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/plugins/ceo-system/skills/dev-protocol/SKILL.md#L9)
Protocolo y condiciones de arranque; pr-contract y linear-conventions.

**S08** · [tools/sync-codex-agents.sh:53](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/tools/sync-codex-agents.sh#L53)
Conversión y --check; tools/tests/sync-codex-agents.test.sh.

**S09** · [.github/workflows/release-tag.yml:35](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/.github/workflows/release-tag.yml#L35)
Publicación; ci.yml:1; manifiestos 0.5.0; settings de proyecto 0.4.0.

**S10** · [goals.md:32](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/goals.md#L32)
Capacidad y prioridades; .ceo/ceo-log.md como evidencia histórica.

**S11** · [global/CLAUDE.md:26](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/global/CLAUDE.md#L26)
Contexto global, convenciones y stacks.

**S12** · [plugins/ceo-system/hooks/deny-dangerous.sh:12](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/plugins/ceo-system/hooks/deny-dangerous.sh#L12)
Clasificador; hooks.json y tests/deny-dangerous.test.sh.

**S13** · [docs/compat/codex.md:1](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/docs/compat/codex.md#L1)
Diagnóstico histórico 26-11; no tratado como estado actual universal.

**S14** · [project-override/CLAUDE.md:16](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/project-override/CLAUDE.md#L16)
Plantilla; agents/sityos-drupal y sityos-devops/SKILL.md.

**S15** · [docs/audits/2026-11-25-arquitectura-claude-code.md:1](https://github.com/tomasribes/sityos-agents/blob/891ac15d123de0b25ff8761517a36f128e8a8539/docs/audits/2026-11-25-arquitectura-claude-code.md#L1)
Auditoría anterior; hallazgos contrastados de nuevo.

Referencias fijadas al commit analizado; los enlaces requieren acceso al repositorio privado. Las rutas secundarias se resuelven desde la raíz o el directorio indicado.

### Documentación oficial consultada el 30-11-2026

**E01** · [OpenAI · Subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents)

**E02** · [OpenAI · Hooks](https://learn.chatgpt.com/docs/hooks)

**E03** · [Claude Code · Create custom subagents](https://code.claude.com/docs/en/sub-agents)

**E04** · [OpenAI · Plugin architecture](https://developers.openai.com/plugins/concepts/plugins)
