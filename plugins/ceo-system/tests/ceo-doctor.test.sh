#!/usr/bin/env bash
# Tests for scripts/ceo-doctor.sh. Run: bash plugins/ceo-system/tests/ceo-doctor.test.sh
# Exit code = number of failed cases.
# Fixtures: tests/fixtures/doctor/<case>.yml is copied to <tmp repo>/.ceo/config.yml,
# next to tests/fixtures/doctor/agents/ as .claude/agents/.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
DOCTOR="$here/../scripts/ceo-doctor.sh"
FIX="$here/fixtures/doctor"
REPO_ROOT="$(cd "$here/../../.." && pwd)"
fails=0
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT

pass() { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; fails=$((fails + 1)); }

# repo_from <case> [config file]: builds a repo with the fixture agents and that config.
repo_from() {
  local name=$1 cfg=${2:-$FIX/$1.yml}
  mkdir -p "$tmp/$name/.ceo" "$tmp/$name/.claude"
  cp -R "$FIX/agents" "$tmp/$name/.claude/agents"
  cp "$cfg" "$tmp/$name/.ceo/config.yml"
  printf '%s' "$tmp/$name"
}

# repo_with <case> <<'EOF' ... EOF: same, with the config read from stdin.
repo_with() {
  cat > "$tmp/$1.yml"
  repo_from "$1" "$tmp/$1.yml"
}

# run <label> <expected exit> <repo>: runs the doctor; OUT keeps its output.
run() {
  local label=$1 exp=$2 repo=$3 rc
  OUT=$(bash "$DOCTOR" "$repo" 2>&1); rc=$?
  LABEL=$label
  if [ "$rc" = "$exp" ]; then pass "$label: exit $exp"; else fail "$label: exit $exp (got $rc)"; printf '%s\n' "$OUT" | sed 's/^/    /'; fi
}

has()     { if printf '%s\n' "$OUT" | grep -Fxq -- "$1"; then pass "$LABEL: '$1'"; else fail "$LABEL: missing '$1'"; fi; }
hasnt()   { if printf '%s\n' "$OUT" | grep -Eq -- "$1"; then fail "$LABEL: unexpected /$1/"; else pass "$LABEL: no /$1/"; fi; }
count()   {
  local n; n=$(printf '%s\n' "$OUT" | grep -Ec -- "$2")
  if [ "$n" = "$1" ]; then pass "$LABEL: $1 x /$2/"; else fail "$LABEL: $1 x /$2/ (got $n)"; fi
}

# Fixture cases from the issue.
run valid 0 "$(repo_from valid)"
hasnt '^(ERROR|WARN) '
has 'OK linear.states 9 estados'
has 'OK agents.dev precarga ceo-system:dev-protocol'
has 'OK agents.dev skills 2'
has 'doctor: 0 errores, 0 avisos'

run missing-state 1 "$(repo_from missing-state)"
has 'ERROR linear.states.done falta'
count 1 '^ERROR '

run autonomy-inverted 1 "$(repo_from autonomy-inverted)"
has 'ERROR autonomy.default L3 por encima de ceiling L2'
count 1 '^ERROR '

run missing-agent 1 "$(repo_from missing-agent)"
has 'ERROR agents.reviewer no existe ceo-system/agents/no-existe.md (ceo-system:no-existe)'
count 1 '^ERROR '

run no-reviewer 0 "$(repo_from no-reviewer)"
has 'WARN agents.reviewer /ceo-system:review no tiene revisor'
has 'doctor: 0 errores, 1 avisos'

run tab 1 "$(repo_from tab)"
has 'ERROR yaml 11 tabulador en la indentación'
hasnt '^OK '

run ai-automation 1 "$(repo_from ai-automation)"
has 'OK yaml .ceo/config.yml dentro del subconjunto soportado'
hasnt '^ERROR yaml'
has 'OK gate.commands 4 comandos'
has 'OK zones.human_only 3 rutas'
has 'OK agents.reviewer ceo-system:review-code -> ceo-system/agents/review-code.md'
has 'ERROR agents.docs no existe ceo-system/agents/docs.md (ceo-system:docs)'
has 'ERROR agents.content no existe ceo-system/agents/content.md (ceo-system:content)'
has 'WARN agents.frontend sin label role'
has 'WARN live.mode ausente: el verificador usa live-http'
count 2 '^ERROR '

