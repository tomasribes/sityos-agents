#!/usr/bin/env bash
# Runs the ceo-system eval suite (one arm, one run per case, local report).
# The simulated gh is copied to a temporary directory outside $HOME and put
# first in PATH: the sandboxed Bash of each run cannot read the home directory.
# Extra arguments (for example --case dispatch-rol-ausente) go before the
# fixed options, because --allow-tools takes a list and must stay last.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
bin_dir="$(mktemp -d "${TMPDIR:-/tmp}/ceo-eval-bin.XXXXXX")"
cleanup() { rm -f "$bin_dir/gh"; rmdir "$bin_dir"; }
trap cleanup EXIT

install -m 0755 "$repo_root/plugins/ceo-system/evals/bin/gh" "$bin_dir/gh"
export PATH="$bin_dir:$PATH"

cd "$repo_root"
claude plugin eval ./plugins/ceo-system "$@" \
  --ablation none --runs 1 --trust-plugin --no-publish --max-cost-usd 3 \
  --scaffold --allow-tools Bash
