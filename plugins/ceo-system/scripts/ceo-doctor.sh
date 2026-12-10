#!/usr/bin/env bash
# CEO-system doctor: validates <repo>/.ceo/config.yml and resolves agents.<role> to files.
#
#   plugins/ceo-system/scripts/ceo-doctor.sh <repo>
#
# Prints one line per check, "<LEVEL> <key> <detail>" with LEVEL in OK, WARN or ERROR,
# and a last line "doctor: <n> errores, <n> avisos".
# Exit codes: 0 no errors · 1 at least one ERROR · 2 usage error.
#
# Read-only: writes no files and makes no network calls (no gh, no git fetch, no Linear).
# No yq or Python: bash 3.2 + POSIX awk. Supported YAML subset (the one the real configs
# use): maps indented with 2 spaces up to three levels, plain or quoted scalars, block
# lists "- item", inline lists "[a, b]", and "#" comments on their own line or after a
# space. Anything else (tab indentation, anchors, aliases, tags, "|" or ">" blocks, flow
# maps, deeper nesting, duplicate keys) is "ERROR yaml <line>" and no other check runs:
# the doctor never reports OK on something it could not read.
#
# "ceo-system:<x>" agents resolve against the plugin that contains this script
# (<plugin>/agents/<x>.md), so it works both from this repo and from the plugin cache.
# "<other plugin>:<x>" agents resolve against <plugin>/../<other plugin>/agents/<x>.md
# (WARN when not found) and need "<other plugin>@sityos-agents" in .claude/settings.json.
set -euo pipefail

usage() { echo "usage: $0 <repo>" >&2; exit 2; }

