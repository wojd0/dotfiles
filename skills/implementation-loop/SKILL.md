---
name: implementation-loop
description: Implement a planned task in a loop of implementer and code triage sub-agents until the triage finds no problem, with stall escalation to an advisor and the user. It reads the plan that the work-on-task skill wrote.
disable-model-invocation: true
argument-hint: "[light|extra|heavy] <task, ticket key, or Jira link>"
---

# Implement a task in a triage loop

Implement a planned task through a loop. Each **round** has one implementer sub-agent and one triage sub-agent. The loop ends when a triage finds no confirmed problem and each check passes. The plan and the spec come from the task state folder that `~/.agents/references/task-state.md` defines. The `work-on-task` skill writes them.

## Conventions

1. **STOP** means that you stop and wait for user input. Show the required information, ask the question with the question tool when available, and include a recommended answer.
2. When you start a phase, send the message: `<phase_name> phase started`.
3. If a rule, configuration, or missing permission blocks an action, **STOP**. Tell the user what is blocked, give the command or steps to fix it, and ask whether they resolved the problem.
4. Sub-agent definitions live in `~/.agents/agents/`. When a phase names a sub-agent, start it with that name as the agent type. If the agent type is not available, read its definition file and do its work yourself, and tell the user that the phase ran without the sub-agent.

## Invocation

The skill takes this input: `[light|extra|heavy] <task>`.

1. If the first word of the input is `light`, `extra`, or `heavy`, use it as the matrix name. The rest of the input is the task.
2. If the first word is not a matrix name, use `light`. The full input is the task.
3. Do not ask the user for a matrix name.

## Prerequisites

1. Verify that the user gave a ticket key, a Jira link, a task description, or a state folder path. If not, and the session has no plan, **STOP** and ask for it.
2. Run `git fetch --prune origin` to confirm access to the GitHub remote.

## Phase 1: Load the handoff

1. If the input has the path of a state folder, use that folder. Else, find the state folder as in `~/.agents/references/task-state.md`.
2. If the session has a plan that is newer than `plan.md`, write the session plan to `plan.md`.
3. If the state folder has no `plan.md`, and the session has an approved plan, write `task.md` and `plan.md` from the session.
4. If the state folder still has no `plan.md`, **STOP**. Tell the user that the task has no plan, and recommend the `work-on-task` skill.
5. If the state folder has no `spec.md`, start one `spec-researcher` sub-agent (`standard` tier, `medium` effort) with the task from `task.md`, the repository path, and its remote URL. Write the spec brief to `spec.md`.

Done when `task.md`, `spec.md`, and `plan.md` exist in the state folder.

## Phase 2: Prepare the branch

Read and follow the "Read the state" and "Prepare the branch" sections of `~/.agents/skills/contribute/SKILL.md`. Do not commit or push in this phase.

Done when the checkout is on the branch of the task.

## Phase 3: Implement and verify

Follow the loop phases below. The loop ends in Phase 4.

## Phase 4: Contribute

Read and follow the "Commit" and "PR proposal" sections of `~/.agents/skills/contribute/SKILL.md`. Do not push, unless the user asks for a push in this session. Then report the last ledger row and the branch state.

## Context budget

The main thread only routes the loop. All detail stays in the state folder, so 2 rounds and 2,000 rounds cost the main thread the same context.

- Give each sub-agent paths, not file contents.
- Read only the header and the last five rows of `ledger.md`, and the last line of each sub-agent.
- Do not read the round files yourself. The next sub-agent reads them.
- Start each round with new sub-agents. Do not continue a sub-agent of an earlier round.
- If the session lost the loop state, find the state folder again as in Phase 1. Then read `matrix.md` and the last rows of `ledger.md` again and continue from the last row.

## Model tiers

Start each sub-agent on its tier. `~/.agents/references/model-tiers.md` defines the tiers and their models. The matrices below define the effort level of each role.

A **matrix** is a table that gives a tier and an effort level to each role. Three matrices exist: `light`, `extra`, and `heavy`. Use the matrix that the Invocation section selects. Start each sub-agent with the effort level of its row, not with the effort level of its agent definition.

| Matrix | Use it for | Top tier | Cost |
|---|---|---|---|
| `light` | Small and clear tasks, and fast work. This is the default. | Not used | Lowest |
| `extra` | Most tasks. | Not used | Medium |
| `heavy` | Hard or risky tasks. | `top` for the advisor | Highest |

### Matrix `light`

This matrix does not use the `top` tier. It does not use a higher effort level than `medium`.

| Role | Tier | Effort |
|---|---|---|
| Main thread that routes the loop | `light` | `low` |
| `loop-implementer` | `standard` | `medium` |
| `loop-triage` | `light` | `low` |
| Axis sub-agents of the triage | `standard` | `medium` |
| `triage-verifier` | `deep` | `medium` |
| `loop-advisor` | `deep` | `medium` |

