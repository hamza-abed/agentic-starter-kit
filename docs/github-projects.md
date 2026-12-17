# Configurer le kanban GitHub Projects

`scripts/setup-project.sh` crée le projet, le relie au repo et ajoute les champs
Priorité (P0-P2) et Taille (S/M/L). Le reste se règle dans l'interface GitHub.

## 1. Colonnes (champ Status, vue Board)

GitHub crée par défaut Todo, In Progress et Done : ajoutez Backlog et In review.
`scripts/move-card.sh` ignore les majuscules (« In progress » trouve « In Progress »).

| Colonne | Définition | Qui déplace la carte |
|---|---|---|
| Backlog | Idée validée, pas encore planifiée | auto (Item added to project) |
| Todo | Prochaines à faire | un humain, à la priorisation |
| In progress | Une branche est ouverte | l'agent developer (`scripts/move-card.sh <n> "In progress"`) ou un humain |
| In review | La PR est ouverte et attend la revue | auto (Pull request linked to issue) |
| Done | Mergé (et déployé par la CI) | auto (Item closed) |

## 2. Workflows intégrés (onglet Workflows du projet)

| Workflow | Réglage | Effet |
|---|---|---|
| Auto-add to project | filtre `is:issue` | les nouvelles issues du repo arrivent dans le tableau |
| Auto-add sub-issues to project | activé | les sous-issues suivent |
| Item added to project | Status → Backlog | chaque carte démarre en Backlog |
| Pull request linked to issue | Status → **In review** (défaut : In progress) | une PR « Closes #N » fait passer le ticket en revue |
| Item closed | Status → Done | au merge, « Closes #N » ferme l'issue, qui passe en Done |
| Pull request merged | Status → Done | les PR présentes dans le projet passent en Done |
| Item reopened | Status → Todo | une issue rouverte revient dans le circuit |

Limites à connaître :
- GitHub Free autorise un seul workflow Auto-add, qui ne rattrape pas les issues existantes ;
  `scripts/new-ticket.sh` ajoute de toute façon chaque issue au projet.
- « Pull request linked to issue » se déclenche aussi pour une PR en brouillon.
- Une issue fermée comme « not planned » part aussi en Done.

## 3. Protection de main

Settings du repo → Rules (ruleset) ou Branches → exiger une PR et les checks CI
(au minimum « Garde-fou des agents ») avant merge. Un check n'apparaît dans la liste
qu'après avoir tourné une fois : ouvrez une première PR avant de configurer la règle. Sur un repo privé, il faut
GitHub Pro, Team ou Enterprise. Attention : un admin peut contourner la règle
si le ruleset ne l'interdit pas.