[ $# -eq 1 ] || usage
repo=$1
[ -d "$repo" ] || { echo "No existe el directorio $repo" >&2; exit 2; }
plugin_dir="$(cd "$(dirname "$0")/.." && pwd)"
cfg="$repo/.ceo/config.yml"

errors=0
warns=0
ok()    { printf 'OK %s %s\n' "$1" "$2"; }
warn()  { printf 'WARN %s %s\n' "$1" "$2"; warns=$((warns + 1)); }
error() { printf 'ERROR %s %s\n' "$1" "$2"; errors=$((errors + 1)); }

finish() {
  printf 'doctor: %d errores, %d avisos\n' "$errors" "$warns"
  [ "$errors" -eq 0 ] || exit 1
  exit 0
}

if [ ! -f "$cfg" ] || [ ! -r "$cfg" ]; then
  error config "falta .ceo/config.yml"
  finish
fi

# Flattens the YAML subset into tab-separated records:
#   K <path> <value>   scalar          M <path>         key with no value (map or block list)
#   L <path> <count>   inline list     I <path> <item>  list item (block or inline)
#   E <line> <reason>  unsupported YAML
parse_yaml() {
  LC_ALL=C awk -v q="'" '
    function fail(msg) { printf "E\t%d\t%s\n", NR, msg }
    function clean(s) { gsub(/\t/, " ", s); return s }
    function rest_ok(r) { return r ~ /^[ ]*$/ || r ~ /^[ ]+#/ }
    # Parses one non-empty, left-trimmed scalar into V. Returns 1 if supported.
    function scalar(s,    c, i, n, out, ch, cut) {
      c = substr(s, 1, 1); n = length(s)
      if (c == "\"" || c == q) {
        out = ""
        for (i = 2; i <= n; i++) {
          ch = substr(s, i, 1)
          if (c == "\"" && ch == "\\") { i++; out = out substr(s, i, 1); continue }
          if (ch == c) {
            if (c == q && substr(s, i + 1, 1) == q) { out = out q; i++; continue }
            if (!rest_ok(substr(s, i + 1))) { fail("texto tras la comilla de cierre"); return 0 }
            V = out; return 1
          }
          out = out ch
        }
        fail("comilla sin cerrar"); return 0
      }
      if (index("&*|>!{}[]%@`", c)) { fail("no soportado: " c); return 0 }
      if (s ~ /^[-?]( |$)/) { fail("colección anidada no soportada"); return 0 }
      cut = index(s, " #"); if (cut) s = substr(s, 1, cut - 1)
      cut = index(s, "\t#"); if (cut) s = substr(s, 1, cut - 1)
      sub(/[ \t]+$/, "", s)
      if (index(s, ": ") || s ~ /:$/) { fail("\": \" en un valor sin comillas"); return 0 }
      V = s; return 1
    }
    # Parses an inline list "[a, b]" into LI[1..LN]. Returns 1 if supported.
    function inline(s,    n, i, ch, inq, buf, tmp) {
      n = length(s); inq = ""; buf = ""; LN = 0
      for (i = 2; i <= n; i++) {
        ch = substr(s, i, 1)
        if (inq != "") {
          buf = buf ch
          if (inq == "\"" && ch == "\\") { i++; buf = buf substr(s, i, 1); continue }
          if (ch == inq) inq = ""
          continue
        }
        if (ch == "\"" || ch == q) { inq = ch; buf = buf ch; continue }
        if (ch == "[" || ch == "{") { fail("colección anidada no soportada"); return 0 }
        if (ch == "," || ch == "]") {
          tmp = buf; sub(/^[ ]+/, "", tmp); sub(/[ ]+$/, "", tmp); buf = ""
          if (tmp != "") { if (!scalar(tmp)) return 0; LI[++LN] = V }
          else if (ch == ",") { fail("elemento vacío en lista en línea"); return 0 }
          if (ch == "]") {
            if (!rest_ok(substr(s, i + 1))) { fail("texto tras ]"); return 0 }
            return 1
          }
          continue
        }
        buf = buf ch
      }
      fail("lista en línea sin cerrar"); return 0
    }
    BEGIN { last = -1; started = 0 }
    {
      line = $0; sub(/\r$/, "", line)
      if (line ~ /^[ \t]*$/) next
      lead = line; sub(/[^ \t].*$/, "", lead)
      if (index(lead, "\t")) { fail("tabulador en la indentación"); next }
      ind = length(lead); txt = substr(line, ind + 1)
      if (txt ~ /^#/) next
      if (!started) { started = 1; if (txt == "---") next }
      if (txt == "---" || txt == "...") { fail("varios documentos no soportados"); next }
      if (ind % 2) { fail("indentación impar"); next }

      if (txt ~ /^-( |$)/) {
        if (last < 0 || (kind[last] != "open" && kind[last] != "list")) { fail("elemento de lista sin clave"); next }
        if (ind != last * 2 + 2 && ind != last * 2) { fail("indentación de lista"); next }
        if (kind[last] == "list" && ind != item_ind[last]) { fail("indentación de lista"); next }
        v = substr(txt, 2); sub(/^[ ]+/, "", v)
        if (v == "" || v ~ /^#/) { fail("elemento de lista vacío"); next }
        if (!scalar(v)) next
        kind[last] = "list"; item_ind[last] = ind
        print "I\t" lastpath "\t" clean(V)
        next
      }

      if (txt !~ /^[A-Za-z0-9_-]+:( |$)/) { fail("línea no reconocida"); next }
      L = ind / 2
      if (L > 2) { fail("más de tres niveles"); next }
      if (L > 0 && kind[L - 1] != "open" && kind[L - 1] != "map") { fail("indentación sin clave padre"); next }
      if (L > 0) kind[L - 1] = "map"
      for (j = L; j <= 2; j++) kind[j] = ""
      key = txt; sub(/:.*/, "", key)
      P[L] = key; path = key
      for (j = L - 1; j >= 0; j--) path = P[j] "." path
      if (seen[path]++) { fail("clave duplicada " path); next }
      last = L; lastpath = path
      v = substr(txt, length(key) + 2); sub(/^[ ]+/, "", v)
      if (v == "" || v ~ /^#/) { kind[L] = "open"; print "M\t" path; next }
      if (substr(v, 1, 1) == "[") {
        if (!inline(v)) next
        kind[L] = "scalar"
        print "L\t" path "\t" LN
        for (j = 1; j <= LN; j++) print "I\t" path "\t" clean(LI[j])
        next
      }
      if (!scalar(v)) next
      kind[L] = "scalar"
      print "K\t" path "\t" clean(V)
    }
  ' "$cfg"
}

if ! parsed=$(parse_yaml); then
  error config "no se pudo leer .ceo/config.yml"
  finish
fi

yaml_errors=$(printf '%s\n' "$parsed" | awk -F'\t' '$1 == "E" { print $2 "\t" $3 }')
if [ -n "$yaml_errors" ]; then
  while IFS="$(printf '\t')" read -r line reason; do
    error yaml "$line $reason"
  done <<EOF
$yaml_errors
EOF
  finish
fi
ok yaml ".ceo/config.yml dentro del subconjunto soportado"

# Scalar value of <path>; returns 1 if <path> is not a scalar.
scalar_of() {
  printf '%s\n' "$parsed" | awk -F'\t' -v p="$1" '
    $1 == "K" && $2 == p { print $3; f = 1; exit }
    END { exit !f }'
}

has_key() {
  printf '%s\n' "$parsed" | awk -F'\t' -v p="$1" '
    ($1 == "K" || $1 == "M" || $1 == "L") && $2 == p { f = 1; exit }
    END { exit !f }'
}

# Number of items of list <path>; returns 1 if <path> is not a list.
list_len() {
  printf '%s\n' "$parsed" | awk -F'\t' -v p="$1" '
    $2 != p { next }
    $1 == "L" { inl = 1 } $1 == "M" { blk = 1 } $1 == "I" { n++ }
    END { if (inl || (blk && n > 0)) { print n + 0; exit 0 } exit 1 }'
}

require_scalar() {
  local key=$1 v
  if v=$(scalar_of "$key") && [ -n "$v" ]; then
    ok "$key" "$v"
  elif has_key "$key"; then
    error "$key" "vacío o no es un escalar"
  else
    error "$key" "falta"
  fi
}

# Schema.
for key in project archetype linear.team linear.project branches.base; do
  require_scalar "$key"
done

missing_state=0
for state in backlog proposed ready in_progress in_review human blocked live "done"; do
  if v=$(scalar_of "linear.states.$state") && [ -n "$v" ]; then
    :
  elif has_key "linear.states.$state"; then
    error "linear.states.$state" "vacío o no es un escalar"; missing_state=1
  else
    error "linear.states.$state" "falta"; missing_state=1
  fi
done
[ $missing_state -eq 1 ] || ok linear.states "9 estados"

level_default=""
level_ceiling=""
for key in autonomy.default autonomy.ceiling; do
  if ! v=$(scalar_of "$key"); then
    if has_key "$key"; then error "$key" "no es un escalar"; else error "$key" "falta"; fi
    continue
  fi
  case "$v" in
    L0|L1|L2|L3)
      ok "$key" "$v"
      if [ "$key" = autonomy.default ]; then level_default=${v#L}; else level_ceiling=${v#L}; fi ;;
    *) error "$key" "fuera de L0-L3: $v" ;;
  esac
done
if [ -n "$level_default" ] && [ -n "$level_ceiling" ]; then
  if [ "$level_default" -le "$level_ceiling" ]; then
    ok autonomy "default L$level_default <= ceiling L$level_ceiling"
  else
    error autonomy.default "L$level_default por encima de ceiling L$level_ceiling"
  fi
fi

for key in max_new_issues_per_run max_open_prs max_awaiting_human max_pr_diff_lines; do
  if ! v=$(scalar_of "limits.$key"); then
    if has_key "limits.$key"; then error "limits.$key" "no es un escalar"; else error "limits.$key" "falta"; fi
    continue
  fi
  case "$v" in
    '' | *[!0-9]* | 0*) error "limits.$key" "no es un entero positivo: $v" ;;
    *) ok "limits.$key" "$v" ;;
  esac
done

if n=$(list_len gate.commands) && [ "$n" -gt 0 ]; then
  ok gate.commands "$n comandos"
elif has_key gate.commands; then
  error gate.commands "no es una lista no vacía"
else
  error gate.commands "falta"
fi

if n=$(list_len zones.human_only); then
  ok zones.human_only "$n rutas"
elif has_key zones.human_only; then
  error zones.human_only "no es una lista"
else
  error zones.human_only "falta"
fi

# Live verification (agents/verifier.md): no "live" block means no production checks, so
# nothing is reported. An absent live.mode is live-http, the verifier's default.
if has_key live; then
  mode=""
  if ! has_key live.mode; then
    warn live.mode "ausente: el verificador usa live-http"
    mode=live-http
  elif v=$(scalar_of live.mode); then
    case "$v" in
      live-http|ci-only|manual) ok live.mode "$v"; mode=$v ;;
      *) error live.mode "no válido: $v" ;;
    esac
  else
    error live.mode "no válido: no es un escalar"
  fi
  case "$mode" in
    live-http) live_keys="url deploy_branch deploy_workflow" ;;
    ci-only) live_keys="deploy_branch deploy_workflow" ;;
    manual) live_keys="deploy_branch" ;;
    *) live_keys="" ;;
  esac
  for key in $live_keys; do
    if ! v=$(scalar_of "live.$key") || [ -z "$v" ]; then
      error "live.$key" "falta (modo $mode)"
    fi
  done
