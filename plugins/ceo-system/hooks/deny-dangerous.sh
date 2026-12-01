#!/usr/bin/env bash
# CEO-system guardrail (PreToolUse). Reads the hook JSON on stdin.
# Exit 2 = block the tool call and send the reason back to Claude.
# Fails closed: if the input cannot be parsed, the call is blocked.
set -uo pipefail

deny() {
  printf 'Bloqueado por guardarrail ceo-system: %s. Si es intencionado, pide al dueño que lo ejecute a mano.\n' "$1" >&2
  exit 2
}

command -v jq >/dev/null 2>&1 || deny "jq no está instalado; el guardarrail no puede validar la llamada"

input=$(cat) || deny "no se pudo leer la entrada del hook"
tool=$(printf '%s' "$input" | jq -r '.tool_name // ""' 2>/dev/null) || deny "entrada del hook no es JSON válido"

# Schema checks fail closed: a field the hook cannot read as text is never allowed through.
# jsonok <filter>: true when the filter evaluates to true on the hook input.
jsonok() { printf '%s' "$input" | jq -e "$1" >/dev/null 2>&1; }
jsonok '.tool_name | type == "string" and length > 0' || deny "entrada sin tool_name"

# Secret files: real .env files, private keys, credential/secret stores, and the
# sensitive stores of consumer repos (AI-Automation: ai-keys.txt, private-files/, backups/
# with production DB dumps). "keys" only counts as a directory (keys/): the bare word
# appears in harmless commands such as `jq keys`.
# Allowed: .env.example, .env.dist, .env.sample, .env.template (file tools: exact
# basename only and never inside a sensitive directory, see is_secret_one).
SECRET_RE='(^|[/[:space:]"'"'"'=])\.env(\.[A-Za-z0-9_-]+)?([[:space:]"'"'"';|&)]|$)|id_(rsa|ed25519|ecdsa)([^.]|$)|\.pem([[:space:]"'"'"']|$)|(^|[/[:space:]"'"'"'=])(credentials|secrets|private-files|backups)(/|[[:space:]"'"'"']|$)|(^|[/[:space:]"'"'"'=])keys/|(^|[/[:space:]"'"'"'=])ai-keys[A-Za-z0-9._-]*|\.keystore([[:space:]"'"'"']|$)|keystore\.(json|jks)'
SECRET_OK_RE='\.env\.(example|dist|sample|template)'

# Git global options that may sit between "git" and the subcommand
# (git -C <dir> push, git -c k=v reset, git --git-dir=<dir> clean ...).
# They are stripped so the git rules below see the bare subcommand.
# <arg>: double-quoted, single-quoted or a word without spaces (segments may be glued).
GIT_ARG_RE="(\"[^\"]*\"|'[^']*'|[^[:space:]\"']+)+"
GIT_GLOBAL_RE="git[[:space:]]+(-[Cc][[:space:]]+${GIT_ARG_RE}|--(git-dir|work-tree|namespace)(=|[[:space:]]+)${GIT_ARG_RE}|--no-pager|--paginate|--bare|--no-optional-locks|-p|-P)[[:space:]]+"

# File tools classify normalized paths, never the raw string: "/repo/.env.example/../.env"
# is "/repo/.env" and "/repo/secrets/.env.example" sits in a sensitive directory.
# Pure Bash (no realpath -m, missing on macOS, and no extra interpreter).

# lexical_path <path> <base>: absolute path without "", "." or ".." components.
lexical_path() {
  local p="$1" rest comp out=""
  case "$p" in /*) ;; *) p="$2/$p" ;; esac
  rest="$p/"
  while [ -n "$rest" ]; do
    comp=${rest%%/*}
    rest=${rest#*/}
    case "$comp" in
      ''|.) ;;
      ..) out=${out%/*} ;;
      *) out="$out/$comp" ;;
    esac
  done
  printf '%s\n' "${out:-/}"
}

# physical_path <absolute lexical path>: same path with the symlinks of its deepest
# existing ancestor directory resolved. The last component is kept as is.
physical_path() {
  local p="$1" dir tail phys
  dir=${p%/*}; dir=${dir:-/}
  tail=${p##*/}
  while [ ! -d "$dir" ] && [ "$dir" != / ]; do
    tail="${dir##*/}/$tail"
    dir=${dir%/*}; dir=${dir:-/}
  done
  phys=$(cd -P -- "$dir" 2>/dev/null && pwd -P) || phys=$dir
  printf '%s\n' "${phys%/}/$tail"
}

# is_secret_one <normalized path>: a sensitive directory component always wins; then an
# example file is allowed only by its exact name; then SECRET_RE decides.
is_secret_one() {
  local p="$1" rest comp
  rest="${p#/}/"
  while [ -n "$rest" ]; do
    comp=${rest%%/*}
    rest=${rest#*/}
    case "$comp" in secrets|credentials|keys|private-files|backups) return 0 ;; esac
  done
  case "${p##*/}" in .env.example|.env.dist|.env.sample|.env.template) return 1 ;; esac
  printf '%s' "$p" | grep -Eq "$SECRET_RE"
}

