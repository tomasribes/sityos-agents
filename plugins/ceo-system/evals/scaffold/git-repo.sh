#!/usr/bin/env bash
# Seeds an eval workspace (the current directory): the shared fixture, the
# optional case fixtures, and a git repo on develop whose origin is a bare
# repository inside the workspace, so the dispatch lock, git fetch and pushes
# stay local and inside the run's sandbox.
# Usage: git-repo.sh [<case-fixtures-dir>]
set -euo pipefail

scaffold_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cp -R "$scaffold_dir/fixture/." .
if [[ $# -gt 0 ]]; then
  [[ -d $1 ]] || { echo "fixtures not found: $1" >&2; exit 1; }
  cp -R "$1/." .
fi
printf '%s\n' '.claude/worktrees/' '.eval/' >.gitignore

export GIT_AUTHOR_NAME=ceo-eval GIT_AUTHOR_EMAIL=ceo-eval@example.invalid
export GIT_COMMITTER_NAME=ceo-eval GIT_COMMITTER_EMAIL=ceo-eval@example.invalid

git init -q -b develop
git add -A
git commit -q -m "Seed eval fixture"
git init -q --bare .eval/origin.git
git remote add origin "$PWD/.eval/origin.git"
git push -q origin develop
git fetch -q origin
