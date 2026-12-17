#!/usr/bin/env bash
# Garde-fou, pas un bac à sable : bloque les commandes dangereuses les plus courantes.
# Reçoit l'appel d'outil en JSON sur stdin. exit 2 = action bloquée (le message part à Claude).
# Tests : tests/guard.test.sh
command -v jq >/dev/null || { echo "jq requis pour le garde-fou" >&2; exit 2; }
input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""' 2>/dev/null) \
  || { echo "Garde-fou : entrée illisible, commande bloquée par précaution" >&2; exit 2; }
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)

block() { echo "Bloqué par le hook de sécurité ($1) : $cmd" >&2; exit 2; }

current_branch() { # branche du dossier où tourne la commande ; surchargeable pour les tests
  if [ -n "${GUARD_BRANCH+x}" ]; then echo "$GUARD_BRANCH"; return; fi
  git -C "${cwd:-${CLAUDE_PROJECT_DIR:-.}}" branch --show-current 2>/dev/null
}

has() { printf '%s\n' "$1" | grep -Eq -- "$2"; }
Q="[\"'\`]"                                   # guillemets possibles autour d'un mot
GIT="(^|[[:space:](/\"'\`])git( +(-[Cc] +[^ ]+|--[a-z-]+(=[^ ]+)?))* +push( |$)"

# On analyse chaque sous-commande séparément (séparateurs ; & | et retours à la ligne).
while IFS= read -r seg; do
  # Suppression récursive de / ~ . .. * ./* ~/* $HOME ou $PWD (mais pas ./dist, .next, /tmp/build ni git rm).
  if has "$seg" "(^|[[:space:](/\"'\`])rm( |$)" && ! has "$seg" "git +rm( |$)" \
     && has "$seg" " (-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)( |$)" \
     && has "$seg" " $Q?(/|~/?|~/\*|\.\.?/?|\.\.?/\*|\*|\\\$HOME/?|\\\$\{HOME\}/?|\\\$HOME/\*|\\\$PWD/?|\\\$\{PWD\}/?|\\\$\(pwd\)/?)$Q?( |$)"; then
    block "suppression récursive large"
  fi

  # Fichiers de secrets (.env, .env.local, .env*…), quelle que soit la commande.
  # Autorisés : .env.example (et sample/template/dist), et « cp .env.example .env ».
  if ! has "$seg" "^ *cp( +-[a-zA-Z]+)* +\.env\.(example|sample|template|dist) +\.env *$"; then
    clean=$(printf '%s\n' "$seg" | sed -E 's/\.env\.(example|sample|template|dist)//g')
    if has "$clean" "(^|[ /\"'=<>])\.env(\.[A-Za-z0-9_-]+)?\*?([\"' ]|$)"; then
      block "fichier de secrets"
    fi
  fi

  # git push (y compris /usr/bin/git, git -C <dir>, git --no-pager, bash -c '…')
  if has "$seg" "$GIT"; then
    args=$(printf '%s\n' "$seg" | sed -E 's/.*git( +(-[Cc] +[^ ]+|--[a-z-]+(=[^ ]+)?))* +push//')
    has " $args" " (--force|--force=[^ ]*|-[a-zA-Z]*f[a-zA-Z]*)( |$)| $Q?\+" && block "push forcé"
    has " $args" " (--all|--mirror)( |$)" && block "push de toutes les branches"
    has "$args" "[ :/\"']main$Q?( |$)" && block "push sur main"
    # Sans branche explicite, avec HEAD / @ ou une branche calculée ($(git branch --show-current)…),
    # git pousse la branche courante : on vérifie qu'elle n'est pas main.
    positionals=$(printf '%s\n' "$args" | tr ' ' '\n' | grep -Ev '^(-.*)?$' | tr -d "\"'\`")
    if [ "$(printf '%s\n' "$positionals" | grep -c .)" -le 1 ] || printf '%s\n' "$positionals" | grep -qxE 'HEAD|@|.*\$.*'; then
      [ "$(current_branch)" = "main" ] && block "push de la branche courante, qui est main"
    fi
  fi
done < <(printf '%s\n' "$cmd" | tr '\t' ' ' | tr ';&|' '\n\n\n')

exit 0
