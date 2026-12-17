# Agentic Starter Kit pour Claude Code

Une équipe d'agents qui tient dans un dossier : 4 agents Claude Code, des garde-fous,
un kanban GitHub Projects qui bouge tout seul et une CI. Pas d'orchestrateur maison,
pas de framework multi-agents.

La méthode complète est expliquée dans l'article
[« Mon équipe d'agents tient dans un dossier »](https://www.logickey.fr/blog/developpement-agentique-claude-code/).

*English version: [README.en.md](README.en.md)*

## Contenu

```
CLAUDE.md                        mémoire du projet (à remplir)
.claude/
  agents/                        brainstormer, developer, tester, reviewer
  skills/                        methode-tests, revue-pr (préchargés par tester et reviewer)
  settings.json                  permissions deny + hook PreToolUse
  hooks/guard.sh                 garde-fou : push sur main, push forcé, rm -rf large, lecture de .env
.github/
  workflows/ci.yml               CI : test du garde-fou + jobs à décommenter selon la stack
  pull_request_template.md       « Closes # » + checklist
  ISSUE_TEMPLATE/ticket.md       ticket court avec critères d'acceptation
scripts/
  setup-project.sh               crée le kanban GitHub Projects + champs Priorité / Taille
  new-ticket.sh                  crée une issue et l'ajoute au kanban
  move-card.sh                   déplace une carte (ex. In progress)
tests/guard.test.sh              vérifie ce que le garde-fou bloque et laisse passer
docs/github-projects.md          colonnes, workflows intégrés, protection de main
```

## Démarrer

1. **Créer votre repo** depuis ce template (bouton « Use this template »), ou copier les fichiers dans un repo existant.
2. **Prérequis** : [Claude Code](https://code.claude.com), [GitHub CLI](https://cli.github.com) et `jq`.
   Remplacez `README.md`, `README.en.md` et `LICENSE` par les vôtres.
3. **Remplir `CLAUDE.md`** : idée, stack, commandes, règles. Le plus simple : ouvrez Claude Code et décrivez-lui votre projet.
4. **Créer le kanban** :
   ```bash
   gh auth login                 # si ce n'est pas déjà fait
   gh auth refresh -s project
   scripts/setup-project.sh
   git add scripts/project.conf && git commit -m "chore: kanban"
   ```
   `scripts/project.conf` contient le numéro du projet : committez-le pour que l'équipe et les agents l'utilisent.
   Puis suivez [docs/github-projects.md](docs/github-projects.md) pour les colonnes et les workflows.
5. **Adapter la CI** : décommentez les jobs de votre stack dans `.github/workflows/ci.yml`.
   Ouvrez une première PR pour que les checks tournent une fois, puis rendez-les obligatoires sur `main`.
6. **Vérifier l'installation** : `tests/guard.test.sh`, puis lancez `claude` dans le dossier,
   acceptez de faire confiance au projet et vérifiez avec `/agents` et `/hooks` que les 4 agents et le hook sont chargés.

## La boucle

1. Mode plan dans Claude Code, puis l'agent **brainstormer** découpe le plan en tickets (`scripts/new-ticket.sh`).
2. Vous priorisez : Backlog → Todo.
3. Un ticket se lance en une phrase :
   > Prends l'issue #12 : agent developer pour l'implémentation, puis agent tester. Si tout est vert, pousse et ouvre la PR, puis lance l'agent reviewer dessus.
4. La CI vérifie, le reviewer commente, vous relisez et mergez. Le kanban suit tout seul.

## À savoir

- `guard.sh` est un **garde-fou, pas un bac à sable** : il arrête les erreurs courantes. La sécurité réelle vient
  de l'empilement avec les permissions, la protection de `main` et la CI.
  Il est volontairement strict : toute commande qui mentionne un `.env` est bloquée (même `echo .env >> .gitignore`),
  sauf `.env.example` et `cp .env.example .env`. `--force-with-lease` est autorisé, sauf vers `main`.
  `.env.example` se lit avec `cat` : la règle `Read(**/.env.*)` le refuse à l'outil Read.
- Les consignes des agents (« tu n'écris pas de code », « tu ne merges jamais ») restent des consignes :
  les contraintes dures sont les hooks, les permissions et la protection de branche.
- `skills:` dans le frontmatter d'un agent précharge le skill dans son contexte. Sans ce champ,
  le sous-agent doit le découvrir lui-même (via l'outil Skill), ce qui n'est pas garanti.
- Un sous-agent ne peut pas vous poser de questions en cours de route : le brainstormer liste ses questions
  et s'arrête. Pour dialoguer avec lui directement, lancez-le en agent principal : `claude --agent brainstormer`.
- `model: opus` / `sonnet` : adaptez selon votre abonnement et vos coûts.

---

Proposé par [Logickey](https://www.logickey.fr) · Hamza ABED, Forward Deployed Engineer.
Besoin de ce cadre installé dans votre produit ? [Voir l'offre FDE](https://www.logickey.fr/forward-deployed-engineer/).
