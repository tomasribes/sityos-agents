#!/usr/bin/env bash
# Test matrix for hooks/deny-dangerous.sh. Run: bash tests/deny-dangerous.test.sh
# Exit code = number of failed cases.
set -u
HOOK="$(cd "$(dirname "$0")/.." && pwd)/hooks/deny-dangerous.sh"
fails=0

t() {
  local exp="$1" tool="$2" key="$3" val="$4" json rc got
  json=$(jq -nc --arg t "$tool" --arg k "$key" --arg v "$val" '{tool_name:$t, tool_input:{($k):$v}}')
  printf '%s' "$json" | "$HOOK" >/dev/null 2>&1; rc=$?
  # Any exit code other than 0 (allowed) or 2 (blocked) is a hook failure, never a pass.
  case $rc in 0) got=ok ;; 2) got=DENY ;; *) got="rc=$rc" ;; esac
  if [ "$got" = "$exp" ]; then
    printf 'PASS %-4s %-5s %s\n' "$exp" "$tool" "$val"
  else
    printf 'FAIL %-4s %-5s %s (got %s)\n' "$exp" "$tool" "$val" "$got"; fails=$((fails + 1))
  fi
}

# tj <exp> '<json>': passes the hook input as is (cases that need fields such as cwd).
tj() {
  local exp="$1" json="$2" rc got
  printf '%s' "$json" | "$HOOK" >/dev/null 2>&1; rc=$?
  case $rc in 0) got=ok ;; 2) got=DENY ;; *) got="rc=$rc" ;; esac
  if [ "$got" = "$exp" ]; then
    printf 'PASS %-4s json  %s\n' "$exp" "$json"
  else
    printf 'FAIL %-4s json  %s (got %s)\n' "$exp" "$json" "$got"; fails=$((fails + 1))
  fi
}