# Usage and missing config.
OUT=$(bash "$DOCTOR" 2>&1); rc=$?
if [ "$rc" = 2 ]; then pass "no args: exit 2"; else fail "no args: exit 2 (got $rc)"; fi
OUT=$(bash "$DOCTOR" "$tmp/does-not-exist" 2>&1); rc=$?
if [ "$rc" = 2 ]; then pass "missing repo dir: exit 2"; else fail "missing repo dir: exit 2 (got $rc)"; fi
mkdir -p "$tmp/empty"
run no-config 1 "$tmp/empty"
has 'ERROR config falta .ceo/config.yml'

# Unsupported YAML always fails closed, with no OK line.
yaml_case() { # yaml_case <name> <sed expression> <expected line>
  sed -e "$2" "$FIX/valid.yml" > "$tmp/$1.yml"
  run "$1" 1 "$(repo_from "$1" "$tmp/$1.yml")"
  has "$3"
  hasnt '^OK '
}
yaml_case anchor 's/^  team: DEV$/  team: \&t DEV/' 'ERROR yaml 6 no soportado: &'
yaml_case alias 's/^  project: Demo Project$/  project: *t/' 'ERROR yaml 7 no soportado: *'
yaml_case block-literal 's/^  base: develop$/  base: |/' 'ERROR yaml 30 no soportado: |'
yaml_case block-folded 's/^  base: develop$/  base: >-/' 'ERROR yaml 30 no soportado: >'
yaml_case four-levels 's/^    backlog: Backlog$/    backlog:\
      name: Backlog/' 'ERROR yaml 10 más de tres niveles'
yaml_case duplicate 's/^archetype: local-tool$/project: other/' 'ERROR yaml 3 clave duplicada project'
yaml_case odd-indent 's/^  team: DEV$/   team: DEV/' 'ERROR yaml 6 indentación impar'
yaml_case colon-in-plain 's/^  base: develop$/  base: dev: x/' "ERROR yaml 30 \": \" en un valor sin comillas"

# Schema values.
schema_case() { # schema_case <name> <sed expression> <expected line>
  sed -e "$2" "$FIX/valid.yml" > "$tmp/$1.yml"
  run "$1" 1 "$(repo_from "$1" "$tmp/$1.yml")"
  has "$3"
}
schema_case limit-zero 's/^  max_open_prs: 2$/  max_open_prs: 0/' 'ERROR limits.max_open_prs no es un entero positivo: 0'
schema_case limit-negative 's/^  max_open_prs: 2$/  max_open_prs: -1/' 'ERROR limits.max_open_prs no es un entero positivo: -1'
schema_case limit-text 's/^  max_pr_diff_lines: 400$/  max_pr_diff_lines: many/' 'ERROR limits.max_pr_diff_lines no es un entero positivo: many'
schema_case limit-missing '/^  max_awaiting_human: 3$/d' 'ERROR limits.max_awaiting_human falta'
schema_case autonomy-range 's/^  ceiling: L2$/  ceiling: L4/' 'ERROR autonomy.ceiling fuera de L0-L3: L4'
schema_case project-missing '/^project: /d' 'ERROR project falta'
schema_case base-empty 's/^  base: develop$/  base: ""/' 'ERROR branches.base vacío o no es un escalar'
schema_case gate-empty-inline '/^    - bash /d;s/^  commands:$/  commands: []/' 'ERROR gate.commands no es una lista no vacía'
schema_case gate-scalar '/^    - bash /d;s/^  commands:$/  commands: make test/' 'ERROR gate.commands no es una lista no vacía'
schema_case human-only-scalar '/^    - "\./d;s/^  human_only:$/  human_only: ".github\/**"/' 'ERROR zones.human_only no es una lista'
schema_case agent-bad-name 's/^  dev: dev-demo$/  dev: ..\/..\/etc/' 'ERROR agents.dev nombre de agente no válido: ../../etc'

# Unknown keys are ignored.
run unknown-keys 0 "$(repo_with unknown-keys <<EOF
$(cat "$FIX/valid.yml")
extra:
  anything: [a, b]
  nested:
    deep: value
EOF
)"
has 'doctor: 0 errores, 0 avisos'

# Architect role: known role with label, resolved to the plugin agent.
run architect 0 "$(repo_with architect <<EOF
$(cat "$FIX/valid.yml")
  architect: ceo-system:architect
