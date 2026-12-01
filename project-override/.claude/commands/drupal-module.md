# Comando: /drupal-module
# Scaffolding de módulo custom Drupal
#
# Uso: /drupal-module <nombre>
# Ejemplo: /drupal-module <prefijo>_ai_embeddings

Crea un módulo custom Drupal completo con el nombre `$ARGUMENTS`.

## Antes de generar: versión de Drupal

1. Lee el `composer.json` de la raíz del proyecto y toma la constraint de
   `drupal/core-recommended` en `require`; si no existe, la de `drupal/core`.
2. `core_version_requirement` es `^<mayor>` por cada versión mayor que admite esa
   constraint, unidas con ` || ` (ejemplos: `^11` → `^11`; `^10.3 || ^11` → `^10 || ^11`).
3. Si no hay `composer.json`, o no tiene ninguna de las dos constraints, **pregunta**
   qué versiones de Drupal debe soportar el módulo y no generes nada hasta tener la respuesta.

## Lo que debe generarse

1. **`$ARGUMENTS.info.yml`** — Metadata del módulo
   - type: module
   - core_version_requirement: el valor calculado arriba
   - package: <nombre del paquete del proyecto>
   - dependencies mínimas (solo las necesarias)

2. **Hooks** — Preferir Event subscribers / Plugins; si hace falta un hook, clase en `src/Hook/` con `#[Hook]` (Drupal 11.1+).
   `$ARGUMENTS.module` solo si la constraint de core incluye la versión 10 (compatibilidad D10)
   o no hay alternativa OOP.

3. **`$ARGUMENTS.services.yml`** — Si el módulo necesita servicios

4. **`src/`** — Estructura de clases según lo que haga el módulo:
   - Controller/ si hay rutas
   - Form/ si hay formularios
   - Plugin/ si hay plugins
   - Service/ para lógica de negocio (siempre extraer a servicio)
   - Hook/ y EventSubscriber/ según corresponda

5. **`config/install/`** — Config por defecto si aplica

## Estándares obligatorios

- Namespacing: `Drupal\$ARGUMENTS\`
- DI container para todos los servicios (no \Drupal::service() en clases)
- Type hints en todos los métodos
- DocBlocks en clases y métodos públicos
- Cache tags + contexts en todo render dinámico
- Debe pasar `phpcs` (Drupal + DrupalPractice) y `phpstan` nivel 6
- Ningún `var_dump`, `print_r` o `dsm()` en código entregado

## Output

Mostrar la versión de core detectada y su origen, la estructura de archivos (árbol)
y luego el contenido de cada archivo.
Preguntar si hay dependencias adicionales antes de generar.