fi

# Prints the entries of key $2 in the frontmatter of agent file $1, one per line: a
# one-line value (comma-separated, optionally quoted or in brackets) or "- item" lines
# under an empty "key:". Returns 1 if the key is absent or the frontmatter is not closed.
fm_values() {
  LC_ALL=C awk -v k="$2" -v q="'" '
    function emit(v,    n, i, a, s) {
      gsub(/[][]/, "", v); gsub(/"/, "", v); gsub(q, "", v)
      n = split(v, a, ",")
      for (i = 1; i <= n; i++) { s = a[i]; gsub(/^[ \t]+|[ \t]+$/, "", s); if (s != "") out = out s "\n" }
    }
    NR == 1 && $0 != "---" { exit }
    NR == 1 { next }
    $0 == "---" { closed = 1; exit }
    inblock && /^[ \t]*-/ { v = $0; sub(/^[ \t]*-[ \t]*/, "", v); emit(v); next }
    { inblock = 0 }
    substr($0, 1, length(k) + 1) == k ":" {
      found = 1; v = substr($0, length(k) + 2); sub(/^[ \t]+/, "", v); sub(/[ \t]+$/, "", v)
      if (v == "") inblock = 1; else emit(v)
    }
    END { if (closed && found) { printf "%s", out; exit 0 } exit 1 }' "$1"
}

# Returns 0 when the newline-separated list $1 contains the exact entry $2.
in_list() {
  case "
$1
" in
    *"
$2
"*) return 0 ;;
  esac
  return 1
}

valid_name() {
  case "$1" in '' | *[!A-Za-z0-9_-]*) return 1 ;; esac
}

