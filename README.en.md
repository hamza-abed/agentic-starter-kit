# Agentic Starter Kit for Claude Code

An agent team that fits in a folder: 4 Claude Code agents, guardrails, a GitHub Projects
kanban that moves on its own and a CI pipeline. No custom orchestrator, no multi-agent framework.

The full method is explained in the article
["My agent team fits in a folder"](https://www.logickey.fr/en/blog/agentic-development-claude-code/).

> The agent prompts, skills and templates are written in French. Claude understands them as they are;
> translate them if your team prefers English.

## What's inside

```
CLAUDE.md                        project memory (to fill in)
.claude/
  agents/                        brainstormer, developer, tester, reviewer
  skills/                        methode-tests, revue-pr (preloaded by tester and reviewer)
  settings.json                  deny permissions + PreToolUse hook
  hooks/guard.sh                 guardrail: push to main, force push, broad rm -rf, reading .env
.github/
  workflows/ci.yml               CI: guardrail test + jobs to uncomment for your stack
  pull_request_template.md       "Closes #" + checklist
  ISSUE_TEMPLATE/ticket.md       small ticket with acceptance criteria
scripts/
  setup-project.sh               creates the GitHub Projects kanban + Priority / Size fields
  new-ticket.sh                  creates an issue and adds it to the kanban
  move-card.sh                   moves a card (e.g. In progress)
tests/guard.test.sh              checks what the guardrail blocks and lets through
docs/github-projects.md          columns, built-in workflows, protecting main
```

## Getting started

1. **Create your repo** from this template ("Use this template" button), or copy the files into an existing repo.
2. **Requirements**: [Claude Code](https://code.claude.com), [GitHub CLI](https://cli.github.com) and `jq`.
   Replace `README.md`, `README.en.md` and `LICENSE` with your own.
3. **Fill in `CLAUDE.md`**: idea, stack, commands, rules. Easiest way: open Claude Code and describe your project.
4. **Create the kanban**:
   ```bash
   gh auth login                 # if not done already
   gh auth refresh -s project
   scripts/setup-project.sh
   git add scripts/project.conf && git commit -m "chore: kanban"
   ```
   `scripts/project.conf` holds the project number: commit it so your team and the agents use it.
   Then follow [docs/github-projects.md](docs/github-projects.md) for the columns and workflows.
5. **Adapt the CI**: uncomment the jobs for your stack in `.github/workflows/ci.yml`.
   Open a first PR so the checks run once, then make them required on `main`.
6. **Check the setup**: `tests/guard.test.sh`, then run `claude` in the folder,
   accept the trust prompt and check with `/agents` and `/hooks` that the 4 agents and the hook are loaded.

## The loop

1. Plan mode in Claude Code, then the **brainstormer** agent splits the plan into tickets (`scripts/new-ticket.sh`).
2. You prioritize: Backlog → Todo.
3. A ticket starts with one sentence:
   > Take issue #12: developer agent for the implementation, then tester agent. If everything is green, push and open the PR, then run the reviewer agent on it.
4. The CI checks, the reviewer comments, you review and merge. The kanban follows on its own.

## Good to know

- `guard.sh` is a **guardrail, not a sandbox**: it stops common mistakes. Real safety comes from layering it
  with permissions, `main` branch protection and the CI pipeline.
  It's strict on purpose: any command mentioning a `.env` file is blocked (even `echo .env >> .gitignore`),
  except `.env.example` and `cp .env.example .env`. `--force-with-lease` is allowed, except to `main`.
  Read `.env.example` with `cat`: the `Read(**/.env.*)` rule denies it to the Read tool.
- Agent instructions ("you don't write code", "you never merge") remain instructions: the hard constraints
  are hooks, permissions and branch protection.
- `skills:` in an agent's frontmatter preloads the skill into its context. Without it, the subagent
  has to discover it on its own (through the Skill tool), which isn't guaranteed.
- A subagent can't ask you questions mid-task: the brainstormer lists its questions and stops.
  To talk with it directly, run it as the main agent: `claude --agent brainstormer`.
- `model: opus` / `sonnet`: adjust to your plan and costs.

---

By [Logickey](https://www.logickey.fr) · Hamza ABED, Forward Deployed Engineer.
Want this setup in your product? [See the FDE offer](https://www.logickey.fr/en/forward-deployed-engineer/).