EOF
)"
has 'OK agents.architect ceo-system:architect -> ceo-system/agents/architect.md'
hasnt 'sin label role'
run architect-missing 1 "$(repo_with architect-missing <<EOF
$(cat "$FIX/valid.yml")
  architect: ceo-system:no-existe
EOF
)"
has 'ERROR agents.architect no existe ceo-system/agents/no-existe.md (ceo-system:no-existe)'
hasnt 'sin label role'

# Live verification mode and the keys each mode needs.
run live-http 0 "$(repo_with live-http <<EOF
$(cat "$FIX/valid.yml")
live:
  mode: live-http
  url: https://demo.example.com
  deploy_branch: master
  deploy_workflow: build-release.yml
EOF
)"
has 'OK live.mode live-http'
hasnt '^(ERROR|WARN) live'
run live-ci-only-no-workflow 1 "$(repo_with live-ci-only-no-workflow <<EOF
$(cat "$FIX/valid.yml")
live:
  mode: ci-only
  deploy_branch: master
EOF
)"
has 'OK live.mode ci-only'
has 'ERROR live.deploy_workflow falta (modo ci-only)'
count 1 '^ERROR '
run live-manual 0 "$(repo_with live-manual <<EOF
$(cat "$FIX/valid.yml")
live:
  mode: manual
  deploy_branch: master
EOF
)"
has 'OK live.mode manual'
hasnt '^(ERROR|WARN) live'
run live-canary 1 "$(repo_with live-canary <<EOF
$(cat "$FIX/valid.yml")
live:
  mode: canary
  deploy_branch: master
EOF
)"
has 'ERROR live.mode no válido: canary'
count 1 '^ERROR '
run live-no-mode 0 "$(repo_with live-no-mode <<EOF
$(cat "$FIX/valid.yml")
live:
  url: https://demo.example.com
  deploy_branch: master
  deploy_workflow: ci.yml
EOF
)"
has 'WARN live.mode ausente: el verificador usa live-http'
has 'doctor: 0 errores, 1 avisos'

# dev-protocol detection in the dev agent frontmatter.
dev_case() { # dev_case <name> <expected exit> <expected line>; agent read from stdin
  local repo
  repo=$(repo_from "$1" "$FIX/valid.yml")
  cat > "$repo/.claude/agents/dev-demo.md"
  run "$1" "$2" "$repo"
  has "$3"
}
dev_case dev-no-skills 0 'WARN agents.dev sin ceo-system:dev-protocol' <<'EOF'
---
name: dev-demo
description: No skills key.
---
EOF
dev_case dev-protocol-in-body 0 'WARN agents.dev sin ceo-system:dev-protocol' <<'EOF'
---
name: dev-demo
description: The skill is only named in the body.
skills: ceo-system:pr-contract
---

- ceo-system:dev-protocol
EOF
dev_case dev-skills-list 0 'OK agents.dev precarga ceo-system:dev-protocol' <<'EOF'
---
name: dev-demo
description: Multi-line skills list.
skills:
  - ceo-system:linear-conventions
  - "ceo-system:dev-protocol"
---
EOF
dev_case dev-skills-inline 0 'OK agents.dev precarga ceo-system:dev-protocol' <<'EOF'
---
name: dev-demo
description: Inline skills list.
skills: [ceo-system:pr-contract, 'ceo-system:dev-protocol']
---
EOF

# Preloaded skills, dev tools and Codex mirror.
dev_case skill-missing 1 'ERROR agents.dev skill ceo-system:no-existe no existe' <<'EOF'
---
name: dev-demo
description: Plugin skill that does not exist.
skills: ceo-system:dev-protocol, ceo-system:no-existe
---
EOF
count 1 '^ERROR '
hasnt '^OK agents.dev skills'
dev_case skill-local-absent 0 'WARN agents.dev skill local-x fuera del repo' <<'EOF'
---
name: dev-demo
description: Unprefixed skill not in .claude/skills.
skills:
  - ceo-system:dev-protocol
  - local-x
