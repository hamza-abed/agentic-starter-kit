#!/usr/bin/env bash
# Garde-fou, pas un bac à sable : bloque les commandes dangereuses les plus courantes.
# Reçoit l'appel d'outil en JSON sur stdin. exit 2 = action bloquée (le message part à Claude).
# Tests : tests/guard.test.sh
command -v jq >/dev/null || { echo "jq requis pour le garde-fou" >&2; exit 2; }
cmd=$(jq -r '.tool_input.command // ""')

block() { echo "Bloqué par le hook de sécurité ($1) : $cmd" >&2; exit 2; }

current_branch() { # surchargeable pour les tests
  if [ -n "${GUARD_BRANCH+x}" ]; then echo "$GUARD_BRANCH"; return; fi
  git -C "${CLAUDE_PROJECT_DIR:-.}" branch --show-current 2>/dev/null
}

# On analyse chaque sous-commande séparément (séparateurs ; & | et retours à la ligne).
while IFS= read -r seg; do
  # Suppression récursive de / ~ . .. ou * (mais pas ./dist, .next ou /tmp/build).
  if printf '%s\n' "$seg" | grep -Eq "(^|[ (])rm +(-[a-zA-Z]+ +)*-[a-zA-Z]*[rR][a-zA-Z]* +(-[a-zA-Z]+ +)*[\"']?(/|~/?|\.\.?/?|\*)[\"']?( |$)"; then
    block "suppression récursive large"
  fi

  # Fichiers de secrets (.env, .env.local…), quelle que soit la commande ; .env.example est autorisé.
  clean=$(printf '%s\n' "$seg" | sed -E 's/\.env\.(example|sample|template|dist)//g')
  if printf '%s\n' "$clean" | grep -Eq "(^|[ /\"'=<>])\.env(\.[A-Za-z0-9_-]+)?([\"' ]|$)"; then
    block "fichier de secrets"
  fi

  # git push (y compris git -C <dir> push)
  if printf '%s\n' "$seg" | grep -Eq '(^|[ (])git( +-[Cc] +[^ ]+)* +push( |$)'; then
    args=$(printf '%s\n' "$seg" | sed -E 's/.*git( +-[Cc] +[^ ]+)* +push//')
    if printf '%s\n' " $args" | grep -Eq ' (--force[^ ]*|-[a-zA-Z]*f[a-zA-Z]*)( |$)| ["'"'"']?\+'; then
      block "push forcé"
    fi
    if printf '%s\n' "$args" | grep -Eq "[ :/\"']main[\"']?( |$)"; then
      block "push sur main"
    fi
    # Sans branche explicite (ou avec HEAD), git pousse la branche courante.
    positionals=$(printf '%s\n' "$args" | tr ' ' '\n' | grep -Ev '^(-.*)?$' | tr -d "\"'")
    if [ "$(printf '%s\n' "$positionals" | grep -c .)" -le 1 ] || printf '%s\n' "$positionals" | grep -qx 'HEAD'; then
      [ "$(current_branch)" = "main" ] && block "push de la branche courante, qui est main"
    fi
  fi
done < <(printf '%s\n' "$cmd" | tr ';&|' '\n\n\n')

exit 0
