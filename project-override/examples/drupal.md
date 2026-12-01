# Ejemplo: proyecto Drupal 11

Contenido de referencia para adaptar `project-override/CLAUDE.md` (y el `AGENTS.md`
del proyecto) en un proyecto Drupal con Docker Compose y `make`. El instalador no
copia este fichero: copia a mano lo que aplique y sustituye cada `<...>`.

Lo general del proyecto (stack, estructura, ramas, estándares) va en su `AGENTS.md`;
en `CLAUDE.md` solo queda `@AGENTS.md` y lo propio de Claude Code.

## Stack

```
Drupal 11 · PHP 8.4 · MySQL 8 · Redis 7 · Docker Compose + make
docroot/                           → Docroot público
docroot/modules/custom/            → Módulos custom, prefijo <prefijo>_
docroot/themes/custom/<tema>/      → Theme (Twig + SCSS 7-1/BEM + critical.css, hereda de un base theme contrib)
config/sync/                       → Configuración exportada (config-split por entorno)
```

## Comandos frecuentes

```bash
make <target>                      # levantar el entorno local (target del proyecto)
make drush c="cr"                  # limpiar caché
make drush c="cex -y"              # exportar configuración a config/sync/
make composer c="require drupal/<módulo>"
make composer c="install"
```

Si el proyecto no tiene alguno de estos targets, documenta el suyo en `AGENTS.md`.

## Ramas

- Una rama y un PR contra `develop` por cambio.
- Nunca push a `master`: solo el dueño fusiona `develop` → `master`, y ese merge despliega.

## Calidad

- `phpcs` con los estándares `Drupal` + `DrupalPractice`.
- `phpstan` nivel 6 como mínimo en módulos custom.
- Variables de entorno: documentadas en `.env.example`; nunca se commitea `.env`.

## Slash commands del proyecto

```bash
/drupal-module <nombre>                    → Scaffolding de módulo custom
/content-page <tipo> <tema> [idiomas]      → Copy de una página (por defecto es,en)
```
