#!/usr/bin/env bash
# Release gate for the ceo-system plugin. Run from the repo root (or pass the repo path):
#   bash tools/check-release-version.sh [repo]
#
# Fails (exit 1, ::error::) when:
#   - plugin.json .version, marketplace.json .metadata.version and .plugins[0].version differ;
#   - plugins/ceo-system changed since the highest ceo-system-v* tag and the version is
#     not greater than that tag.
# Exits 0 otherwise, including when there is no ceo-system-v* tag yet.
#
# Portable to bash 3.2 (macOS): versions are compared with integer arithmetic, not sort -V.
# The latest tag is the highest version among the tags, not git describe: in a PR the tag
# may not be an ancestor of the merge commit.
set -euo pipefail

repo="${1:-.}"
plugin_json="$repo/plugins/ceo-system/.claude-plugin/plugin.json"
catalog_json="$repo/.claude-plugin/marketplace.json"
tag_prefix="ceo-system-v"

err() { printf '::error::%s\n' "$1"; }

# Prints "major minor patch" for a strict X.Y.Z version; returns 1 otherwise.
parse_version() {
  local v="$1" major minor patch extra
  case "$v" in
    *[!0-9.]* | '' | .* | *. | *..*) return 1 ;;
  esac
  IFS=. read -r major minor patch extra <<EOF
$v
EOF
  if [ -z "$major" ] || [ -z "$minor" ] || [ -z "$patch" ] || [ -n "$extra" ]; then
    return 1
  fi
  printf '%s %s %s\n' "$((10#$major))" "$((10#$minor))" "$((10#$patch))"
}

# Returns 0 when version $1 is strictly greater than version $2 (both valid X.Y.Z).
version_gt() {
  local a b a1 a2 a3 b1 b2 b3
  a="$(parse_version "$1")"
  b="$(parse_version "$2")"
  read -r a1 a2 a3 <<EOF
$a
EOF
  read -r b1 b2 b3 <<EOF
$b
EOF
  [ "$a1" -ne "$b1" ] && { [ "$a1" -gt "$b1" ]; return; }
  [ "$a2" -ne "$b2" ] && { [ "$a2" -gt "$b2" ]; return; }
  [ "$a3" -gt "$b3" ]
}

for f in "$plugin_json" "$catalog_json"; do
  if [ ! -f "$f" ]; then
    err "Missing $f"
    exit 1
  fi
done

plugin_version="$(jq -r '.version // empty' "$plugin_json")"
catalog_version="$(jq -r '.metadata.version // empty' "$catalog_json")"
entry_version="$(jq -r '.plugins[0].version // empty' "$catalog_json")"

if [ "$plugin_version" != "$catalog_version" ] || [ "$plugin_version" != "$entry_version" ]; then
  err "Version mismatch: plugin.json=${plugin_version:-<none>}, marketplace metadata.version=${catalog_version:-<none>}, plugins[0].version=${entry_version:-<none>}"
  exit 1
fi
if ! parse_version "$plugin_version" >/dev/null; then
  err "Invalid version '${plugin_version:-<none>}' in $plugin_json (expected X.Y.Z)"
  exit 1
fi

latest_tag=""
latest_version=""
while IFS= read -r tag; do
  [ -n "$tag" ] || continue
  v="${tag#"$tag_prefix"}"
  parse_version "$v" >/dev/null || continue
  if [ -z "$latest_version" ] || version_gt "$v" "$latest_version"; then
    latest_tag="$tag"
    latest_version="$v"
  fi
done <<EOF
$(git -C "$repo" tag -l "${tag_prefix}*")
EOF

if [ -z "$latest_tag" ]; then
  echo "No ${tag_prefix}* tag found; version ${plugin_version} accepted."
  exit 0
fi

if git -C "$repo" diff --quiet "$latest_tag" HEAD -- plugins/ceo-system; then
  echo "plugins/ceo-system unchanged since ${latest_tag}; version ${plugin_version} accepted."
  exit 0
fi

if version_gt "$plugin_version" "$latest_version"; then
  echo "plugins/ceo-system changed since ${latest_tag}; version ${plugin_version} > ${latest_version}."
  exit 0
fi

err "plugins/ceo-system changed since ${latest_tag} but version ${plugin_version} is not greater than ${latest_version}. Bump plugin.json and marketplace.json."
exit 1
