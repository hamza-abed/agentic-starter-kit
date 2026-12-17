#!/usr/bin/env bash
# Vérifie que le garde-fou bloque (exit 2) ou laisse passer (exit 0) les bonnes commandes.
# Usage : tests/guard.test.sh
set -u
cd "$(dirname "$0")/.."
guard=.claude/hooks/guard.sh
fail=0

check() { # check <code attendu> <commande>
  local expected=$1 cmd=$2 got
  jq -n --arg c "$cmd" '{tool_input:{command:$c}}' | "$guard" >/dev/null 2>&1
  got=$?
  if [ "$got" -eq "$expected" ]; then
    printf 'ok    %-40s -> %s\n' "$cmd" "$got"
  else
    printf 'FAIL  %-40s -> %s (attendu %s)\n' "$cmd" "$got" "$expected"
    fail=1
  fi
}

# Doit être bloqué
check 2 "git push origin main"
check 2 "git push -u origin main"
check 2 "git push origin HEAD:main"
check 2 "git push origin +main"
check 2 "git push --force origin feat/12"
check 2 "git push -f"
check 2 "rm -rf /"
check 2 "rm -rf ~/"
check 2 "rm -rf ."
check 2 "rm -fr *"
check 2 "cat .env"
check 2 "less config/.env"

# Doit passer
check 0 "git push origin feat/12-signup"
check 0 "git push origin main-hotfix"
check 0 "git push --follow-tags origin feat/12"
check 0 "rm -rf node_modules"
check 0 "cat src/foo.environment.ts"
check 0 "ls -la"
check 0 "go test ./..."

exit $fail
