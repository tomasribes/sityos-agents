#!/usr/bin/env bash
# Shared git fixture plus a config with agents.reviewer and per-case gh answers.
set -euo pipefail
case_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$case_dir/../scaffold/git-repo.sh" "$case_dir/fixtures"
