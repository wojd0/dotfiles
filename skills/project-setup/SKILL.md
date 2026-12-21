---
name: project-setup
description: >-
  Initialize or audit agent configuration in a repository: AGENTS.md tree,
  README quick start, project skills, and repository hygiene. Use when you
  create a repository or prepare a current repository for agents.
---
# Project setup

## Execution context

Check if this session already holds work unrelated to repository setup.

- If the session holds unrelated work, spawn one fresh general-purpose sub-agent. Give it the repository path, any user preferences from the request, and this skill file path. Tell it to run the steps below and return its open questions or its final report. If it returns open questions, ask the user and send the answers back to that sub-agent. If sub-agents are not available, run the steps directly and tell the user.
- If the session starts with this setup task, run the steps directly.

## Steps

1. Read the `writing-for-agents` skill before you create or edit any instruction file or skill.
2. Audit the repository before you write files:
   1. Inspect build files, package scripts, linters, CI workflows, and `.gitignore`.
   2. List all instruction files (`AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`, `.cursor/rules/`), skill folders (`.agents/skills/`, `skills-lock.json`), and `README.md`.
   3. Determine if the repository is personal or shared with other contributors.
   4. List each gap as present, absent, stale, or duplicate. Ask the user only about open decisions (personal or shared scope, or legacy file migration).
   5. If you run as a sub-agent with open decisions, stop and return the gap list and questions to the parent.
   Done when every gap has a decision.
3. Write or prune the root `AGENTS.md`:
   1. Record only non-discoverable facts: non-default toolchains, verification gate commands, shared invariants, strict domain terms, settled decisions, traps, and untested areas.
   2. Add context pointers with clear triggers to `README.md`, project skills, and dependency docs that change often (for example `node_modules/<pkg>/docs/`).
   3. Leave file trees, summaries, and one-file config lookups to the repository itself.
   4. In a personal repository, omit rules that global user instructions already enforce. In a shared repository, include the repository workflow rules (commit format, lint policy, prose style, attribution).
   5. Consolidate any legacy instruction file into `AGENTS.md` as the single source of truth. Add a root `CLAUDE.md` with only `@AGENTS.md`. If the repository already uses symlinks, keep the `CLAUDE.md -> AGENTS.md` symlink.
   Done when every line in root `AGENTS.md` is non-discoverable and no duplicate root instruction file remains.
4. Build a nested `AGENTS.md` tree where module boundaries earn one:
   1. If the repository is small and flat, keep only the root `AGENTS.md` and go to step 5.
   2. If a subproject, layer, or module has its own invariants, decisions, domain terms, or traps, add an `AGENTS.md` inside that directory. Keep depth to two levels, and use a third level only for large modules with real traps.
   3. Put a directory table (path and one-line scope) in each parent `AGENTS.md` to link down to its child `AGENTS.md` files.
   4. Put a `## Related` section in each child `AGENTS.md` to link up to its parent, the root, and sibling dependencies.
   5. Add these five maintenance rules to the root `AGENTS.md`:
      - Before you edit code in a directory, read its `AGENTS.md` and every parent `AGENTS.md` up to the root.
      - If your change makes a statement in an `AGENTS.md` wrong, fix it in the same change.
      - Put each new non-obvious discovery in the deepest applicable `AGENTS.md`.
      - When you add a major boundary directory with its own rules, add its `AGENTS.md` and link it in the parent table.
      - Keep each fact in one file only.
   6. Keep each nested file on local rules, traps, local verification commands, and `## Related` links. Omit plain file lists unless file names mislead.
   7. In each nested directory with an `AGENTS.md`, add a sibling `CLAUDE.md` with only `@AGENTS.md`. If the repository already uses symlinks, match its symlink convention.
   Done when every nested `AGENTS.md` appears in its parent table, links to its parent, repeats zero parent rules, and holds at least one non-discoverable fact.
5. Align `README.md`:
   1. Keep `README.md` as a user quick start: summary, short how-it-works, setup, run, and key commands.
   2. Put agent invariants, domain terms, decisions, and operational notes in `AGENTS.md` (root or nested), or omit them if unneeded.
   Done when `README.md` commands match the repository scripts and no prose duplicates `AGENTS.md`.
6. Configure project skills:
   1. Use the `find-skills` skill to find trusted skills that match the active stack of the repository.
   2. Install each skill at project scope under `.agents/skills/` with `skills-lock.json` and tracked compatibility links. Install external skills one command at a time if a shell loop fails.
   3. Look for repeatable multi-step workflows (for example locale sync or environment setup). Propose a custom skill in `.agents/skills/<name>/SKILL.md` for each one instead of prose in `AGENTS.md`.
   Done when every installed skill exists in `.agents/skills/<name>/SKILL.md`, matches an actual dependency, and has valid compatibility links.
7. Verify repository hygiene and links:
   1. Run the repository linters and formatters. If they fail on `.agents/`, compatibility link folders, or added Markdown files, add ignore rules.
   2. Verify that `.gitignore` excludes secret files (`.env`, `.secrets`, local SDK paths, crash logs). If the project needs environment variables, track an `.example` template.
   3. Verify that every relative Markdown link and symlink in all `AGENTS.md` files resolves to a real path.
   4. Run the repository verification gate command and confirm exit code `0`. Report any absent CI check or commit hook, and change CI only if the user asks.
   Done when all links resolve, the verification gate passes, and the report lists changed files, check results, and proposals.
