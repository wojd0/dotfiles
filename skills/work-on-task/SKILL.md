---
name: work-on-task
description: Research a task or Jira ticket, collect its spec, and write an implementation plan with acceptance criteria. It does not change code.
disable-model-invocation: true
argument-hint: "[light|extra|heavy] <task, ticket key, or Jira link>"
---

# Research and plan a task

Research a task or a Jira ticket, and write its spec and its implementation plan. This skill does not change code, create branches, or commit. The plan goes to the task state folder, where the `implementation-loop` skill can read it later.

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

## Model tiers

Start each sub-agent on the tier and effort level of its row in the selected matrix. `~/.agents/references/model-tiers.md` defines the tiers and their models. The effort level of the row replaces the effort level of the agent definition.

| Matrix | Use it for | Cost |
|---|---|---|
| `light` | Small and clear tasks. This is the default. | Lowest |
| `extra` | Most tasks, and tasks with many sources. | Medium |
| `heavy` | Hard, risky, or unclear tasks. | Highest |

| Role | `light` | `extra` | `heavy` |
|---|---|---|---|
| Main thread that plans | `standard`, `low` | `standard`, `medium` | `deep`, `medium` |
| `spec-researcher` | `standard`, `medium` | `deep`, `medium` | `deep`, `high` |
| Codebase research sub-agents | `standard`, `low` | `standard`, `medium` | `deep`, `high` |

## Prerequisites

1. Verify that the user gave a ticket key, a Jira link, or a clear task description. If not, **STOP** and ask for it.
2. When the task references Jira or Confluence, run one small read with the Atlassian MCP to confirm access.
3. Run `git fetch --prune origin` to confirm access to the GitHub remote.

## Phase 1: Identify the ticket

Extract the ticket key and any extra context from the user message:

- A Jira URL: `https://example.atlassian.net/browse/<JIRA_KEY>-<NUMBER>`
- A ticket key with instructions: `implement ticket <JIRA_KEY>-<NUMBER>, <extra context>`
- A task or bug fix request with a Jira browse URL

If the user request is not clear enough to identify the task, **STOP** and ask for more detail.

If the environment lets you rename the session, set the session title to a summary of the task topic. Use five words or fewer.

## Phase 2: Collect spec and context

Start one `spec-researcher` sub-agent. Give it:

- the ticket key, link, or task request;
- the extra context and focus from the user message, in the user's words;
- what you know from Phase 1;
- the repository path and its remote URL.

The sub-agent explores every knowledge source connected to the session and returns a spec brief. Use the spec brief as the task spec in all later phases.

Done when you have the spec brief. If the brief lists blocked sources, **STOP**, show each blocked source with its fix, and ask the user whether to continue without it.

## Phase 3: Research the codebase

Find the required changes in the codebase. Do the research yourself when a few searches and file reads cover it. If the task touches large, independent areas, run one research sub-agent for each area:

- find the affected files and their callers;
- check usages in tests, stories, showcases, and demos;
- identify the build, lint, unit test, and CI verification targets for the affected projects;
- read related repository documentation and design specifications.

Done when all affected files, callers, and verification commands are identified.

## Phase 4: Draft the plan

Write the plan with these sections:

- **Files to change**: each file, with one line on the change.
- **Steps**: the ordered implementation steps.
- **Acceptance criteria**: each observable result that shows that the task is done. Start from the acceptance criteria of the spec brief, and add each criterion that a requirement of the brief needs. Make each criterion checkable, and give its source.
- **Verification**: the commands that check the change.

Done when each requirement of the spec brief has a step and an acceptance criterion.

## Phase 5: Write the handoff

1. Find the state folder as in `~/.agents/references/task-state.md`.
2. Write `task.md`, `spec.md`, and `plan.md` to the state folder. Replace the earlier files of the same task.
3. Make the first line of `plan.md` the absolute path of the state folder, in this format: ``State folder: `<absolute path>` ``.

Done when the three files exist.

## Phase 6: Show the result

Send one regular response message with these sections, each in full:

- **State folder**: the absolute path of the state folder, as the first line of the message.
- **Context summary**: the number of pages, tickets, and other sources checked.
- **Current state**: how the affected functionality works now.
- **Problem or goal**: the missing feature, change, or bug that the plan addresses.
- **Expected result**: how the behavior or technical outcome will change.
- **Plan**: the plan from Phase 4.

End the message after the last section. The user decides the next step.

### Feedback on the plan

If the user's feedback shows a gap, or you find something that you missed, go back to Phase 2 or Phase 3. Research only that point, but research it deeply. Then update only the plan items that the findings change, and keep the rest of the plan.
