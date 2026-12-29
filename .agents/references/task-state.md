# Task state folder

`make-spec`, `refresh-spec`, and `implementation-loop` share one local state folder per task. Git does not track it.

## Find the state folder

1. Get the shared root with `git rev-parse --path-format=absolute --git-common-dir` and append `/work-loop`. All worktrees share this root.
2. For Jira, resolve the supplied key or link to its site, issue ID, and current key when available. For a local ticket, use its key from the source file within that repository. Use the original description for unkeyed tasks.
3. For an explicit path, verify the task in its `task.md`. Otherwise, read only `task.md` in each candidate folder. Prefer the same site and issue ID. Use current or previous keys for lookup when IDs are missing. Never match different known sites or IDs. For older handoffs, verify a suspected move against the original ticket before linking identities. Match local tickets by key and repository. For unkeyed tasks, match the original description.
4. If matches conflict or identity is uncertain, resolve the ambiguity before writing. Ignore unrelated folders. Do not read their other files or report them.
5. Keep the matched folder across moves. Only `make-spec` or an explicit session plan can start a new handoff. For a new folder, use the ticket key, including a local key. Use a three-to-five-word kebab-case slug only for unkeyed tasks. For a collision, append `-2`, `-3`, or a higher number.

## Handoff files

| File | Content |
|---|---|
| `task.md` | Original request, summary, source limits, and clarifications in the user's words. Include the current ticket key and previous keys. For Jira, add the site and issue ID when available. Use `none` only for unkeyed tasks. |
| `spec.md` | Goal, scope, current behavior, requirements, acceptance criteria, decisions, checks, open questions, evidence, further reading, and material gaps. |
| `sources.json` | The research inventory, decisions, and verification records in `~/.agents/references/spec-sources.md`. |
| `research-index.md` | The human-readable research report generated from the inventory. See `~/.agents/references/spec-handoff.md`. |

`make-spec` creates the handoff. `refresh-spec` reviews and updates it, including older handoffs without a complete inventory or index.

## Loop files

A plan is optional. Use an existing `plan.md` only when the user selects it for this run.

`implementation-loop` adds `matrix.md`, `ledger.md`, `problems.tsv`, `rounds/<n>/`, and `advice/<n>.md`. The loop sub-agents define the content of these files.
