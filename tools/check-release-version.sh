#!/usr/bin/env bash
# Release gate for the plugins of the marketplace catalog. Run from the repo root (or pass
# the repo path):
#   bash tools/check-release-version.sh [repo]
#
# For each plugin <name> listed in .plugins[] of .claude-plugin/marketplace.json, fails
# (exit 1, ::error:: naming the plugin or its path) when:
#   - the name is not [a-z0-9-]+ or plugins/<name>/.claude-plugin/plugin.json is missing;
#   - plugin.json .version differs from the version of its catalog entry, or is not X.Y.Z;
#   - plugins/<name> changed since the highest <name>-v* tag and the version is not
#     greater than that tag.
# Also fails when .metadata.version differs from the version of the ceo-system entry
# (looked up by name, not by position). A plugin with no <name>-v* tag yet is accepted.
# Every plugin is checked before exiting, so the CI log lists all the failing ones.
#
# Portable to bash 3.2 (macOS): versions are compared with integer arithmetic, not sort -V.
# The latest tag is the highest version among the tags, not git describe: in a PR the tag
# may not be an ancestor of the merge commit.
set -euo pipefail

repo="${1:-.}"
catalog_json="$repo/.claude-plugin/marketplace.json"
main_plugin="ceo-system"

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

# Checks one catalog plugin. $1 = name (already validated), $2 = version of its entry.
# Prints ::error:: and returns 1 when the plugin fails the gate.
check_plugin() {
  local name="$1" entry_version="$2" plugin_json plugin_version tag_prefix
  local tag v latest_tag="" latest_version=""
  plugin_json="$repo/plugins/$name/.claude-plugin/plugin.json"
  tag_prefix="${name}-v"

  if [ ! -f "$plugin_json" ]; then
    err "Missing $plugin_json"
    return 1
  fi
  plugin_version="$(jq -r '.version // empty' "$plugin_json")"
  if [ "$plugin_version" != "$entry_version" ]; then
    err "Version mismatch in $name: plugin.json=${plugin_version:-<none>}, marketplace entry=${entry_version:-<none>}"
    return 1
  fi
  if ! parse_version "$plugin_version" >/dev/null; then
    err "Invalid version of $name '${plugin_version:-<none>}' in $plugin_json (expected X.Y.Z)"
    return 1
  fi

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
    echo "[$name] No ${tag_prefix}* tag found; version ${plugin_version} accepted."
    return 0
  fi
  if git -C "$repo" diff --quiet "$latest_tag" HEAD -- "plugins/$name"; then
    echo "[$name] plugins/$name unchanged since ${latest_tag}; version ${plugin_version} accepted."
    return 0
  fi
  if version_gt "$plugin_version" "$latest_version"; then
    echo "[$name] plugins/$name changed since ${latest_tag}; version ${plugin_version} > ${latest_version}."
    return 0
  fi
  err "plugins/$name changed since ${latest_tag} but version ${plugin_version} is not greater than ${latest_version}. Bump plugins/$name/.claude-plugin/plugin.json and its marketplace.json entry."
  return 1
}

if [ ! -f "$catalog_json" ]; then
  err "Missing $catalog_json"
  exit 1
fi

# One "name|version" line per catalog entry. "|" is not whitespace, so an empty field
# stays empty instead of shifting the other one.
entries="$(jq -r '.plugins[]? | "\(.name // "")|\(.version // "")"' "$catalog_json")"
if [ -z "$entries" ]; then
  err "No plugins listed in $catalog_json"
  exit 1
fi
catalog_version="$(jq -r '.metadata.version // empty' "$catalog_json")"

failed=0
seen_main=0
while IFS='|' read -r name entry_version; do
  case "$name" in
    '' | *[!a-z0-9-]*)
      err "Invalid plugin name '${name}' in $catalog_json (expected [a-z0-9-]+)"
      failed=1
      continue
      ;;
  esac
  if [ "$name" = "$main_plugin" ]; then
    seen_main=1
    if [ "$catalog_version" != "$entry_version" ]; then
      err "Version mismatch in $name: marketplace metadata.version=${catalog_version:-<none>}, $name entry=${entry_version:-<none>}"
      failed=1
    fi
  fi
  check_plugin "$name" "$entry_version" || failed=1
done <<EOF
$entries
EOF

if [ "$seen_main" -eq 0 ]; then
  err "No ${main_plugin} entry in $catalog_json"
  failed=1
fi

exit "$failed"