### Matrix `extra`

This matrix does not use the `top` tier.

| Role | Tier | Effort |
|---|---|---|
| Main thread that routes the loop | `standard` | `medium` |
| `loop-implementer` | `standard` | `medium` |
| `loop-triage` and its axis sub-agents | `standard` | `medium` |
| `triage-verifier` | `deep` | `medium` |
| `loop-advisor` | `deep` | `high` |

### Matrix `heavy`

| Role | Tier | Effort |
|---|---|---|
| Main thread that routes the loop | `standard` | `medium` |
| `loop-implementer` | `standard`, or `deep` for the round after an advice | `medium`, or `high` after an advice |
| `loop-triage` and its axis sub-agents | `standard` | `medium` |
| `triage-verifier` | `deep` | `high` |
| `loop-advisor` | `top` | `medium` |

## Loop phase A: Prepare the loop

1. If the state folder has a `ledger.md`, **STOP**. Show its `task.md` and its last ledger row, and ask the user whether to resume the loop or to start again. To resume, continue from the last row. To start again, delete `ledger.md`, `problems.tsv`, `rounds/`, and `advice/` in the state folder.
2. Set `<base>` with `git merge-base HEAD <remote>/<default-branch>`. Phase 2 gives the remote and the default branch.
3. Set the round budget. Use the number that the user gives, or 10.
4. Write the matrix name from the Invocation section to `matrix.md` in the state folder.
5. If the state folder has no `ledger.md`, write it with this header:

   ```markdown
   | Round | Tree | Open | New | Persisting | Fixed | Reopened | Age | Checks | Progress |
   |---|---|---|---|---|---|---|---|---|---|
   ```

Done when `matrix.md` and `ledger.md` exist and `<base>` resolves.

## Loop phase B: Run one round

Start with round `<n>` = 1. If the loop resumes, start with the round after the last ledger row.

1. Start one `loop-implementer` sub-agent with the checkout path, the state folder, and `<n>`. If an advisor gave advice for this round, also give the path of the advice file.
2. If the implementer returns a `blocked` line, **STOP**, as in convention 3.
3. Take a snapshot of the working tree: `~/.agents/skills/implementation-loop/scripts/snapshot.sh <state-folder>`. The script prints the tree id `<tree>`. It does not change the index, the branch, or the stash.
4. Start one `loop-triage` sub-agent with the checkout path, the state folder, `<n>`, `<base>`, and `<tree>`.
5. If the triage returns a `blocked` line, **STOP**, as in convention 3.
6. Add one row to `ledger.md` from the triage line. Set **Progress** as in Loop phase C.

Done when the ledger has the row of round `<n>`.

## Loop phase C: Decide

Set **Progress** for the round:

- `yes`: **open** is less than the lowest **open** of the earlier rounds after the last advice row. The first round after the start or after an advice row always has `yes`.
- `no`: each other case. A round that closes one problem and opens another makes no progress.

Then do the first rule that applies:

1. **Done**: **open** is 0 and **checks** is `pass`. Go to Phase 4. If the triage line says `spec none`, tell the user that the triage had no spec.
2. **Stalled**: the last two rounds have `no`, or **age** is 3 or more. Go to Loop phase D.
3. **Budget**: the loop ran the round budget since the start or since the last answer of the user. **STOP**. Show the ledger, and ask the user whether to continue and with which budget.
4. **Next round**: add 1 to `<n>`, and go to Loop phase B.

## Loop phase D: Escalate a stall

1. Start one `loop-advisor` sub-agent with the checkout path, the state folder, `<base>`, and `<n>`.
2. **STOP**. Show the user the advisor line, the last three ledger rows, and the **Questions** section of `advice/<n>.md`. Ask how to continue, with these options:
   - **Apply the advice**: run the next round with the advice file, with the implementer tier and effort of the matrix. Only the `heavy` matrix moves the implementer up after an advice. Recommend this option when the advisor says `continue`.
   - **Change the plan**: the user gives the change. Write it to `plan.md` and to a `## Plan change` section of `advice/<n>.md`, and run the next round with the advice file. Recommend this option when the advisor says `replan`.
   - **Answer the questions**: write the answers to an `## Answers` section of `advice/<n>.md`, and run the next round with the advice file. Recommend this option when the advisor says `ask-user`.
   - **Stop the loop**: keep the working tree as it is, and go to Phase 4.
3. Add the row `| advice <n> | <option> |` to `ledger.md`. The stall rules use only the rounds after the last advice row.

Done when the user selects an option and the next round starts, or the loop stops.
