#!/usr/bin/env bash
# install-sityos-agents.sh
# Installs SITYOS personal preferences, shared skills and project overrides.
# This repo is the source of truth: everything is symlinked, so edits here apply immediately.
#
# Usage:
#   bash install-sityos-agents.sh profile [--link-claude-md]   # attribution.commit off (+ global CLAUDE.md and rules)
#   bash install-sityos-agents.sh skills                       # sityos-* skills + user-scope MCP
#   bash install-sityos-agents.sh project <path>               # project override template
# Options: --dry-run (all) prints the plan and writes nothing; --backup (profile, skills).
#
# Preflight, then plan, then apply. Exit: 0 applied or clean --dry-run,
# 1 preflight failure or collision (nothing written), 2 usage error.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
SKILLS_DIR="$CLAUDE_DIR/skills"
AI_PROJECTS="$(cd "$SCRIPT_DIR/.." && pwd)"
STAMP="$(date +%Y%m%d%H%M%S)"

usage() {
  cat >&2 <<'EOF'
Usage: install-sityos-agents.sh <profile|skills|project> [options]

  profile [--link-claude-md]  set attribution.commit = "" in ~/.claude/settings.json;
                              with --link-claude-md, also symlink global/CLAUDE.md and global/rules/*.md
  skills                      symlink agents/sityos-* into ~/.claude/skills and register user-scope MCP servers
  project <path>              copy the project-override/ template into <path>

  --dry-run                   print the plan of actions and exit without writing anything
  --backup                    profile and skills only: rename each collision to *.backup.<date> and link
EOF
}

# Prints an optional error and the usage, then exits 2 without side effects.
usage_error() {
  if [[ -n "${1:-}" ]]; then
    echo "$1" >&2
  fi
  usage
  exit 2
}

# ── Preflight: every check runs before any write ──────────────────────
preflight_errors=()
preflight_fail() { preflight_errors+=("$1"); }
require_file() { [[ -f "$1" ]] || preflight_fail "source file not found: $1"; }
# A directory the plan writes into must be a directory or not exist yet.
require_dir_or_absent() {
  if [[ -e "$1" || -L "$1" ]] && [[ ! -d "$1" ]]; then
    preflight_fail "not a directory: $1"
  fi
}

# Exits 1 listing every failed check.
finish_preflight() {
  local i
  [[ ${#preflight_errors[@]} -eq 0 ]] && return 0
  echo "❌ Preflight failed, nothing written:" >&2
  for ((i = 0; i < ${#preflight_errors[@]}; i++)); do
    echo "   ${preflight_errors[$i]}" >&2
  done
  exit 1
}

# ── Plan: parallel arrays of action, destination, source and note ─────
# The source is the link or copy source, or the backup path.
plan_action=() plan_dst=() plan_src=() plan_note=() collisions=0
plan_add() { plan_action+=("$1"); plan_dst+=("$2"); plan_src+=("$3"); plan_note+=("$4"); }

# Prints the first free backup path for $1: <dst>.backup.<STAMP>, then .1, .2...
free_backup_path() {
  local bak="$1.backup.$STAMP" n=0
  while [[ -e "$bak" || -L "$bak" ]]; do
    n=$((n + 1))
    bak="$1.backup.$STAMP.$n"
  done
  printf '%s\n' "$bak"
}

# Plans the symlink $2 -> $1. Same source: skip. A symlink to another source
# or a real file or directory: collision, or backup + link with --backup.
plan_link() {
  local src="$1" dst="$2" bak
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    plan_add skip "$dst" "$src" "-> $src"
    return 0
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    if ! $backup; then
      plan_add collision "$dst" "$src" "-> $src"
      collisions=$((collisions + 1))
      return 0
    fi
    bak="$(free_backup_path "$dst")"
    plan_add backup "$dst" "$bak" "-> $bak"
  fi
  plan_add link "$dst" "$src" "-> $src"
}

# Plans a template copy; an existing destination is kept. A broken symlink is
# a collision: copying onto it would write through the link.
plan_copy() {
  if [[ -L "$2" && ! -e "$2" ]]; then
    plan_add collision "$2" "$1" "(broken symlink)"
    collisions=$((collisions + 1))
  elif [[ -e "$2" ]]; then
    plan_add skip "$2" "$1" "(exists, not overwritten)"
  else
    plan_add copy "$2" "$1" "<- $1"
  fi
}

# Prints the plan, exits 1 on collisions, exits 0 on --dry-run, else applies.
run_plan() {
  local i action dst src
  echo ""
  echo "📋 Plan:"
  for ((i = 0; i < ${#plan_action[@]}; i++)); do
    printf '   %-10s %s %s\n' "${plan_action[$i]}" "${plan_dst[$i]}" "${plan_note[$i]}"
  done
  [[ "$command_name" != skills ]] || printf '   %-10s %s\n' \
    mcp "finanzas-personales (fuera del plan)" mcp "digitalocean-mcp (fuera del plan)"
  if [[ $collisions -gt 0 ]]; then
    # --backup is only offered where it exists; with it, plan_link never collides.
    if [[ "$command_name" == project ]]; then
      echo "❌ $collisions collision(s), nothing written. Move them away:" >&2
    else
      echo "❌ $collisions collision(s), nothing written. Move them away or rerun with --backup:" >&2
    fi
    for ((i = 0; i < ${#plan_action[@]}; i++)); do
      [[ "${plan_action[$i]}" != collision ]] || echo "   ${plan_dst[$i]}" >&2
    done
    exit 1
  fi
  if $dry_run; then
    echo ""
    echo "🔎 --dry-run: nothing written."
    exit 0
  fi
  for ((i = 0; i < ${#plan_action[@]}; i++)); do
    action="${plan_action[$i]}" dst="${plan_dst[$i]}" src="${plan_src[$i]}"
    case "$action" in
      backup)
        mv "$dst" "$src"
        echo "   ⚠️  backup of existing $dst -> $src"
        ;;
      link)
        mkdir -p "$(dirname "$dst")"
        ln -sfn "$src" "$dst"
        echo "   ✅ $dst -> $src"
        ;;
      json-merge) merge_settings ;;
      # copy is applied by install_project, whose copy semantics do not change here.
      skip | copy) ;;
    esac
  done
}

# ── skills: shared capabilities (user scope) ──────────────────────────
prepare_skills() {
  local skill_dir
  require_dir_or_absent "$CLAUDE_DIR"
  require_dir_or_absent "$SKILLS_DIR"
  [[ -n "$(find "$SCRIPT_DIR/agents" -mindepth 2 -maxdepth 2 -name SKILL.md 2>/dev/null)" ]] ||
    preflight_fail "source file not found: $SCRIPT_DIR/agents/*/SKILL.md"
  finish_preflight
  for skill_dir in "$SCRIPT_DIR"/agents/*/; do
    [[ -f "$skill_dir/SKILL.md" ]] || continue
    plan_link "${skill_dir%/}" "$SKILLS_DIR/$(basename "$skill_dir")"
  done
}

# Outside the plan: never checked nor run with --dry-run.
install_skills_mcp() {
  echo ""
  echo "🔌 Registering user-scope MCP servers..."
  if ! command -v claude >/dev/null 2>&1; then
    echo "   ⚠️  claude CLI not found, skipping MCP"
    return 0
  fi
  register_mcp() {
    local name="$1" json="$2"
    if claude mcp get "$name" >/dev/null 2>&1; then
      echo "   ↪︎ $name already registered (claude mcp get $name)"
    else
      claude mcp add-json --scope user "$name" "$json"
      echo "   ✅ $name"
    fi
  }
  # Secrets must come from env vars (${VAR}), never inline.
  register_mcp finanzas-personales \
    "{\"type\":\"stdio\",\"command\":\"npx\",\"args\":[\"tsx\",\"$AI_PROJECTS/finances-mcp/src/index.ts\"]}"
  # Token is inherited from the shell: export DIGITALOCEAN_API_TOKEN in
  # ~/.profile (bash) or ~/.zshenv (zsh).
  register_mcp digitalocean-mcp \
    '{"type":"stdio","command":"npx","args":["@digitalocean/mcp","--services","apps,databases"]}'
}

# ── profile: personal preferences ─────────────────────────────────────
# Prints json-merge or skip, or why settings.json is unusable and exits 1.
# Reports positions only, never file contents.
settings_action() {
  python3 - "$CLAUDE_DIR/settings.json" <<'PY'
import json, os, sys
path = sys.argv[1]
def fail(reason):
    print(f"{reason}: {path}")
    sys.exit(1)
data = {}
try:
    if os.path.lexists(path):
        with open(path) as f:
            data = json.load(f)
except json.JSONDecodeError as e:
    fail(f"invalid JSON (line {e.lineno}, column {e.colno})")
except (OSError, ValueError) as e:
    fail(f"unreadable ({type(e).__name__})")
if not isinstance(data, dict) or not isinstance(data.get("attribution", {}), dict):
    fail("unexpected structure (it and attribution must be objects)")
print("skip" if data.get("attribution", {}).get("commit") == "" else "json-merge")
PY
}

prepare_profile() {
  local action="" rule
  require_dir_or_absent "$CLAUDE_DIR"
  if ! command -v python3 >/dev/null 2>&1; then
    preflight_fail "python3 not found (needed for $CLAUDE_DIR/settings.json)"
  elif ! action="$(settings_action)"; then
    preflight_fail "$action"
  fi
  if $link_claude_md; then
    require_file "$SCRIPT_DIR/global/CLAUDE.md"
    require_dir_or_absent "$CLAUDE_DIR/rules"
  fi
  finish_preflight

  if [[ "$action" == skip ]]; then
    plan_add skip "$CLAUDE_DIR/settings.json" "" "(attribution.commit already empty)"
  else
    plan_add json-merge "$CLAUDE_DIR/settings.json" "" "(attribution.commit = \"\")"
  fi
  $link_claude_md || return 0
  plan_link "$SCRIPT_DIR/global/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
  # Per-language rules: each loads only for files matching its `paths` frontmatter.
  for rule in "$SCRIPT_DIR"/global/rules/*.md; do
    [[ -f "$rule" ]] || continue
    plan_link "$rule" "$CLAUDE_DIR/rules/$(basename "$rule")"
  done
}

merge_settings() {
  # Without this, Claude Code tells every session and subagent to append a
  # Co-Authored-By trailer, against the global rule in CLAUDE.md. A project can
  # still opt in with attribution.commit in its own .claude/settings.json.
  echo ""
  echo "✍️  Disabling commit attribution in ~/.claude/settings.json..."
  mkdir -p "$CLAUDE_DIR"
  python3 - "$CLAUDE_DIR/settings.json" <<'PY'
import json, os, stat, sys, tempfile

def write_json_atomic(path, data):
    """Replace the file behind path in one step, keeping its mode and symlinks."""
    real = os.path.realpath(path)
    if os.path.exists(real):
        mode = stat.S_IMODE(os.stat(real).st_mode)
    else:
        umask = os.umask(0)
        os.umask(umask)
        mode = 0o666 & ~umask
    tmp = tempfile.NamedTemporaryFile(
        "w", dir=os.path.dirname(real), prefix=f".{os.path.basename(real)}.",
        suffix=".tmp", delete=False)
    try:
        with tmp:
            json.dump(data, tmp, indent=2)
            tmp.write("\n")
            tmp.flush()
            os.fsync(tmp.fileno())
        os.chmod(tmp.name, mode)
        os.replace(tmp.name, real)
    except BaseException:
        # A failed cleanup must not replace the original error.
        try:
            os.unlink(tmp.name)
        except OSError as e:
            print(f"   ⚠️  cannot remove {tmp.name} ({type(e).__name__})",
                  file=sys.stderr)
        raise

path = sys.argv[1]
data = {}
try:
    if os.path.lexists(path):
        with open(path) as f:
            data = json.load(f)
except (OSError, ValueError) as e:
    sys.exit(f"   ❌ cannot read {path} ({type(e).__name__}); left untouched")
if not isinstance(data, dict) or not isinstance(data.get("attribution", {}), dict):
    sys.exit(f"   ❌ unexpected structure in {path}; left untouched")
attribution = data.setdefault("attribution", {})
if attribution.get("commit") == "":
    print("   ↪︎ attribution.commit already empty")
else:
    attribution["commit"] = ""
    try:
        write_json_atomic(path, data)
    except OSError as e:
        sys.exit(f"   ❌ cannot write {path} ({type(e).__name__}); left untouched")
    print("   ✅ attribution.commit = \"\"")
PY
}

# ── project: project override template ────────────────────────────────
prepare_project() {
  local project_path="$1" cmd
  require_file "$SCRIPT_DIR/project-override/CLAUDE.md"
  [[ -n "$(find "$SCRIPT_DIR/project-override/.claude/commands" -maxdepth 1 -name '*.md' 2>/dev/null)" ]] ||
    preflight_fail "source file not found: $SCRIPT_DIR/project-override/.claude/commands/*.md"
  if [[ ! -d "$project_path" ]]; then
    preflight_fail "directory not found: $project_path"
  else
    [[ -w "$project_path" ]] || preflight_fail "directory not writable: $project_path"
    require_dir_or_absent "$project_path/.claude"
    require_dir_or_absent "$project_path/.claude/commands"
  fi
  finish_preflight
  plan_copy "$SCRIPT_DIR/project-override/CLAUDE.md" "$project_path/CLAUDE.md"
  for cmd in "$SCRIPT_DIR"/project-override/.claude/commands/*.md; do
    [[ -f "$cmd" ]] || continue
    plan_copy "$cmd" "$project_path/.claude/commands/$(basename "$cmd")"
  done
}

install_project() {
  local project_path="$1"
  echo ""
  echo "📁 Installing project override in $project_path..."
  [[ -d "$project_path" ]] || { echo "   ❌ directory not found: $project_path" >&2; exit 1; }
  if [[ -e "$project_path/CLAUDE.md" || -L "$project_path/CLAUDE.md" ]]; then
    echo "   ⚠️  $project_path/CLAUDE.md exists, not overwritten"
  else
    cp "$SCRIPT_DIR/project-override/CLAUDE.md" "$project_path/CLAUDE.md"
  fi
  mkdir -p "$project_path/.claude/commands"
  cp -n "$SCRIPT_DIR/project-override/.claude/commands/"*.md "$project_path/.claude/commands/" || true
  echo "   ✅ done"
}

# ── Argument parsing: nothing is written before it succeeds ───────────
[[ $# -gt 0 ]] || usage_error
command_name="$1"
shift
link_claude_md=false
backup=false
dry_run=false
project_paths=()
case "$command_name" in
  profile | skills | project) ;;
  *) usage_error "Unknown command: $command_name" ;;
esac
while [[ $# -gt 0 ]]; do
  case "$command_name:$1" in
    profile:--link-claude-md) link_claude_md=true ;;
    profile:--backup | skills:--backup) backup=true ;;
    *:--dry-run) dry_run=true ;;
    project:-*) usage_error "Unknown option for project: $1" ;;
    project:*) project_paths+=("$1") ;;
    *) usage_error "Unknown option for $command_name: $1" ;;
  esac
  shift
done
[[ "$command_name" != project || (${#project_paths[@]} -eq 1 && -n "${project_paths[0]}") ]] ||
  usage_error "project requires exactly one <path>"

echo "🔷 SITYOS Agent Setup · $command_name"
case "$command_name" in
  profile)
    prepare_profile
    run_plan
    ;;
  skills)
    prepare_skills
    run_plan
    install_skills_mcp
    echo ""
    echo "✅ Done. Verify with: claude mcp list  ·  ls -la ~/.claude/skills"
    exit 0
    ;;
  project)
    prepare_project "${project_paths[0]}"
    run_plan
    install_project "${project_paths[0]}"
    ;;
esac

echo ""
echo "✅ Done."
