# <Nom du produit>

> Mémoire du projet : lue par Claude Code à chaque session et par chaque agent.
> Remplacez tout ce qui est entre <chevrons>, supprimez ce qui ne s'applique pas.

## Idée
<Le problème résolu, pour qui, la proposition de valeur en 3 lignes.>

## Stack
- API : <ex. Go, PostgreSQL>
- Front : <ex. Angular, TypeScript>
- Hébergement : <...>

## Architecture
<Les grands blocs, où vit quoi dans le repo, les choix structurants et pourquoi.>

## Commandes
- Installer : `<make setup>`
- Tests : `<make test>`
- Lint : `<make lint>`
- Lancer en local : `<make dev>`

## Règles de travail
- Une branche et une PR par ticket, avec « Closes #N » dans la description.
  Un lot cohérent de petits tickets peut partager une PR (« Closes #12, Closes #13 »).
- Ordre : developer (commit local) → tester (verdict) → push + PR → reviewer.
- Jamais de push direct sur main. Jamais de merge par un agent.
- Pas de nouvelle dépendance sans justification dans la PR.
- Le code et ses tests arrivent ensemble.
- Ne jamais lire ni afficher de secrets (`.env`, `secrets/`).

## Agents (`.claude/agents/`)
- brainstormer : specs et découpage en issues GitHub
- developer : implémentation, un ticket à la fois
- tester : tests avant tout push
- reviewer : revue de chaque PR

## Kanban (GitHub Projects)
- Backlog : idée validée, pas encore planifiée
- Todo : prochaines à faire (priorisées par un humain)
- In progress : une branche est ouverte
- In review : la PR est ouverte et attend la revue
- Done : mergé (et déployé par la CI)
