#!/usr/bin/env bash
# Garde-fou, pas un bac à sable : bloque les commandes dangereuses les plus courantes.
# Reçoit l'appel d'outil en JSON sur stdin. exit 2 = action bloquée (le message part à Claude).
# Tests : tests/guard.test.sh
command -v jq >/dev/null || { echo "jq requis pour le garde-fou" >&2; exit 2; }
cmd=$(jq -r '.tool_input.command // ""')

patterns=(
  'rm -[a-zA-Z]*[rR][a-zA-Z]* +(/|~|\.|\*)'    # suppression récursive large
  'git push.*(--force|-f( |$)| \+)'            # push forcé (y compris +refspec)
  'git push.*[ :]main( |$)'                    # push direct sur main
  '(cat|less|head|tail|source) .*\.env( |$)'   # lecture des secrets
)
for p in "${patterns[@]}"; do
  if printf '%s\n' "$cmd" | grep -Eq "$p"; then
    echo "Bloqué par le hook de sécurité : $cmd" >&2
    exit 2
  fi
done
exit 0