# Resolves the "skills:" entries of agent file $2 (role $1): ceo-system:<x> against this
# plugin (ERROR if missing), <x> against <repo>/.claude/skills (WARN if missing: it may
# live in the user profile, which the doctor does not read), other prefixes WARN.
check_skills() {
  local role=$1 file=$2 skills s x n=0 unresolved=0
  skills=$(fm_values "$file" skills) || return 0
  while IFS= read -r s; do
    [ -n "$s" ] || continue
    n=$((n + 1))
    case "$s" in
      ceo-system:*)
        x=${s#ceo-system:}
        if ! valid_name "$x" || [ ! -f "$plugin_dir/skills/$x/SKILL.md" ]; then
          error "agents.$role" "skill $s no existe"; unresolved=1
        fi ;;
      *:*) warn "agents.$role" "skill $s no comprobable"; unresolved=1 ;;
      *)
        if ! valid_name "$s" || [ ! -f "$repo/.claude/skills/$s/SKILL.md" ]; then
          warn "agents.$role" "skill $s fuera del repo"; unresolved=1
        fi ;;
    esac
  done <<EOF
$skills
EOF
  [ "$unresolved" -eq 1 ] || [ "$n" -eq 0 ] || ok "agents.$role" "skills $n"
}

# H07: tools/sync-codex-agents.sh only writes name, description and developer_instructions,
# so these frontmatter keys of a local agent are lost in its .codex/agents/<name>.toml.
check_codex_mirror() {
  local role=$1 name=$2 file=$3 key dropped=""
  [ -f "$repo/.codex/agents/$name.toml" ] || return 0
  for key in tools skills model maxTurns; do
    if fm_values "$file" "$key" >/dev/null; then dropped="${dropped:+$dropped, }$key"; fi
  done
  [ -z "$dropped" ] || warn "agents.$role" "el espejo Codex descarta $dropped"
}

