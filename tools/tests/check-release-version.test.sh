#!/usr/bin/env bash
# Tests for tools/check-release-version.sh. Run: bash tools/tests/check-release-version.test.sh
# Each case builds a throwaway git repo and demands the exact exit code.
# VERBOSE=1 also prints the script output of passing cases.
# Exit code = number of failed cases.
set -u
CHECK="$(cd "$(dirname "$0")/.." && pwd)/check-release-version.sh"
fails=0
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT

# Writes the three versions: plugin.json, marketplace metadata.version, plugins[0].version.
set_versions() {
  mkdir -p "$1/plugins/ceo-system/.claude-plugin" "$1/.claude-plugin"
  printf '{"name":"ceo-system","version":"%s"}\n' "$2" > "$1/plugins/ceo-system/.claude-plugin/plugin.json"
  printf '{"metadata":{"version":"%s"},"plugins":[{"name":"ceo-system","version":"%s"}]}\n' "$3" "$4" \
    > "$1/.claude-plugin/marketplace.json"
}

commit_all() {
  git -C "$1" add -A
  git -C "$1" -c user.name=t -c user.email=t@example.invalid -c commit.gpgsign=false commit -q -m "$2"
}

# New repo at version $2 with one plugin file, committed and tagged ceo-system-v$2
# (no tag when $3 is "notag").
new_repo() {
  local dir="$tmp/$1"
  mkdir -p "$dir/plugins/ceo-system/agents"
  git -c init.defaultBranch=master -C "$dir" init -q
  set_versions "$dir" "$2" "$2" "$2"
  printf 'v1\n' > "$dir/plugins/ceo-system/agents/a.md"
  printf 'readme\n' > "$dir/README.md"
  commit_all "$dir" "init"
  if [ "${3:-}" != "notag" ]; then
    git -C "$dir" tag "ceo-system-v$2"
  fi
  printf '%s\n' "$dir"
}

expect_code() {
  local name="$1" want="$2" dir="$3" got
  bash "$CHECK" "$dir" > "$tmp/out" 2>&1
  got=$?
  if [ "$got" -eq "$want" ]; then
    printf 'PASS %s (exit %s)\n' "$name" "$got"
    if [ -n "${VERBOSE:-}" ]; then sed 's/^/  | /' "$tmp/out"; fi
  else
    printf 'FAIL %s (want %s, got %s)\n' "$name" "$want" "$got"
    sed 's/^/  | /' "$tmp/out"
    fails=$((fails + 1))
  fi
}

r=$(new_repo nobump 0.5.1)
printf 'v2\n' > "$r/plugins/ceo-system/agents/a.md"
commit_all "$r" "change plugin"
expect_code "plugin change without bump fails" 1 "$r"
grep -q '^::error::' "$tmp/out" || { printf 'FAIL no-bump case prints ::error::\n'; fails=$((fails + 1)); }

r=$(new_repo patch 0.5.1)
printf 'v2\n' > "$r/plugins/ceo-system/agents/a.md"
set_versions "$r" 0.5.2 0.5.2 0.5.2
commit_all "$r" "change plugin and bump patch"
expect_code "plugin change with patch bump passes" 0 "$r"

r=$(new_repo lower 0.5.1)
printf 'v2\n' > "$r/plugins/ceo-system/agents/a.md"
set_versions "$r" 0.4.9 0.4.9 0.4.9
commit_all "$r" "change plugin and lower version"
expect_code "version lower than the tag fails" 1 "$r"

r=$(new_repo numeric 0.5.9)
git -C "$r" tag ceo-system-v0.10.0
printf 'v2\n' > "$r/plugins/ceo-system/agents/a.md"
set_versions "$r" 0.9.0 0.9.0 0.9.0
commit_all "$r" "change plugin below the highest tag"
expect_code "compares versions numerically, not as text" 1 "$r"

r=$(new_repo mismatch 0.5.1)
set_versions "$r" 0.5.2 0.5.2 0.5.1
commit_all "$r" "mismatched versions"
expect_code "different versions fail" 1 "$r"
grep -q '^::error::Version mismatch' "$tmp/out" || { printf 'FAIL mismatch case prints ::error::\n'; fails=$((fails + 1)); }

r=$(new_repo readme 0.5.1)
printf 'readme v2\n' > "$r/README.md"
commit_all "$r" "docs only"
expect_code "README-only change without bump passes" 0 "$r"

r=$(new_repo notags 0.5.1 notag)
printf 'v2\n' > "$r/plugins/ceo-system/agents/a.md"
commit_all "$r" "change plugin"
expect_code "no tags passes" 0 "$r"

r=$(new_repo invalid 0.5.1)
printf 'v2\n' > "$r/plugins/ceo-system/agents/a.md"
set_versions "$r" 0.6 0.6 0.6
commit_all "$r" "invalid version"
expect_code "invalid version format fails" 1 "$r"

echo "---- failures: $fails"
exit $fails
