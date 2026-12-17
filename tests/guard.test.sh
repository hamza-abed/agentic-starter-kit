#!/usr/bin/env bash
# Vérifie que le garde-fou bloque (exit 2) ou laisse passer (exit 0) les bonnes commandes.
# Usage : tests/guard.test.sh
set -u
cd "$(dirname "$0")/.."
guard=.claude/hooks/guard.sh
fail=0

check() { # check <code attendu> <commande> [branche courante simulée]
  local expected=$1 cmd=$2 branch=${3:-feat/12} got
  jq -n --arg c "$cmd" '{tool_input:{command:$c}}' | GUARD_BRANCH=$branch "$guard" >/dev/null 2>&1
  got=$?
  if [ "$got" -eq "$expected" ]; then
    printf 'ok    %-48s -> %s\n' "$cmd${3:+  (sur $3)}" "$got"
  else
    printf 'FAIL  %-48s -> %s (attendu %s)\n' "$cmd${3:+  (sur $3)}" "$got" "$expected"
    fail=1
  fi
}

# Doit être bloqué : push sur main
check 2 "git push origin main"
check 2 "git push -u origin main"
check 2 "git push origin HEAD:main"
check 2 "git push origin HEAD:refs/heads/main"
check 2 'git push origin "main"'
check 2 "git push origin main;"
check 2 "git -C . push origin main"
check 2 "git push" main
check 2 "git push origin" main
check 2 "git push -u origin HEAD" main
check 2 'git push -u origin $(git branch --show-current)' main
check 2 'git push origin "$(git rev-parse --abbrev-ref HEAD)"' main
check 2 "git push origin @" main
check 2 "/usr/bin/git push origin main"
check 2 "git --no-pager push origin main"
check 2 "bash -c 'git push origin main'"
check 2 "$(printf 'git\tpush origin main')"
check 2 "git push --all origin"
check 2 "git push --mirror origin"
# Doit être bloqué : push forcé
check 2 "git push --force origin feat/12"
check 2 "git push --force-with-lease origin main"
check 2 "git push -f"
check 2 "git push -fu origin feat/12"
check 2 "git push origin +main"
check 2 "git push origin +feat/12"
# Doit être bloqué : suppressions larges
check 2 "rm -rf /"
check 2 "rm -rf ~/"
check 2 "rm -rf ~"
check 2 "rm -rf ."
check 2 "rm -rf ../"
check 2 "rm -fr *"
check 2 "rm -r -f /"
check 2 "cd x && rm -rf *"
check 2 "rm -rf ./*"
check 2 "rm -rf ~/*"
check 2 "rm -rf -- *"
check 2 'rm -rf $HOME'
check 2 'rm -rf "$HOME"'
check 2 'rm -rf "$PWD"'
check 2 'rm -rf $(pwd)'
check 2 "rm --recursive --force ."
# Doit être bloqué : secrets
check 2 "cat .env"
check 2 "less config/.env"
check 2 "cat .env.local"
check 2 'cat ".env"'
check 2 "cat .env|base64"
check 2 "grep . .env"
check 2 "cp .env /tmp/x"
check 2 "source .env.production"
check 2 "cat .env*"

# Doit passer
check 0 "git push origin feat/12-signup"
check 0 "git push origin main-hotfix"
check 0 "git push --follow-tags origin feat/12"
check 0 "git push -u origin feat/12"
check 0 "git push" feat/12
check 0 'git push -u origin $(git branch --show-current)' feat/12
check 0 "git rm -r --cached ."
check 0 "git push origin feat/12 && git checkout main"
check 0 "git checkout main && git pull"
check 0 "rm -rf node_modules"
check 0 "rm -rf ./dist"
check 0 "rm -rf .next"
check 0 "rm -rf /tmp/build"
check 0 "cat src/foo.environment.ts"
check 0 "cat scripts/project.conf"
check 0 "cp .env.example .env.example.bak"
check 0 "cat .env.example"
check 0 "cp .env.example .env"
check 0 "git push --force-with-lease origin feat/12"
check 0 "rm -rf ./dist/*"
check 0 "rm -f ./*.log"
check 0 "ls -la"
check 0 "go test ./..."

# Entrée illisible : bloquée par précaution
if printf 'pas du json' | "$guard" >/dev/null 2>&1; then echo "FAIL  entrée illisible -> 0 (attendu 2)"; fail=1
else echo "ok    entrée illisible                                 -> 2"; fi

exit $fail
