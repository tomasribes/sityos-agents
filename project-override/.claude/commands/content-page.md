# Comando: /content-page
# Draft de copy de una página en los idiomas pedidos
#
# Uso: /content-page <tipo> <tema> [idiomas]
# Ejemplos: /content-page landing automatizacion-rrhh
#           /content-page landing automatizacion-rrhh es,en,ca

Genera el copy completo para una página a partir de `$ARGUMENTS`.

## Argumentos

- `<tipo>`: primer argumento (landing, servicio, caso de uso...).
- `<tema>`: segundo argumento.
- `[idiomas]`: tercer argumento opcional, lista separada por comas sin espacios de
  `es`, `en`, `ca`. Por defecto `es,en`.

Si `[idiomas]` contiene un código que no es `es`, `en` ni `ca`, pregunta antes de generar.

## Output requerido

Genera **solo** los idiomas pedidos, en el orden de la lista, cada uno bajo un
encabezado `### <CÓDIGO>` (por ejemplo `### ES`) con esta estructura:

- **H1:** [Beneficio concreto — máx 8 palabras]
- **Subheadline:** [Cómo + para quién — 1 frase]
- **Body intro:** [2-3 párrafos, tono técnico-accesible]
- **3 Feature bullets:** [Icono emoji] + Título + Descripción corta
- **CTA:** [Texto botón] + [Texto secundario]
- **Meta title:** [60 chars max]
- **Meta description:** [155 chars max]

Cada idioma se adapta a su mercado: no es una traducción literal del primero.

## Reglas de brand voice

- Nunca usar: "revolucionario", "disruptivo", "innovador", "potente"
- Siempre: beneficio concreto antes que feature técnico
- Datos > adjetivos cuando sea posible
- CTA: acción concreta ("Ver demo en vivo", no "Descúbrelo")

## SEO

Incluir al final:
- Keyword principal sugerida
- 3 keywords secundarias
- Sugerencia de URL slug
