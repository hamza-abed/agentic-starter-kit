#!/usr/bin/env bash
# Crée une issue et l'ajoute au kanban du projet.
# Usage : scripts/new-ticket.sh "Titre" "Corps (contexte + critères d'acceptation)" [label]
set -euo pipefail
cd "$(dirname "$0")/.."

[ $# -ge 2 ] || { echo "Usage : $0 \"Titre\" \"Corps\" [label]" >&2; exit 1; }
[ -f scripts/project.conf ] || { echo "Lancez d'abord scripts/setup-project.sh" >&2; exit 1; }
# shellcheck source=/dev/null
. scripts/project.conf

args=(--title "$1" --body "$2")
[ $# -ge 3 ] && args+=(--label "$3")

url=$(gh issue create "${args[@]}")
gh project item-add "$PROJECT_NUMBER" --owner "$PROJECT_OWNER" --url "$url" >/dev/null
echo "$url"
