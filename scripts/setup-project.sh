#!/usr/bin/env bash
# Crée le kanban GitHub Projects du repo courant, le relie au repo et ajoute
# les champs Priorité et Taille. Écrit le numéro du projet dans scripts/project.conf.
#
# Prérequis (une fois) : gh auth refresh -s project
# Usage : scripts/setup-project.sh ["Titre du projet"]
set -euo pipefail
cd "$(dirname "$0")/.."

REPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner)   # ex. mon-org/mon-produit
OWNER=${REPO%%/*}                                                  # même propriétaire que le repo
TITLE=${1:-"${REPO#*/} - Roadmap"}

if [ -f scripts/project.conf ]; then
  echo "scripts/project.conf existe déjà : projet déjà créé ?" >&2
  exit 1
fi

NUM=$(gh project create --owner "$OWNER" --title "$TITLE" --format json --jq .number)
printf 'PROJECT_OWNER=%s\nPROJECT_NUMBER=%s\n' "$OWNER" "$NUM" > scripts/project.conf   # avant tout le reste : pas de doublon si la suite échoue
gh project link "$NUM" --owner "$OWNER" --repo "$REPO"

gh project field-create "$NUM" --owner "$OWNER" --name "Priorité" \
  --data-type SINGLE_SELECT --single-select-options "P0,P1,P2" >/dev/null
gh project field-create "$NUM" --owner "$OWNER" --name "Taille" \
  --data-type SINGLE_SELECT --single-select-options "S,M,L" >/dev/null

cat <<EOF
Projet #$NUM créé et relié à $REPO (numéro enregistré dans scripts/project.conf : committez ce fichier).

À faire à la main dans l'interface GitHub (voir docs/github-projects.md) :
  1. Vue Board ; champ Status : Backlog, Todo, In progress, In review, Done
     (GitHub crée Todo / In Progress / Done : ajoutez Backlog et In review).
  2. Onglet Workflows : Auto-add to project, Item added to project (-> Backlog),
     Pull request linked to issue (-> In review), Item closed (-> Done),
     Pull request merged (-> Done), Item reopened.
  3. Settings du repo : rendre les checks CI obligatoires sur main.
EOF