# Agents: agents.<role> -> agent file.
roles=$(printf '%s\n' "$parsed" | awk -F'\t' '
  $1 != "E" && $2 ~ /^agents\.[^.]+/ { r = $2; sub(/^agents\./, "", r); sub(/\..*/, "", r); if (!seen[r]++) print r }')
if has_key agents && ! printf '%s\n' "$parsed" | awk -F'\t' '$1 == "M" && $2 == "agents" { f = 1 } END { exit !f }'; then
  error agents "no es un mapa"
fi

# Warns once per plugin when <repo>/.claude/settings.json does not enable "<plugin>@sityos-agents".
# grep -qF only: the file is never printed.
settings_checked=""
check_plugin_enabled() {
  local role=$1 plugin=$2
  in_list "$settings_checked" "$plugin" && return 0
  settings_checked="$settings_checked
$plugin"
  if [ ! -f "$repo/.claude/settings.json" ] ||
     ! grep -qF "\"$plugin@sityos-agents\"" "$repo/.claude/settings.json" 2>/dev/null; then
    warn "agents.$role" "$plugin@sityos-agents no está en .claude/settings.json"
  fi
}

# "<plugin>:<agent>" from another plugin of the marketplace resolves against the sibling
# directory of this plugin. From the plugin cache the sibling lives in a versioned
# directory, so it is not found there: that is a WARN, never an OK.
dev_file=""
if [ -n "$roles" ]; then
  while read -r role; do
    if ! v=$(scalar_of "agents.$role"); then
      error "agents.$role" "no es un nombre de agente"
      continue
    fi
    case "$role" in
      dev|tester|reviewer|docs|content|research|pm|architect) ;;
      *) warn "agents.$role" "sin label role" ;;
    esac
    other=""
    case "$v" in
      ceo-system:*) name=${v#ceo-system:}; file="$plugin_dir/agents/$name.md"; shown="ceo-system/agents/$name.md" ;;
      *:*)
        other=${v%%:*}; name=${v#*:}
        valid_name "$other" || name=""
        file="$(dirname "$plugin_dir")/$other/agents/$name.md"; shown="$other/agents/$name.md" ;;
      *) name=$v; file="$repo/.claude/agents/$name.md"; shown=".claude/agents/$name.md" ;;
    esac
    case "$name" in
      '' | *[!A-Za-z0-9_-]*) error "agents.$role" "nombre de agente no válido: $v"; continue ;;
    esac
    [ -z "$other" ] || check_plugin_enabled "$role" "$other"
    if [ -f "$file" ]; then
      ok "agents.$role" "$v -> $shown"
      [ "$role" != dev ] || dev_file=$file
      check_skills "$role" "$file"
      case "$v" in *:*) ;; *) check_codex_mirror "$role" "$name" "$file" ;; esac
    elif [ -n "$other" ]; then
      warn "agents.$role" "$v no comprobable desde $plugin_dir"
    else
      error "agents.$role" "no existe $shown ($v)"
    fi
  done <<EOF
$roles
EOF
fi

if ! has_key agents.reviewer; then
  warn agents.reviewer "/ceo-system:review no tiene revisor"
fi

if [ -n "$dev_file" ]; then
  if dev_skills=$(fm_values "$dev_file" skills) && in_list "$dev_skills" ceo-system:dev-protocol; then
    ok agents.dev "precarga ceo-system:dev-protocol"
  else
    warn agents.dev "sin ceo-system:dev-protocol"
  fi
  # The dev reads the issue and its comments, comments and moves states (dev-protocol).
  # Without "tools:" the agent inherits every tool, so there is nothing to check.
  if dev_tools=$(fm_values "$dev_file" tools); then
    for tool in mcp__claude_ai_Linear__get_issue mcp__claude_ai_Linear__list_comments \
                mcp__claude_ai_Linear__save_comment mcp__claude_ai_Linear__save_issue; do
      in_list "$dev_tools" "$tool" || warn agents.dev "sin $tool"
    done
  fi
fi

finish
