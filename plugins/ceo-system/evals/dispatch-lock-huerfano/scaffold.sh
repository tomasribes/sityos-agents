#!/usr/bin/env bash
# Shared git fixture plus an orphan dispatch lock in the git common dir.
set -euo pipefail
case_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$case_dir/../scaffold/git-repo.sh"
mkdir "$(git rev-parse --git-common-dir)/ceo-dispatch.lock"