# is_secret_chain <physical path>: secret if the path or any symlink target along its
# chain is secret. A chain that cannot be resolved fails closed.
is_secret_chain() {
  local lex phys="$1" target hops=0
  while :; do
    is_secret_one "$phys" && return 0
    [ -L "$phys" ] || return 1
    hops=$((hops + 1))
    [ "$hops" -le 16 ] || return 0
    target=$(readlink -- "$phys") || return 0
    case "$target" in /*) ;; *) target="${phys%/*}/$target" ;; esac
    lex=$(lexical_path "$target" /)
    is_secret_one "$lex" && return 0
    if [ -d "${target%/*}/" ]; then
      phys=$(lexical_path "$(physical_path "$target")" /)
    else
      phys=$(physical_path "$lex")
    fi
  done
}

# is_secret_path <path> <cwd>: classifies the lexical path, its physical path and, when
# the raw parent directory exists, the path resolved by the kernel rules ("link/.." goes
# to the parent of the link target, not back to the directory holding the link).
is_secret_path() {
  local abs lex
  abs=$1
  case "$abs" in /*) ;; *) abs="$2/$abs" ;; esac
  lex=$(lexical_path "$abs" /)
  is_secret_one "$lex" && return 0
  is_secret_chain "$(physical_path "$lex")" && return 0
  if [ -d "${abs%/*}/" ]; then
    is_secret_chain "$(lexical_path "$(physical_path "$abs")" /)" && return 0
  fi
  return 1
}

case "$tool" in
  Bash)
    jsonok '.tool_input.command | type == "string" and length > 0' || deny "Bash sin command de texto"
    cmd=$(printf '%s' "$input" | jq -r '.tool_input.command')
    m() { printf '%s' "$cmd" | grep -Eq "$1"; }

    # Strip git global options. Each pass removes one option per git call and every
    # replacement shortens the string, so the loop always ends.
    gitcmd=$cmd
    while :; do
      next=$(printf '%s' "$gitcmd" | sed -E "s/$GIT_GLOBAL_RE/git /g") || deny "no se pudieron normalizar las opciones globales de git"
      [ "$next" = "$gitcmd" ] && break
      gitcmd=$next
    done
    mg() { printf '%s' "$gitcmd" | grep -Eq "$1"; }

    # Git: protected branches, force pushes, destructive resets, merges by agents.
    # Protected branch as a short name or a full ref (HEAD:refs/heads/master), also when
    # quoted or deleted (:refs/heads/master, --delete master).
    mg 'git[[:space:]]+push([^|;&]*)[[:space:]:+"'"'"'](refs/heads/)?(master|main)([[:space:]"'"'"']|$)' && deny "push a master/main"
    # Wildcard refspecs and whole-repo pushes can reach master/main without naming them.
    mg 'git[[:space:]]+push[^|;&]*\*' && deny "push con refspec comodín"
    mg 'git[[:space:]]+push[^|;&]*[[:space:]]--(all|mirror)([[:space:]=]|$)' && deny "push --all/--mirror"
    mg 'git[[:space:]]+push[^|;&]*(--force|--force-with-lease|[[:space:]]-f([[:space:]]|$)|[[:space:]]\+)' && deny "push forzado"
    mg 'git[[:space:]]+reset[^|;&]*--hard' && deny "git reset --hard"
    mg 'git[[:space:]]+clean[^|;&]*-[a-zA-Z]*f' && deny "git clean -f"
    mg 'git[[:space:]]+branch[^|;&]*-D[[:space:]]+(master|main|develop)' && deny "borrar rama protegida"
    # Closing rule: a git call still starting with an option after normalization carries a
    # global option GIT_GLOBAL_RE does not know, so the rules above cannot see its subcommand.
    # Fail closed if push/reset/clean/branch appears as a word in the same segment.
    mg 'git[[:space:]]+-[^|;&]*[[:space:]](push|reset|clean|branch)([[:space:]]|$)' && deny "opción global de git no reconocida antes de push/reset/clean/branch"
    m 'gh[[:space:]]+pr[[:space:]]+merge' && deny "merge de PR (solo el dueño mergea)"

    # Filesystem.
    m '(^|[;&|[:space:]])rm[[:space:]]+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r|--recursive[^|;&]*--force|--force[^|;&]*--recursive)' && deny "borrado recursivo forzado (rm -rf)"

    # Databases and containers.
    m 'drush[^|;&]*(sql-drop|sql:drop|sqlc([[:space:]]|$)|sql-cli|sql:cli|[[:space:]"'"'"'=](si|site-install|site:install)([[:space:]"'"'"']|$))' && deny "operación destructiva de BD con drush"
    m '(DROP[[:space:]]+(DATABASE|TABLE|SCHEMA)|TRUNCATE[[:space:]]+TABLE)' && deny "DROP/TRUNCATE SQL"
    m 'docker([[:space:]]+compose|-compose)?[^|;&]*down[^|;&]*(-v|--volumes)' && deny "docker compose down -v (borra volúmenes)"
    m 'docker[[:space:]]+(volume[[:space:]]+(rm|prune)|system[[:space:]]+prune)' && deny "borrado de volúmenes/sistema Docker"

    # Production / infrastructure.
    m '(scripts/)?(deploy|provision-droplet|rollback)\.sh' && deny "script de despliegue o infraestructura de producción"
    m '(^|[;&|[:space:]])doctl[[:space:]]' && deny "doctl (infraestructura DigitalOcean)"
    # Make targets that reach production or overwrite a database (AI-Automation Makefile).
    m '(^|[;&|[:space:]])make[[:space:]][^|;&]*(upload-backup|download-[a-z-]*from-prod|cim-live|restore-db)([[:space:]]|$)' && deny "target make que toca producción o restaura una BD"
    # Manually triggered deploy/release/rollback workflows.
    m 'gh[[:space:]]+workflow[[:space:]]+run[^|;&]*(build-release|release|rollback|deploy)' && deny "lanzar un workflow de despliegue, release o rollback"

    # Secrets read or exfiltrated through the shell.
    # Strip allowed example files first so "cat .env.example; cat .env" is still caught.
    stripped=$(printf '%s' "$cmd" | sed -E "s/$SECRET_OK_RE/__ok__/g")
    printf '%s' "$stripped" | grep -Eq "$SECRET_RE" && deny "acceso a secretos (.env, claves, credentials, secrets)"
    m '(^|[;&|[:space:]])printenv|(^|[;&|][[:space:]]*)env[[:space:]]*($|[|>;&])' && deny "volcado de variables de entorno"
    ;;

  Read|Edit|Write|MultiEdit|NotebookEdit|Grep|Glob)
    # The path field must be text: file_path (notebook_path for NotebookEdit) is required;
    # path is optional for Grep and Glob (absent or null searches the cwd).
    case "$tool" in
      NotebookEdit) jsonok '.tool_input.notebook_path | type == "string" and length > 0' || deny "$tool sin notebook_path de texto" ;;
      Grep|Glob) jsonok '.tool_input.path | . == null or type == "string"' || deny "$tool con path que no es texto" ;;
      *) jsonok '.tool_input.file_path | type == "string" and length > 0' || deny "$tool sin file_path de texto" ;;
    esac
    path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // .tool_input.path // ""')
    # Relative paths resolve against the session cwd from the hook input, else $PWD.
    cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
    case "$cwd" in /*) ;; *) cwd="$PWD/$cwd" ;; esac
    if [ -n "$path" ] && is_secret_path "$path" "$cwd"; then
      deny "acceso a fichero de secretos: $path"
    fi
    ;;

  apply_patch)
    # Codex sends file edits as one patch (a matcher Edit|Write already receives it). Every
    # path the patch declares is classified like a file tool path; a patch that declares
    # no path cannot be classified, so it is blocked.
    if jsonok '.tool_input.command | type == "string"'; then
      patch=$(printf '%s' "$input" | jq -r '.tool_input.command')
    elif jsonok '.tool_input.input | type == "string"'; then
      patch=$(printf '%s' "$input" | jq -r '.tool_input.input')
    else
      deny "apply_patch sin texto de parche"
    fi
    paths=$(printf '%s\n' "$patch" | sed -nE 's/^\*\*\* (Add File|Update File|Delete File|Move to): (.*)$/\2/p' | sed -E 's/[[:space:]]+$//') \
      || deny "no se pudieron extraer las rutas de apply_patch"
    [ -n "$paths" ] || deny "apply_patch sin ficheros reconocibles"
    cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
    case "$cwd" in /*) ;; *) cwd="$PWD/$cwd" ;; esac
    while IFS= read -r p; do
      [ -n "$p" ] || deny "apply_patch con una ruta vacía"
      is_secret_path "$p" "$cwd" && deny "apply_patch sobre fichero de secretos: $p"
    done <<< "$paths"
    ;;
esac

exit 0
