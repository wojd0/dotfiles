# Task state folder

The `work-on-task` and `implementation-loop` skills share one **state folder** for each task. `work-on-task` writes the handoff files. `implementation-loop` reads them and adds the loop files. Git does not track this folder.

## Find the state folder

1. Set the root folder to `<git-common-dir>/work-loop`. Get `<git-common-dir>` with `git rev-parse --path-format=absolute --git-common-dir`. All worktrees of a repository share this folder, and a change of branch does not change it.
2. Set the task id to the Jira ticket key. If the task has no ticket key, use a kebab-case slug of three to five words from the task.
3. Read only the `task.md` of each folder in the root folder. A folder is the state folder of the current task only if its `task.md` gives the same ticket key, or the same task description when no ticket key exists. The folder name alone does not identify the task.
4. Ignore each other folder. Do not read its other files, and do not tell the user about it.
5. If no state folder of the current task exists, set the state folder to `<root folder>/<task id>`. If that folder exists for a different task, add `-2`, `-3`, or a higher number to the folder name.

## Handoff files

| File | Content |
|---|---|
| `task.md` | The ticket key or `none`, the ticket summary, and the task input in the user's words. |
| `spec.md` | The spec brief of the `spec-researcher` sub-agent. |
| `plan.md` | The implementation plan and its acceptance criteria. |

## Loop files

`implementation-loop` adds `matrix.md`, `ledger.md`, `problems.tsv`, `rounds/<n>/`, and `advice/<n>.md`. The loop sub-agents define the content of these files.
