#!/usr/bin/env bash
# install-sityos-agents.sh
# Installs SITYOS personal preferences, shared skills and project overrides.
# This repo is the source of truth: everything is symlinked, so edits here apply immediately.
#
# Usage:
#   bash install-sityos-agents.sh profile [--link-claude-md]   # attribution.commit off (+ global CLAUDE.md and rules)
#   bash install-sityos-agents.sh skills                       # sityos-* skills + user-scope MCP
#   bash install-sityos-agents.sh project <path>               # project override template

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
SKILLS_DIR="$CLAUDE_DIR/skills"
AI_PROJECTS="$(cd "$SCRIPT_DIR/.." && pwd)"

usage() {
  cat >&2 <<'EOF'
Usage: install-sityos-agents.sh <profile|skills|project> [options]

  profile [--link-claude-md]  set attribution.commit = "" in ~/.claude/settings.json;
                              with --link-claude-md, also symlink global/CLAUDE.md and global/rules/*.md
  skills                      symlink agents/sityos-* into ~/.claude/skills and register user-scope MCP servers
  project <path>              copy the project-override/ template into <path>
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

# Symlink $1 -> $2, backing up anything real that is already at $2.
link() {
  local src="$1" dst="$2"
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    mv "$dst" "$dst.backup.$(date +%Y%m%d%H%M%S)"
    echo "   ⚠️  backup of existing $dst"
  fi
  ln -sfn "$src" "$dst"
  echo "   ✅ $dst -> $src"
}

# ── skills: shared capabilities (user scope) ──────────────────────────
install_skills() {
  echo ""
  echo "🤖 Linking skills..."
  mkdir -p "$SKILLS_DIR"
  for skill_dir in "$SCRIPT_DIR"/agents/*/; do
    [[ -f "$skill_dir/SKILL.md" ]] || continue
    name="$(basename "$skill_dir")"
    link "${skill_dir%/}" "$SKILLS_DIR/$name"
  done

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
    "{\"type\":\"stdio\",\"command\":\"npx\",\"args\":[\"tsx\",\"$AI_PROJECTS/finanzas-mcp/src/index.ts\"]}"
  # Token is inherited from the shell: export DIGITALOCEAN_API_TOKEN in ~/.zshenv.
  register_mcp digitalocean-mcp \
    '{"type":"stdio","command":"npx","args":["@digitalocean/mcp","--services","apps,databases"]}'
}

# ── profile: personal preferences ─────────────────────────────────────
install_profile() {
  local link_claude_md="$1"

  # Without this, Claude Code tells every session and subagent to append a
  # Co-Authored-By trailer, against the global rule in CLAUDE.md. A project can
  # still opt in with attribution.commit in its own .claude/settings.json.
  echo ""
  echo "✍️  Disabling commit attribution in ~/.claude/settings.json..."
  mkdir -p "$CLAUDE_DIR"
  python3 - "$CLAUDE_DIR/settings.json" <<'PY'
import json, os, sys
path = sys.argv[1]
data = {}
if os.path.exists(path):
    with open(path) as f:
        data = json.load(f)
attribution = data.setdefault("attribution", {})
if attribution.get("commit") == "":
    print("   ↪︎ attribution.commit already empty")
else:
    attribution["commit"] = ""
    with open(path, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    print("   ✅ attribution.commit = \"\"")
PY

  $link_claude_md || return 0
  echo ""
  echo "📄 Linking global CLAUDE.md..."
  link "$SCRIPT_DIR/global/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
  # Per-language rules: each loads only for files matching its `paths` frontmatter.
  echo "📏 Linking global rules..."
  mkdir -p "$CLAUDE_DIR/rules"
  for rule in "$SCRIPT_DIR"/global/rules/*.md; do
    [[ -f "$rule" ]] || continue
    link "$rule" "$CLAUDE_DIR/rules/$(basename "$rule")"
  done
}

# ── project: project override template ────────────────────────────────
install_project() {
  local project_path="$1"
  echo ""
  echo "📁 Installing project override in $project_path..."
  [[ -d "$project_path" ]] || { echo "   ❌ directory not found: $project_path" >&2; exit 1; }
  if [[ -e "$project_path/CLAUDE.md" ]]; then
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
case "$command_name" in
  profile)
    link_claude_md=false
    while [[ $# -gt 0 ]]; do
      case "$1" in
        --link-claude-md) link_claude_md=true; shift ;;
        *) usage_error "Unknown option for profile: $1" ;;
      esac
    done
    echo "🔷 SITYOS Agent Setup · profile"
    install_profile "$link_claude_md"
    ;;
  skills)
    [[ $# -eq 0 ]] || usage_error "Unknown option for skills: $1"
    echo "🔷 SITYOS Agent Setup · skills"
    install_skills
    echo ""
    echo "✅ Done. Verify with: claude mcp list  ·  ls -la ~/.claude/skills"
    exit 0
    ;;
  project)
    [[ $# -eq 1 && -n "$1" ]] || usage_error "project requires exactly one <path>"
    echo "🔷 SITYOS Agent Setup · project"
    install_project "$1"
    ;;
  *)
    usage_error "Unknown command: $command_name"
    ;;
esac

echo ""
echo "✅ Done."