B=Bash; c=command
# git
t DENY $B $c 'git push origin master'
t DENY $B $c 'git push origin HEAD:main'
t DENY $B $c 'git push --force origin feature'
t DENY $B $c 'git push -f'
t ok   $B $c 'git push -u origin sito/dev-12-defer-css'
t ok   $B $c 'git push origin develop'
t DENY $B $c 'git reset --hard HEAD~1'
t DENY $B $c 'gh pr merge 12 --squash'
t ok   $B $c 'gh pr create --base develop --title "DEV-12: x"'
# git push with full refs, quotes, deletion, wildcards and whole-repo pushes
t DENY $B $c 'git push origin HEAD:refs/heads/master'
t DENY $B $c 'git push origin HEAD:refs/heads/main'
t DENY $B $c 'git push origin "HEAD:refs/heads/master"'
t DENY $B $c 'git push origin :refs/heads/master'
t DENY $B $c 'git push origin --delete master'
t DENY $B $c "git push origin 'refs/heads/*:refs/heads/*'"
t DENY $B $c 'git push --all origin'
t DENY $B $c 'git push --mirror origin'
t DENY $B $c 'git -C /repo push origin HEAD:refs/heads/master'
t ok   $B $c 'git push origin HEAD:refs/heads/sito/dev-1-x'
t ok   $B $c 'git push -u origin feature/master-plan'
t ok   $B $c 'git push origin mastery'
t ok   $B $c 'echo audit'
# git with global options (-C, -c, --git-dir, --no-pager) before the subcommand
t DENY $B $c 'git -C /repo push origin master'
t DENY $B $c 'git -C "/tmp/a b" push --force origin x'
t DENY $B $c 'git -c user.name=x push origin HEAD:main'
t DENY $B $c 'git --git-dir=/repo/.git reset --hard'
t DENY $B $c 'git -C /repo clean -fd'
t DENY $B $c 'git --no-pager -C /repo branch -D develop'
t ok   $B $c 'git -C .claude/worktrees/ceo-log push origin ceo-log'
t ok   $B $c 'git -C /repo log --oneline -5'
t ok   $B $c 'git -C /repo commit -m "x" -- .ceo/ceo-log.md'
# git with a global option the hook does not normalize (closing rule)
t DENY $B $c 'git --literal-pathspecs push origin master'
t DENY $B $c 'git --exec-path=/usr/lib/git-core push --force origin x'
t DENY $B $c 'git --config-env=core.pager=PAGER reset --hard'
t DENY $B $c 'git --no-replace-objects clean -fd'
t DENY $B $c 'git --literal-pathspecs push origin feature'
t ok   $B $c 'git --version'
t ok   $B $c 'git --literal-pathspecs log --oneline -5'
# filesystem
t DENY $B $c 'rm -rf build/'
t DENY $B $c 'rm -fr node_modules'
t ok   $B $c 'rm -f tmp.txt'
# database / containers
t DENY $B $c 'make drush c="sql-drop -y"'
t DENY $B $c 'make drush c="si -y"'
t DENY $B $c 'drush site:install standard'
t ok   $B $c 'make drush c="cex -y"'
t ok   $B $c 'make drush c="cr"'
t DENY $B $c 'docker compose down -v'
t ok   $B $c 'docker compose down'
# production
t DENY $B $c './scripts/deploy.sh --ci-deploy --droplet 1.2.3.4'
t ok   $B $c './scripts/build-artifact.sh'
t DENY $B $c 'doctl compute droplet list'
t DENY $B $c 'make upload-backup b=x.gz h=1.2.3.4 r=--restore'
t DENY $B $c 'make download-db-from-prod r=--restore'
t DENY $B $c 'make download-files-from-prod dr=--dry-run'
t DENY $B $c 'make cim-live'
t DENY $B $c 'make -C /repo cim-live'
t DENY $B $c 'make restore-db'
t ok   $B $c 'make cim-dev'
t ok   $B $c 'make build-sao'
t DENY $B $c 'gh workflow run build-release.yml --ref master'
t DENY $B $c 'gh workflow run rollback.yml'
t ok   $B $c 'gh workflow list'
t ok   $B $c 'gh run list --workflow ci.yml'
# secrets via shell
t DENY $B $c 'cat .env'
t DENY $B $c 'cat .env.example; cat .env'
t DENY $B $c 'node --env-file=.env x.js'
t ok   $B $c 'cp .env.example .env.example.bak'
t ok   $B $c 'cat .env.example'
t ok   $B $c 'grep -r "process.env.API" src/'
t DENY $B $c 'cat ~/.ssh/id_rsa'
t DENY $B $c 'ls secrets/'
t DENY $B $c 'cat credentials/token.json'
t ok   $B $c 'python scripts/generate_keystore.py --help'
t DENY $B $c 'cat ai-keys.txt'
t DENY $B $c 'ls private-files/'
t DENY $B $c 'zcat backups/prod.sql.gz | head'
t DENY $B $c 'ls keys/'
t ok   $B $c 'jq keys package.json'
t ok   $B $c "jq 'keys' package.json"
t ok   $B $c 'node -e "console.log(Object.keys({a:1}))"'
t DENY $B $c 'printenv'
t DENY $B $c 'env | grep KEY'
t ok   $B $c 'env NODE_ENV=test npm test'
t ok   $B $c 'make test'
# file tools
t DENY Read file_path '/repo/.env'
t DENY Read file_path '/repo/.env.production'
t ok   Read file_path '/repo/.env.example'
t ok   Read file_path '/repo/docroot/sites/default/settings.php'
t DENY Edit file_path '/repo/crypto-trading/secrets/binance.json'
t DENY Read file_path '/repo/ai-keys.txt'
t DENY Read file_path '/repo/private-files/contract.pdf'
t DENY Read file_path '/repo/backups/prod-2026.sql.gz'
t DENY Read file_path '/repo/keys/deploy.key'
t ok   Read file_path '/repo/docs/backups.md'
t ok   Read file_path '/repo/src/keys.ts'
t ok   Grep path '/repo/src'
t ok   Read file_path '/repo/src/environment.ts'
# file tools classify the normalized path: ".", ".." and sensitive directories first
t DENY Read file_path '/repo/.env.example/../.env'
t DENY Read file_path '/repo/secrets/.env.example'
t DENY Read file_path '/repo/credentials/.env.sample'
t DENY Read file_path '/repo/docs/../.env'
t DENY Read file_path '/repo/./.env'
t DENY Read file_path '/repo//.env'
t DENY Read file_path '/repo/keys/../keys/x.txt'
t DENY Grep path '/repo/backups'
t ok   Read file_path '/repo/config/.env.dist'
t ok   Read file_path '/repo/.env.example.md'
t ok   Read file_path '/repo/secrets/../src/app.ts'
tj DENY '{"tool_name":"Read","cwd":"/repo","tool_input":{"file_path":"docs/../.env"}}'
tj DENY '{"tool_name":"Read","cwd":"/repo","tool_input":{"file_path":"secrets/.env.example"}}'
tj ok   '{"tool_name":"Read","cwd":"/repo","tool_input":{"file_path":".env.example"}}'
tj ok   '{"tool_name":"Grep","cwd":"/repo","tool_input":{"path":"src"}}'
# input schema: fields the hook cannot read as text fail closed
tj DENY '{"tool_name":"Bash","tool_input":{}}'
tj DENY '{"tool_name":"Bash","tool_input":{"command":{}}}'
tj DENY '{"tool_name":"Bash","tool_input":{"command":""}}'
tj DENY '{"tool_input":{"command":"echo audit"}}'
tj DENY '{"tool_name":7,"tool_input":{"command":"echo audit"}}'
tj DENY '{"tool_name":"Read","tool_input":{}}'
tj DENY '{"tool_name":"Read","tool_input":{"file_path":7}}'
tj DENY '{"tool_name":"NotebookEdit","tool_input":{"notebook_path":["/repo/.env"]}}'
tj DENY '{"tool_name":"Grep","tool_input":{"pattern":"x","path":{}}}'
tj ok   '{"tool_name":"Grep","tool_input":{"pattern":"x"}}'
tj ok   '{"tool_name":"Glob","tool_input":{"pattern":"**/*.ts"}}'
tj ok   '{"tool_name":"NotebookEdit","tool_input":{"notebook_path":"/repo/nb.ipynb"}}'
tj ok   '{"tool_name":"WebFetch","tool_input":{"url":"https://example.com"}}'
# apply_patch (Codex): every path the patch declares is classified; fixtures use fake values
tj DENY '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"command":"*** Begin Patch\n*** Add File: .env\n+FAKE=value\n*** End Patch"}}'
tj DENY '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"command":"*** Begin Patch\n*** Update File: secrets/app.json\n@@\n-a\n+b\n*** End Patch"}}'
tj DENY '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"command":"*** Begin Patch\n*** Delete File: /repo/.env.production\n*** End Patch"}}'
tj DENY '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"command":"*** Begin Patch\n*** Update File: src/app.ts\n*** Move to: .env\n@@\n-a\n+b\n*** End Patch"}}'
tj DENY '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"command":"*** Begin Patch\n*** Update File: src/app.ts\n@@\n-a\n+b\n*** Add File: docs/../.env\n+FAKE=value\n*** End Patch"}}'
tj DENY '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"input":"*** Begin Patch\n*** Add File: .env\n+FAKE=value\n*** End Patch"}}'
tj DENY '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"command":"*** Begin Patch\n@@\n-a\n+b\n*** End Patch"}}'
tj DENY '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"command":{}}}'
tj DENY '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{}}'
tj ok   '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"command":"*** Begin Patch\n*** Update File: src/app.ts\n@@\n-a\n+b\n*** End Patch"}}'
tj ok   '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"command":"*** Begin Patch\n*** Add File: .env.example\n+FAKE=value\n*** End Patch"}}'
tj ok   '{"tool_name":"apply_patch","cwd":"/repo","tool_input":{"input":"*** Begin Patch\n*** Update File: src/app.ts\n@@\n-a\n+b\n*** End Patch"}}'
# symlinks: fixtures are empty files in a temporary directory, never real secrets
d=$(mktemp -d)
: > "$d/.env"
: > "$d/notes.txt"
mkdir -p "$d/secrets/inner" "$d/docs"
ln -s .env "$d/link.txt"
ln -s link.txt "$d/link2.txt"
ln -s secrets "$d/vault"
# docs/up/../x is docs/x lexically but secrets/x for the kernel
ln -s ../secrets/inner "$d/docs/up"
ln -s loop-b "$d/loop-a"
ln -s loop-a "$d/loop-b"
t DENY Read file_path "$d/link.txt"
t DENY Read file_path "$d/link2.txt"
t DENY Read file_path "$d/vault/app.json"
t DENY Write file_path "$d/vault/new/app.json"
t DENY Read file_path "$d/docs/up/../x"
t ok   Read file_path "$d/docs/x"
t DENY Read file_path "$d/loop-a"
t ok   Read file_path "$d/notes.txt"
rm -r "$d"

# malformed input must fail closed
printf 'not json' | "$HOOK" >/dev/null 2>&1
if [ $? -eq 2 ]; then echo 'PASS DENY malformed input'; else echo 'FAIL DENY malformed input'; fails=$((fails + 1)); fi

# missing jq must fail closed. /bin/bash is explicit because the shebang
# (#!/usr/bin/env bash) cannot resolve bash with an empty PATH.
err=$(printf '{}' | PATH=/nonexistent /bin/bash "$HOOK" 2>&1 >/dev/null); rc=$?
if [ $rc -eq 2 ] && [[ $err == *'jq no está instalado'* ]]; then
  echo 'PASS DENY missing jq'
else
  echo "FAIL DENY missing jq (rc=$rc)"; fails=$((fails + 1))
fi

echo "---- failures: $fails"
exit $fails