---
EOF
repo=$(repo_from skill-local-present "$FIX/valid.yml")
mkdir -p "$repo/.claude/skills/local-x"
: > "$repo/.claude/skills/local-x/SKILL.md"
printf -- '---\nname: dev-demo\ndescription: Local skill.\nskills: ceo-system:dev-protocol, local-x\n---\n' > "$repo/.claude/agents/dev-demo.md"
run skill-local-present 0 "$repo"
has 'OK agents.dev skills 2'
dev_case skill-other-prefix 0 'WARN agents.dev skill otro:x no comprobable' <<'EOF'
---
name: dev-demo
description: Skill from another plugin.
skills: ceo-system:dev-protocol, otro:x
---
EOF
dev_case dev-tools-no-linear 0 'WARN agents.dev sin mcp__claude_ai_Linear__UpdateIssue' <<'EOF'
---
name: dev-demo
description: Tools without Linear.
tools: Read, Bash
skills: ceo-system:dev-protocol
---
EOF
count 3 '^WARN agents\.dev sin mcp__claude_ai_Linear__'
has 'doctor: 0 errores, 3 avisos'
repo=$(repo_from dev-codex "$FIX/valid.yml")
mkdir -p "$repo/.codex/agents"
: > "$repo/.codex/agents/dev-demo.toml"
cat > "$repo/.claude/agents/dev-demo.md" <<'EOF'
---
name: dev-demo
description: Codex mirror drops tools and model.
model: opus
tools: Read, mcp__claude_ai_Linear__DescribeEntityTypes, mcp__claude_ai_Linear__RetrieveEntities, mcp__claude_ai_Linear__PostComment, mcp__claude_ai_Linear__UpdateIssue
---
EOF
run dev-codex 0 "$repo"
has 'WARN agents.dev el espejo Codex descarta tools, model'
count 1 'espejo Codex'

# Agents from another plugin of the marketplace (sibling of plugins/ceo-system).
run plugin-agent 0 "$(repo_from plugin-agent)"
has 'OK agents.dev sityos-dev:dev-drupal -> sityos-dev/agents/dev-drupal.md'
has 'OK agents.dev precarga ceo-system:dev-protocol'
has 'OK agents.dev skills 3'
has 'WARN agents.dev sityos-dev@sityos-agents no está en .claude/settings.json'
hasnt 'espejo Codex'
hasnt '^ERROR '
repo=$(repo_from plugin-agent-enabled "$FIX/plugin-agent.yml")
printf '{\n  "enabledPlugins": {\n    "ceo-system@sityos-agents": true,\n    "sityos-dev@sityos-agents": true\n  }\n}\n' > "$repo/.claude/settings.json"
run plugin-agent-enabled 0 "$repo"
has 'OK agents.dev sityos-dev:dev-drupal -> sityos-dev/agents/dev-drupal.md'
hasnt 'settings\.json'
has 'doctor: 0 errores, 0 avisos'
repo=$(repo_from plugin-agent-other "$FIX/plugin-agent.yml")
printf '{ "enabledPlugins": { "ceo-system@sityos-agents": true } }\n' > "$repo/.claude/settings.json"
run plugin-agent-other 0 "$repo"
has 'WARN agents.dev sityos-dev@sityos-agents no está en .claude/settings.json'
run plugin-agent-missing 0 "$(repo_with plugin-agent-missing <<EOF
$(sed 's/^  dev: dev-demo$/  dev: sityos-dev:no-existe/' "$FIX/valid.yml")
EOF
)"
has "WARN agents.dev sityos-dev:no-existe no comprobable desde $REPO_ROOT/plugins/ceo-system"
count 1 '^WARN agents\.dev sityos-dev:no-existe no comprobable desde /'
hasnt '^(OK|ERROR) agents\.dev'
schema_case plugin-agent-bad-prefix 's/^  dev: dev-demo$/  dev: sityos\/dev:x/' 'ERROR agents.dev nombre de agente no válido: sityos/dev:x'
hasnt 'settings\.json'
schema_case plugin-agent-two-colons 's/^  dev: dev-demo$/  dev: a:b:c/' 'ERROR agents.dev nombre de agente no válido: a:b:c'

# Read-only: the repo is byte-identical after a run.
repo=$(repo_from readonly "$FIX/valid.yml")
snapshot() { find "$1" -print | sort; find "$1" -type f -exec cksum {} + | sort; }
before=$(snapshot "$repo")
bash "$DOCTOR" "$repo" >/dev/null 2>&1
after=$(snapshot "$repo")
if [ "$before" = "$after" ]; then
  pass "read-only: no file changed or created"
else
  fail "read-only: files changed or created"
fi

# This repo's own config.
run sityos-agents 0 "$REPO_ROOT"
hasnt '^ERROR '
has 'OK agents.reviewer skills 2'
has 'WARN agents.dev el espejo Codex descarta tools'

echo "fails: $fails"
exit "$fails"
