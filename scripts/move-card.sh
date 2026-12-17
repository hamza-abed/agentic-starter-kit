#!/usr/bin/env bash
# Déplace la carte d'une issue dans une colonne du kanban (champ Status).
# Ajoute l'issue au projet si elle n'y est pas encore.
# Usage : scripts/move-card.sh <numéro d'issue> "<colonne>"   ex. scripts/move-card.sh 12 "In progress"
set -euo pipefail
cd "$(dirname "$0")/.."

[ $# -eq 2 ] || { echo "Usage : $0 <numéro d'issue> \"<colonne>\"" >&2; exit 1; }
[ -f scripts/project.conf ] || { echo "Lancez d'abord scripts/setup-project.sh" >&2; exit 1; }
# shellcheck source=/dev/null
. scripts/project.conf
ISSUE=$1 STATUS=$2

PROJECT_ID=$(gh project view "$PROJECT_NUMBER" --owner "$PROJECT_OWNER" --format json --jq .id)
read -r FIELD_ID OPTION_ID < <(
  gh project field-list "$PROJECT_NUMBER" --owner "$PROJECT_OWNER" --format json |
    jq -r --arg s "$STATUS" '.fields[] | select(.name == "Status") as $f
      | ($f.options[] | select((.name | ascii_downcase) == ($s | ascii_downcase)) | "\($f.id) \(.id)")'
) || true
if [ -z "${OPTION_ID:-}" ]; then
  echo "Colonne inconnue : $STATUS. Colonnes du projet :" >&2
  gh project field-list "$PROJECT_NUMBER" --owner "$PROJECT_OWNER" --format json |
    jq -r '.fields[] | select(.name == "Status") | .options[].name' >&2
  exit 1
fi

URL=$(gh issue view "$ISSUE" --json url --jq .url)
ITEM_ID=$(gh project item-add "$PROJECT_NUMBER" --owner "$PROJECT_OWNER" --url "$URL" --format json --jq .id)

gh project item-edit --id "$ITEM_ID" --project-id "$PROJECT_ID" \
  --field-id "$FIELD_ID" --single-select-option-id "$OPTION_ID" >/dev/null
echo "#$ISSUE -> $STATUS"
