#!/usr/bin/env bash
# Tests for install-sityos-agents.sh in a throwaway profile.
# Run: bash tools/tests/install-sityos-agents.test.sh
# Exit code = number of failed cases, or 99 if HOME is ever outside the temp dir.
#
# The installer only runs with HOME under a fresh temp dir and with a fake
# `claude` first in PATH, so the owner's real ~/.claude is never touched.
set -u
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
INSTALLER="$REPO/install-sityos-agents.sh"
fails=0
tmp=$(mktemp -d)
outside=$(mktemp -d)
trap 'rm -r "$tmp" "$outside"' EXIT

ok()   { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; fails=$((fails + 1)); }
expect() { if eval "$2"; then ok "$1"; else fail "$1"; fi; }

home="$tmp/home"
log="$tmp/claude-calls.log"
mkdir -p "$home" "$tmp/bin"

# Fake claude: logs every call. `mcp get` succeeds so the installer takes the
# "already registered" branch; anything else fails loudly.
cat > "$tmp/bin/claude" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$log"
[ "\${1:-} \${2:-}" = "mcp get" ] && exit 0
echo "fake claude: unexpected call: \$*" >&2
exit 1
EOF
chmod +x "$tmp/bin/claude"

# Refuses to run the installer unless HOME is under $tmp. Call it in a subshell.
guarded_install() {
  case "$HOME" in
    "$tmp"/*) ;;
    *) echo "GUARD: HOME=$HOME is outside $tmp, installer not run" >&2; exit 99 ;;
  esac
  bash "$INSTALLER" "$@"
}

# Runs the installer in the temp profile; stdout goes to $tmp/out and stderr
# to $tmp/err. A tripped guard aborts the whole test with 99.
install_in_tmp() {
  local rc=0
  (export HOME="$home" PATH="$tmp/bin:$PATH"; guarded_install "$@") >"$tmp/out" 2>"$tmp/err" || rc=$?
  if [ "$rc" -eq 99 ]; then
    cat "$tmp/out" "$tmp/err" >&2
    exit 99
  fi
  return "$rc"
}

# The usage on stderr names the three subcommands.
usage_on_stderr() {
  grep -qF 'Usage: install-sityos-agents.sh <profile|skills|project>' "$tmp/err" &&
    grep -qE '^  profile \[--link-claude-md\]' "$tmp/err" &&
    grep -qE '^  skills ' "$tmp/err" &&
    grep -qE '^  project <path>' "$tmp/err"
}

# ── Guard ──────────────────────────────────────────────────────────────
rc=0
(export HOME="$outside" PATH="$tmp/bin:$PATH"; guarded_install skills) >/dev/null 2>&1 || rc=$?
expect "guard exits 99 when HOME is outside the temp dir" '[ "$rc" -eq 99 ]'
expect "guard leaves the outside HOME untouched" '[ -z "$(ls -A "$outside")" ]'
expect "guard never reaches the installer (no claude call)" '[ ! -e "$log" ]'

# ── Usage errors: exit 2, usage on stderr, nothing written ─────────────
old_project="$tmp/old-project"
mkdir -p "$old_project"
usage_case() {
  local label="$1"; shift
  local rc=0
  install_in_tmp "$@" || rc=$?
  expect "$label exits 2" '[ "$rc" -eq 2 ]'
  expect "$label prints the usage on stderr" 'usage_on_stderr'
  expect "$label leaves HOME empty" '[ -z "$(ls -A "$home")" ]'
  expect "$label makes no claude call" '[ ! -e "$log" ]'
}
usage_case "no arguments"
usage_case "unknown subcommand"         bogus
usage_case "legacy --project"           --project "$old_project"
usage_case "legacy --link-claude-md"    --link-claude-md
usage_case "profile with unknown option" profile --bogus
usage_case "skills with an argument"    skills --link-claude-md
usage_case "project without a path"     project
usage_case "project with an empty path" project ""
usage_case "project with --backup"      project "$old_project" --backup
expect "legacy --project and project --backup leave the project empty" '[ -z "$(ls -A "$old_project")" ]'

# Plan lines that would write something.
writes_planned() { grep -qE '^   (link|copy|json-merge|backup|collision) ' "$tmp/out"; }

# ── --dry-run on an empty profile: plan printed, nothing written ───────
rc=0
install_in_tmp profile --link-claude-md --dry-run || rc=$?
expect "profile --dry-run exits 0" '[ "$rc" -eq 0 ]'
expect "profile --dry-run plans the settings merge and the links" \
  'grep -qE "^   json-merge +$home/.claude/settings.json" "$tmp/out" && grep -qE "^   link +$home/.claude/CLAUDE.md -> $REPO/global/CLAUDE.md" "$tmp/out"'
expect "profile --dry-run leaves HOME empty" '[ -z "$(ls -A "$home")" ]'
expect "profile --dry-run makes no claude call" '[ ! -e "$log" ]'

rc=0
install_in_tmp skills --dry-run || rc=$?
expect "skills --dry-run exits 0" '[ "$rc" -eq 0 ]'
expect "skills --dry-run plans the skill links" 'grep -qE "^   link +$home/.claude/skills/sityos-" "$tmp/out"'
expect "skills --dry-run lists the MCP servers outside the plan" \
  'grep -qE "^   mcp +finanzas-personales \(fuera del plan\)" "$tmp/out" && grep -qE "^   mcp +digitalocean-mcp \(fuera del plan\)" "$tmp/out"'
expect "skills --dry-run leaves HOME empty" '[ -z "$(ls -A "$home")" ]'
expect "skills --dry-run makes no claude call" '[ ! -e "$log" ]'

dry_project="$tmp/dry-project"
mkdir -p "$dry_project"
rc=0
install_in_tmp project "$dry_project" --dry-run || rc=$?
expect "project --dry-run exits 0" '[ "$rc" -eq 0 ]'
expect "project --dry-run plans the template copy" 'grep -qE "^   copy +$dry_project/CLAUDE.md" "$tmp/out"'
expect "project --dry-run leaves the project empty" '[ -z "$(ls -A "$dry_project")" ]'
expect "project --dry-run leaves HOME empty" '[ -z "$(ls -A "$home")" ]'
expect "project --dry-run makes no claude call" '[ ! -e "$log" ]'

# ── profile: invalid settings.json fails the preflight ─────────────────
mkdir -p "$home/.claude"
printf '{ "model": "opus",\n' > "$home/.claude/settings.json"
cp "$home/.claude/settings.json" "$tmp/settings.invalid"
rc=0
install_in_tmp profile --link-claude-md || rc=$?
expect "profile with invalid settings.json exits 1" '[ "$rc" -eq 1 ]'
expect "profile with invalid settings.json reports it" 'grep -F "invalid JSON" "$tmp/err" | grep -qF ": $home/.claude/settings.json"'
expect "invalid settings.json is left intact" 'cmp -s "$tmp/settings.invalid" "$home/.claude/settings.json"'
expect "invalid settings.json: nothing else written" '[ "$(ls -A "$home/.claude")" = "settings.json" ]'
expect "invalid settings.json: no claude call" '[ ! -e "$log" ]'

# ── profile ────────────────────────────────────────────────────────────
cat > "$home/.claude/settings.json" <<'EOF'
{
  "model": "opus",
  "permissions": {"allow": ["Bash(ls:*)"]},
  "attribution": {"pr": "keep me"}
}
EOF

check_settings() {
  python3 - "$home/.claude/settings.json" <<'PY'
import json, sys
with open(sys.argv[1]) as f:
    data = json.load(f)
assert data["attribution"]["commit"] == ""
assert data["attribution"]["pr"] == "keep me"
assert data["model"] == "opus"
assert data["permissions"] == {"allow": ["Bash(ls:*)"]}
PY
}

chmod 640 "$home/.claude/settings.json"
rc=0
install_in_tmp profile || rc=$?
expect "profile exits 0" '[ "$rc" -eq 0 ]'
expect "profile keeps the mode of settings.json (640, not the temp file's 600)" \
  '[ "$(python3 -c "import os,sys;print(oct(os.stat(sys.argv[1]).st_mode & 0o777))" "$home/.claude/settings.json")" = "0o640" ]'
expect "profile: attribution.commit is empty and other keys are intact" 'check_settings'
expect "profile does not link skills" '[ ! -e "$home/.claude/skills" ]'
expect "profile without --link-claude-md does not link CLAUDE.md" '[ ! -e "$home/.claude/CLAUDE.md" ]'
expect "profile makes no claude call" '[ ! -e "$log" ]'

rc=0
install_in_tmp profile || rc=$?
expect "second profile run exits 0" '[ "$rc" -eq 0 ]'
expect "second profile run prints attribution.commit already empty" \
  'grep -qF "attribution.commit already empty" "$tmp/out"'
expect "settings are still intact after the second run" 'check_settings'

# ── profile: settings.json is replaced atomically ──────────────────────
file_mode() { python3 -c 'import os,sys;print(oct(os.stat(sys.argv[1]).st_mode & 0o777))' "$1"; }
# Anything left in the directory besides the expected entries is a stray temp file.
only_entries() { [ "$(ls -A "$1" | sort | tr '\n' ' ')" = "$2" ]; }

settings="$home/.claude/settings.json"
cp "$settings" "$tmp/settings.saved"
real_settings="$tmp/dotfiles/settings.json"
mkdir -p "$tmp/dotfiles"
printf '{"model": "opus"}\n' > "$real_settings"
rm "$settings"
ln -s "$real_settings" "$settings"
rc=0
install_in_tmp profile || rc=$?
expect "profile with a symlinked settings.json exits 0" '[ "$rc" -eq 0 ]'
expect "symlinked settings.json is still a symlink to the same target" \
  '[ -L "$settings" ] && [ "$(readlink "$settings")" = "$real_settings" ]'
expect "symlink target has attribution.commit empty" \
  'python3 -c "import json,sys;assert json.load(open(sys.argv[1]))[\"attribution\"][\"commit\"] == \"\"" "$real_settings"'
expect "symlinked settings.json: no temp file next to the target" 'only_entries "$tmp/dotfiles" "settings.json "'
rm "$settings"

python3 - "$tmp/settings.saved" <<'PY'
import json, sys
with open(sys.argv[1]) as f:
    data = json.load(f)
del data["attribution"]["commit"]
with open(sys.argv[1], "w") as f:
    json.dump(data, f)
PY
cp "$tmp/settings.saved" "$settings"
chmod 600 "$settings"
entries_before="$(ls -A "$home/.claude" | sort | tr '\n' ' ')"
rc=0
install_in_tmp profile || rc=$?
expect "profile with a 600 settings.json exits 0" '[ "$rc" -eq 0 ]'
expect "settings.json keeps mode 600" '[ "$(file_mode "$settings")" = "0o600" ]'
expect "600 settings.json: attribution.commit is empty and other keys are intact" 'check_settings'
expect "600 settings.json: no temp file next to it" 'only_entries "$home/.claude" "$entries_before"'

# ── profile: a failed write exits non-zero and leaves no temp file ─────
# Each case starts from a settings.json that still needs the merge.
cp "$tmp/settings.saved" "$settings"

# settings.json turns invalid between the preflight and the write. A python3
# wrapper corrupts it right before the second python3 call (merge_settings).
real_python="$(command -v python3)"
mkdir -p "$tmp/racebin"
cat > "$tmp/racebin/python3" <<EOF
#!/usr/bin/env bash
n=\$(( \$(cat "$tmp/python-calls" 2>/dev/null || echo 0) + 1 ))
echo "\$n" > "$tmp/python-calls"
[ "\$n" -eq 2 ] && printf '{ "model": \n' > "$settings"
exec "$real_python" "\$@"
EOF
chmod +x "$tmp/racebin/python3"
printf '{ "model": \n' > "$tmp/settings.corrupted"
entries_before="$(ls -A "$home/.claude" | sort | tr '\n' ' ')"
rm -f "$tmp/python-calls"
rc=0
PATH="$tmp/racebin:$PATH" install_in_tmp profile || rc=$?
expect "settings.json invalid at write time: python3 ran twice" '[ "$(cat "$tmp/python-calls")" = 2 ]'
expect "settings.json invalid at write time exits non-zero" '[ "$rc" -ne 0 ]'
expect "settings.json invalid at write time reports it" 'grep -qF "cannot read $settings" "$tmp/err"'
expect "settings.json invalid at write time is left intact" 'cmp -s "$tmp/settings.corrupted" "$settings"'
expect "settings.json invalid at write time: no temp file" 'only_entries "$home/.claude" "$entries_before"'
cp "$tmp/settings.saved" "$settings"

# os.replace fails after the temp file is written, and removing the temp file
# fails too: the original error is reported and the temp file is gone.
mkdir -p "$tmp/inject"
cat > "$tmp/inject/sitecustomize.py" <<'PY'
import os
_unlink = os.unlink
def _replace(src, dst, *args, **kwargs):
    raise PermissionError("injected os.replace failure")
def _unlink_then_fail(path, *args, **kwargs):
    _unlink(path, *args, **kwargs)
    raise FileNotFoundError("injected os.unlink failure")
os.replace = _replace
os.unlink = _unlink_then_fail
PY
rc=0
PYTHONPATH="$tmp/inject" install_in_tmp profile || rc=$?
expect "failed os.replace exits non-zero" '[ "$rc" -ne 0 ]'
expect "failed os.replace reports the original error, not the cleanup one" \
  'grep -qF "cannot write $settings (PermissionError)" "$tmp/err"'
expect "failed os.replace warns about the failed cleanup" 'grep -qF "cannot remove" "$tmp/err"'
expect "failed os.replace leaves settings.json intact" 'cmp -s "$tmp/settings.saved" "$settings"'
expect "failed os.replace: no temp file" 'only_entries "$home/.claude" "$entries_before"'

# The real settings.json sits in a read-only directory, so the temp file
# cannot be created. Root can write anywhere, so this case is skipped there.
if [ "$(id -u)" -ne 0 ]; then
  ro_dir="$tmp/ro-dotfiles"
  mkdir -p "$ro_dir"
  cp "$tmp/settings.saved" "$ro_dir/settings.json"
  rm "$settings"
  ln -s "$ro_dir/settings.json" "$settings"
  chmod 555 "$ro_dir"
  rc=0
  install_in_tmp profile || rc=$?
  chmod 755 "$ro_dir"
  expect "read-only settings directory exits non-zero" '[ "$rc" -ne 0 ]'
  expect "read-only settings directory reports it" 'grep -qF "cannot write $settings" "$tmp/err"'
  expect "read-only settings directory leaves settings.json intact" 'cmp -s "$tmp/settings.saved" "$ro_dir/settings.json"'
  expect "read-only settings directory: no temp file" 'only_entries "$ro_dir" "settings.json "'
  rm "$settings"
  cp "$tmp/settings.saved" "$settings"
else
  echo "SKIP read-only settings directory: running as root, which ignores the mode"
fi

rc=0
install_in_tmp profile --link-claude-md || rc=$?
expect "profile --link-claude-md exits 0" '[ "$rc" -eq 0 ]'
expect "CLAUDE.md is a symlink to global/CLAUDE.md" \
  '[ -L "$home/.claude/CLAUDE.md" ] && [ "$(readlink "$home/.claude/CLAUDE.md")" = "$REPO/global/CLAUDE.md" ]'
rules=0
for rule in "$REPO"/global/rules/*.md; do
  [ -f "$rule" ] || continue
  rules=$((rules + 1))
  dst="$home/.claude/rules/$(basename "$rule")"
  expect "rule $(basename "$rule") is a symlink to its source" \
    '[ -L "$dst" ] && [ "$(readlink "$dst")" = "$rule" ]'
done
expect "at least one global rule was checked" '[ "$rules" -gt 0 ]'
expect "profile --link-claude-md does not link skills" '[ ! -e "$home/.claude/skills" ]'
expect "profile --link-claude-md makes no claude call" '[ ! -e "$log" ]'

rc=0
install_in_tmp profile --link-claude-md || rc=$?
expect "second profile --link-claude-md run exits 0" '[ "$rc" -eq 0 ]'
expect "second profile --link-claude-md run plans only skips" '! writes_planned && grep -qE "^   skip " "$tmp/out"'

# ── profile: collisions abort unless --backup ──────────────────────────
other="$tmp/other-source.md"
printf 'other\n' > "$other"
rule_names=()
for rule in "$REPO"/global/rules/*.md; do
  [ -f "$rule" ] && rule_names+=("$(basename "$rule")")
done
real_rule="$home/.claude/rules/${rule_names[0]}"
unlinked_rule="$home/.claude/rules/${rule_names[1]}"
ln -sfn "$other" "$home/.claude/CLAUDE.md"
rm "$real_rule" "$unlinked_rule"
printf 'real\n' > "$real_rule"
cp "$home/.claude/settings.json" "$tmp/settings.before"
backups() { find "$home" -name '*.backup.*' | wc -l | tr -d ' '; }

rc=0
install_in_tmp profile --link-claude-md || rc=$?
expect "profile with collisions exits 1" '[ "$rc" -eq 1 ]'
expect "profile lists every collision" \
  'grep -qF "   $home/.claude/CLAUDE.md" "$tmp/err" && grep -qF "   $real_rule" "$tmp/err"'
expect "collision: symlink to another source is intact" '[ "$(readlink "$home/.claude/CLAUDE.md")" = "$other" ]'
expect "collision: real file is intact" '[ ! -L "$real_rule" ] && [ "$(cat "$real_rule")" = "real" ]'
expect "collision: non-colliding links are not written" '[ ! -e "$unlinked_rule" ] && [ ! -L "$unlinked_rule" ]'
expect "collision: settings.json is not written" 'cmp -s "$tmp/settings.before" "$home/.claude/settings.json"'
expect "collision: no backup created" '[ "$(backups)" -eq 0 ]'

rc=0
install_in_tmp profile --link-claude-md --backup || rc=$?
expect "profile --backup exits 0" '[ "$rc" -eq 0 ]'
expect "profile --backup links CLAUDE.md" '[ "$(readlink "$home/.claude/CLAUDE.md")" = "$REPO/global/CLAUDE.md" ]'
expect "profile --backup keeps the old symlink as a backup" \
  '[ "$(readlink "$home"/.claude/CLAUDE.md.backup.*)" = "$other" ]'
expect "profile --backup links the colliding rule" '[ "$(readlink "$real_rule")" = "$REPO/global/rules/${rule_names[0]}" ]'
expect "profile --backup keeps the real file as a backup" '[ "$(cat "$real_rule".backup.*)" = "real" ]'
expect "profile --backup links the missing rule" '[ "$(readlink "$unlinked_rule")" = "$REPO/global/rules/${rule_names[1]}" ]'
expect "profile --backup makes no claude call" '[ ! -e "$log" ]'

# ── skills ─────────────────────────────────────────────────────────────
cp "$home/.claude/settings.json" "$tmp/settings.before"
rc=0
install_in_tmp skills || rc=$?
expect "skills exits 0" '[ "$rc" -eq 0 ]'
skills=0
for dir in "$REPO"/agents/sityos-*/; do
  [ -f "$dir/SKILL.md" ] || continue
  name="$(basename "$dir")"
  skills=$((skills + 1))
  dst="$home/.claude/skills/$name"
  expect "skill $name is a symlink to its source" \
    '[ -L "$dst" ] && [ "$(readlink "$dst")" = "${dir%/}" ]'
done
expect "at least one sityos-* skill was checked" '[ "$skills" -gt 0 ]'
expect "skills does not touch settings.json" 'cmp -s "$tmp/settings.before" "$home/.claude/settings.json"'
expect "skills checks the user-scope MCP servers" 'grep -q "^mcp get finanzas-personales" "$log" && grep -q "^mcp get digitalocean-mcp" "$log"'
expect "no mcp add-json call" '! grep -q "mcp add-json" "$log"'

rc=0
install_in_tmp skills || rc=$?
expect "second skills run exits 0" '[ "$rc" -eq 0 ]'
expect "second skills run plans only skips" '! writes_planned && grep -qE "^   skip " "$tmp/out"'

# ── skills: a real directory collides ──────────────────────────────────
rm -f "$log"
skill_dst="$home/.claude/skills/$name"
rm "$skill_dst"
mkdir "$skill_dst"
printf 'mine\n' > "$skill_dst/SKILL.md"
rc=0
install_in_tmp skills || rc=$?
expect "skills with a collision exits 1" '[ "$rc" -eq 1 ]'
expect "skills lists the collision" 'grep -qF "   $skill_dst" "$tmp/err"'
expect "skills collision: real directory is intact" '[ ! -L "$skill_dst" ] && [ "$(cat "$skill_dst/SKILL.md")" = "mine" ]'
expect "skills collision: no claude call" '[ ! -e "$log" ]'

rc=0
install_in_tmp skills --backup || rc=$?
expect "skills --backup exits 0" '[ "$rc" -eq 0 ]'
expect "skills --backup links the skill" '[ "$(readlink "$skill_dst")" = "${dir%/}" ]'
expect "skills --backup keeps the real directory as a backup" '[ "$(cat "$skill_dst".backup.*/SKILL.md)" = "mine" ]'

# ── --backup: a taken backup name gets a numeric suffix ────────────────
# Occupies <dst>.backup.<STAMP> for this second and the next 30, so the run
# below always finds its first choice taken.
claude_md="$home/.claude/CLAUDE.md"
ln -sfn "$other" "$claude_md"
python3 - "$claude_md" <<'PY'
import os, sys, time
for offset in range(31):
    stamp = time.strftime("%Y%m%d%H%M%S", time.localtime(time.time() + offset))
    path = f"{sys.argv[1]}.backup.{stamp}"
    if not os.path.lexists(path):  # an earlier run's backup is already taken
        with open(path, "w") as f:
            f.write("taken\n")
PY
taken_before="$(grep -lx taken "$claude_md".backup.* | wc -l | tr -d ' ')"
rc=0
install_in_tmp profile --link-claude-md --backup || rc=$?
expect "--backup with a taken backup name exits 0" '[ "$rc" -eq 0 ]'
expect "--backup with a taken backup name links CLAUDE.md" '[ "$(readlink "$claude_md")" = "$REPO/global/CLAUDE.md" ]'
expect "--backup with a taken backup name uses a numeric suffix" \
  'suffixed=("$claude_md".backup.*.1) && [ "$(readlink "${suffixed[0]}")" = "$other" ]'
expect "--backup with a taken backup name leaves existing backups intact" \
  '[ "$(grep -lx taken "$claude_md".backup.* | wc -l | tr -d " ")" = "$taken_before" ]'
expect "--backup with a taken backup name reports no collision" '! grep -qF "collision" "$tmp/err"'

# ── project ────────────────────────────────────────────────────────────
rm -f "$log"
not_a_dir="$tmp/not-a-dir"
printf 'keep\n' > "$not_a_dir"
rc=0
install_in_tmp project "$not_a_dir" || rc=$?
expect "project on a file exits non-zero" '[ "$rc" -ne 0 ]'
expect "project on a file leaves it untouched" '[ "$(cat "$not_a_dir")" = "keep" ]'
expect "project on a file creates nothing next to it" '[ ! -e "$not_a_dir/CLAUDE.md" ] && [ ! -e "$tmp/.claude" ]'

missing="$tmp/missing-project"
rc=0
install_in_tmp project "$missing" || rc=$?
expect "project on a missing path exits non-zero" '[ "$rc" -ne 0 ]'
expect "project on a missing path does not create it" '[ ! -e "$missing" ]'

project="$tmp/project"
mkdir -p "$project"
rc=0
install_in_tmp project "$project" || rc=$?
expect "project exits 0" '[ "$rc" -eq 0 ]'
expect "project copies the CLAUDE.md template" 'cmp -s "$REPO/project-override/CLAUDE.md" "$project/CLAUDE.md"'
commands=0
for cmd in "$REPO"/project-override/.claude/commands/*.md; do
  [ -f "$cmd" ] || continue
  commands=$((commands + 1))
  expect "project copies command $(basename "$cmd")" \
    'cmp -s "$cmd" "$project/.claude/commands/$(basename "$cmd")"'
done
expect "at least one project command was checked" '[ "$commands" -gt 0 ]'
expect "project makes no claude call" '[ ! -e "$log" ]'

rc=0
install_in_tmp project "$project" || rc=$?
expect "second project run exits 0" '[ "$rc" -eq 0 ]'
expect "second project run plans only skips" '! writes_planned && grep -qE "^   skip " "$tmp/out"'

# ── project: a broken symlink is a collision, never written through ────
broken_project="$tmp/broken-project"
nowhere="$tmp/nowhere/CLAUDE.md"
first_cmd="$(basename "$(find "$REPO/project-override/.claude/commands" -maxdepth 1 -name '*.md' | sort | head -n 1)")"
# The link targets sit in an existing directory, so writing through them would succeed.
mkdir -p "$broken_project/.claude/commands" "$tmp/nowhere"
ln -s "$nowhere" "$broken_project/CLAUDE.md"
ln -s "$tmp/nowhere/cmd.md" "$broken_project/.claude/commands/$first_cmd"
rc=0
install_in_tmp project "$broken_project" --dry-run || rc=$?
expect "project --dry-run with a broken symlink exits 1" '[ "$rc" -eq 1 ]'
expect "project --dry-run plans the broken symlinks as collisions" \
  'grep -qE "^   collision +$broken_project/CLAUDE.md" "$tmp/out" && grep -qE "^   collision +$broken_project/.claude/commands/$first_cmd" "$tmp/out"'
rc=0
install_in_tmp project "$broken_project" || rc=$?
expect "project with a broken symlink exits 1" '[ "$rc" -eq 1 ]'
expect "project lists the broken symlinks" \
  'grep -qF "   $broken_project/CLAUDE.md" "$tmp/err" && grep -qF "   $broken_project/.claude/commands/$first_cmd" "$tmp/err"'
expect "project collision message does not offer --backup" '! grep -qF -- "--backup" "$tmp/err"'
expect "project never writes through a broken symlink" '[ -z "$(ls -A "$tmp/nowhere")" ]'
expect "project with a broken symlink copies nothing" \
  '[ "$(find "$broken_project" -type f | wc -l | tr -d " ")" -eq 0 ]'
expect "project with a broken symlink makes no claude call" '[ ! -e "$log" ]'

# Root can write anywhere, so this case only runs as a regular user.
if [ "$(id -u)" -ne 0 ]; then
  read_only="$tmp/read-only-project"
  mkdir -p "$read_only"
  chmod 555 "$read_only"
  rc=0
  install_in_tmp project "$read_only" || rc=$?
  chmod 755 "$read_only"
  expect "project on a read-only directory exits 1" '[ "$rc" -eq 1 ]'
  expect "project on a read-only directory reports it" 'grep -qF "directory not writable: $read_only" "$tmp/err"'
  expect "project on a read-only directory writes nothing" '[ -z "$(ls -A "$read_only")" ]'
fi

echo "---- failures: $fails"
exit $fails
