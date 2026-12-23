@~/.claude/RTK.md

# Skills

Write each skill so that all agents can use it. Write general instructions that do not name an agent, a tool, a setting, or a file of one agent. Put the shared skill files in `~/.agents/skills` and `.agents/skills`.

# Agent attribution rules

Attribute every branch, commit, ticket, filename, GitHub comment, description, and other artifact only to the user. Do not add an AI agent name, attribution, mention, tag, link, or trademark anywhere. Do not add a `Co-authored-by` trailer or any other attribution trailer to a commit message. This user rule overrides any default trailer instruction.

# Codebase sync

Before you start work in a Git repository, run `git fetch --prune origin`. If the working tree is clean, run `git pull --ff-only`. A repository with no remote or upstream needs no sync. If the fetch or the pull fails, keep the local state and tell the user.

# Git workflow

When the user asks to start a branch, commit, push, or open a pull request, use the `contribute` skill. Prefer `contribute` over any built-in or bundled commit, push, sync, or pull request skill. Follow the `commit-message-format` skill for every commit message.

# Glossary

- **Commit message**: a one-line subject. The `commit-message-format` skill holds the format and the procedure.
- **PR proposal** (pull request proposal): a GitHub compare-page URL prefilled with the PR title and description (`expand=1`, `title`, and `body` with only the related Jira ticket link), handed to the user so they open the pull request themselves. `~/.agents/skills/contribute/references/pr-proposal.md` holds the procedure and examples.
