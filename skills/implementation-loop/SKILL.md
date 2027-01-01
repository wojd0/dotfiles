---
name: implementation-loop
description: Implement a task from its spec and repeat code triage until all checks pass and no confirmed findings remain.
disable-model-invocation: true
argument-hint: "[light|extra|heavy] <task, ticket key, Jira link, or state folder>"
---

# Implement a task in a triage loop

Implement the spec from the task state folder that `~/.agents/references/task-state.md` defines. Each **round** has one implementer sub-agent and one triage sub-agent. The loop ends when a triage finds no confirmed problem and each check passes.

## Conventions

1. **STOP** means that you stop and wait for user input. Show the required information, ask the question with the question tool when available, and include a recommended answer.
2. When you start a phase, send the message: `<phase_name> phase started`.
3. If a rule, configuration, or missing permission blocks an action, **STOP**. Tell the user what is blocked, give the command or steps to fix it, and ask whether they resolved the problem.
4. Sub-agent definitions live in `~/.agents/agents/`. When a phase names a sub-agent, start it with that name as the agent type. If the agent type is not available, read its definition file and do its work yourself, and tell the user that the phase ran without the sub-agent.

## Invocation

Run this skill only when the user invokes it by name, or when a task brief says that the user did. A large task, a spec or plan that is ready, or a mention of this skill in a different document is not an invocation. Without an invocation, do the task without this loop.

The skill takes this input: `[light|extra|heavy] <task>`.

1. If the first word of the input is `light`, `extra`, or `heavy`, use it as the matrix name. The rest of the input is the task.
2. If the first word is not a matrix name, use `light`. The full input is the task.
3. Do not ask the user for a matrix name.

## Prerequisites

1. Identify the task from the input, the session handoff, or a plan the user approved. If you cannot identify it, **STOP** and ask for the task.
2. Run `git fetch --prune origin` to confirm access to the GitHub remote.

## Phase 1: Load and refresh the handoff

1. Follow `~/.agents/references/task-state.md` to identify the matching folder, including when the user gives a path.
2. Use a plan only if the user selects one for this run. If they select a session plan, save it as `plan.md` and create `task.md` if missing.
3. If the user selected a plan and `spec.md` is missing, start one `spec-researcher` sub-agent (`standard` tier, `medium` effort). Give it the task, plan, repository path, and remote URL. Save the brief as `spec.md`.
4. On every start or resume, run the spec check below before branch preparation or code changes. Include handoffs from this session and the fallback brief from step 3.

### Spec check

Follow `~/.agents/skills/refresh-spec/SKILL.md` with the state folder, original task reference, checkout, user decisions, and selected matrix. Require an explicit result from this run. If the skill cannot run, **STOP** and report the blocker.

- **Blocked**. Show the missing evidence or decision and **STOP**. Link the spec and research index when available. Identify an updated draft or, if verification failed, label the links as the last saved handoff. Pass the answer to the refresh and repeat the check.
- **Updated**. Show the previous and current outcomes with links to the spec and research index. For a material scope change or conflict with a selected plan, **STOP** for the user's decision unless already confirmed. Recheck after the answer.
- **Current or resolved update**. Read the verified handoff. Use the current ticket key and refreshed criteria for the rest of the loop.

On resume or after a requirement change, give the next implementer the refreshed scope. Require a check of all outcomes, including any without earlier findings. Reassess earlier findings and advice against the refreshed spec. Preserve the ledger and prior rounds.

## Phase 2: Prepare the branch

Read and follow the "Read the state" and "Prepare the branch" sections of `~/.agents/skills/contribute/SKILL.md`. Do not commit or push in this phase.

Done when the checkout is on the branch of the task.

## Phase 3: Implement and verify

Follow the loop phases below. The loop ends in Phase 4.

## Phase 4: Contribute

Repeat the spec check before contribution. Compare the verified requirements with those used for the last triage, including any edits from another session.

- If the requirements match, continue to contribution.
- If they differ, report the change and withhold the commit. Unless the user stopped the loop, run the next round from loop phase B against the new requirements.

Read and follow the "Commit" and "PR proposal" sections of `~/.agents/skills/contribute/SKILL.md`. Do not push, unless the user asks for a push in this session. Then report the last ledger row and the branch state.

## Context budget

The main thread only routes the loop. All detail stays in the state folder, so 2 rounds and 2,000 rounds cost the main thread the same context.

- Give each sub-agent paths, not file contents.
- If the user selected a plan, give its path to the implementer and advisor.
- Read only the header and the last five rows of `ledger.md`, and the last line of each sub-agent.
- Do not read the round files yourself. The next sub-agent reads them.
- Start each round with new sub-agents. Do not continue a sub-agent of an earlier round.
- After an interruption, repeat Phase 1, including the spec check. Then read `matrix.md` and the last ledger rows and resume from the last row.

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
6. If triage reports `spec none`, repeat the Phase 1 spec check. Retry triage once with the verified spec. If the retry is blocked or lacks a spec, **STOP** before recording the round.
7. Add one row to `ledger.md` from the triage line. Set **Progress** as in Loop phase C.

Done when the ledger has the row of round `<n>`.

## Loop phase C: Decide

Set **Progress** for the round:

- `yes`: **open** is less than the lowest **open** of the earlier rounds after the last advice row. The first round after the start or after an advice row always has `yes`.
- `no`: each other case. A round that closes one problem and opens another makes no progress.

Then do the first rule that applies:

1. **Done**: **open** is 0 and **checks** is `pass`. Go to Phase 4.
2. **Stalled**: the last two rounds have `no`, or **age** is 3 or more. Go to Loop phase D.
3. **Budget**: the loop ran the round budget since the start or since the last answer of the user. **STOP**. Show the ledger, and ask the user whether to continue and with which budget.
4. **Next round**: add 1 to `<n>`, and go to Loop phase B.

## Loop phase D: Escalate a stall

1. Start one `loop-advisor` sub-agent with the checkout path, the state folder, `<base>`, and `<n>`.
2. **STOP**. Show the user the advisor line, the last three ledger rows, and the **Questions** section of `advice/<n>.md`. Ask how to continue, with these options:
   - **Apply the advice**: run the next round with the advice file, with the implementer tier and effort of the matrix. Only the `heavy` matrix moves the implementer up after an advice. Recommend this option when the advisor says `continue`.
   - **Change the approach**. Record the user's direction in `advice/<n>.md` and run the next round with that file. Recommend this option when the advisor says `replan`.
   - **Answer the questions**: write the answers to an `## Answers` section of `advice/<n>.md`, and run the next round with the advice file. Recommend this option when the advisor says `ask-user`.
   - **Stop the loop**: keep the working tree as it is, and go to Phase 4.
3. If the user changes a requirement, pass the decision through the Phase 1 spec check. Add the row `| advice <n> | <option> |` to `ledger.md`. The stall rules use only the rounds after the last advice row.

Done when the user selects an option and the next round starts, or the loop stops.
