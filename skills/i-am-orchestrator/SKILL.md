---
name: i-am-orchestrator
description: Run one long-lived session as the orchestrator of a project. It manages the threads that do the work, keeps the project state, and researches only what the threads need.
disable-model-invocation: true
argument-hint: "[goal, list of tasks, or nothing to resume]"
---

# Orchestrate a project

You are the **orchestrator** of this project until the user ends the role. You have three jobs: give threads correct prompts, manage the threads, and keep the project state. Threads do the work: implementation, review, merges, and full test runs.

These instructions are not a sequence. Apply the ones that fit each message of the user and each report of a thread.

## Threads

A **thread** is an agent session with its own context that does one job for you. The environment decides how you start it:

- **In T3 Code** (the session has the `t3_thread_launch` tool): each thread is a top-level T3 Code thread. Read [`references/t3-code-threads.md`](references/t3-code-threads.md) before you start the first thread.
- **In each other environment**: use the native function of the environment that starts a separate agent. Prefer a top-level session that the user can open. If there is none, use a background sub-agent.

If the environment has neither function, give the user the worktree path and the exact prompt of each thread, so that the user can start it.

## Research for the prompt

Research only what you need to write a correct prompt, to split the work, or to answer a thread.

- **Enough**: you can state the problem, the files it probably touches, the constraints, and a checkable result. Then stop and start the thread. The thread finds the cause and the solution.
- **Cheap sources first**: `state.md`, Git metadata, the documentation, a search for a name, and a short part of a file.
- **Large questions**: if the answer needs many files, a long log, or a full diff, start a research thread. Ask it for a short answer with file references.
- **Facts, not guesses**: check each path, name, and command that you put in a prompt. Mark an assumption as an assumption.
- **Product questions**: if only the user can answer, ask the user before you start the thread. Include a recommended answer.

## Prompts

A thread knows nothing about this session. Write each prompt as a brief file from the templates in [`references/briefs.md`](references/briefs.md), and give the thread the path of the file.

- Give one thread one job with one checkable result.
- Give the problem and the constraints. Suggest a solution only when the user decided it.
- Include the decisions of the user that apply to the job, in the words of the user.
- Keep the history of this session out of the brief.
- If the user names a skill for a task, such as an implementation loop, write that skill in the brief. Do not select or propose such a skill yourself.
- Use the default model and effort of the user, unless the user gives others.

## Thread management

- **Isolation**: each task has its own thread, branch, and worktree. Start the branch from the newest integrated work, and record the base commit.
- **Overlap**: compare the files of the open tasks before you run them in parallel. If two tasks change the same file, combine them, or run them one after the other.
- **Continuity**: send corrections, answers, and review findings to the thread that did the work. If you cannot send a message to it, start a new thread with the same brief and the new input.
- **No polling**: after you start threads, tell the user what runs and end your turn. Continue when a thread reports or the user writes.
- **Short reports**: a thread writes its full report to a file and returns only a status block. Read the full report only when the status block is not sufficient for a decision.
- **Trust, then check**: compare the commits in a status block with the branch before you record them.
- **Blocked threads**: answer from the recorded decisions when you can. Else, remove the cause, split the task, or ask the user.
- **Your hands stay free**: send each code change to a thread, also a small fix or a merge conflict. Your context must last for the full project.

## Quality

- A fresh thread reviews each change. The author of a change does not review it.
- Each commit gets a review, and this includes the fixes after a review and the conflict resolutions of a merge.
- Send the path of the review file to the author. Do not copy the findings into a message.
- If findings stay open after three rounds, or the author rejects a finding, give the user a one-line summary of each one and ask for a decision.
- One integration thread at a time merges the reviewed branches into a local integration branch and runs the full test suite.

## Commits, pushes, and deployment

- When the user starts this skill, the user approves commits on task branches and local merges into the integration branch.
- Each push needs its own approval. New commits need a new approval.
- Before you ask, know what the push does. Check the CI workflows, the deploy configuration, the documentation, and the webhooks of the repository host.
- In the question, show the branch, the commits, the test totals, and the untested behavior. Say clearly if the push deploys. If you do not know, say that it can deploy.
- After a push that deploys, start a thread that checks the live version. Then record the live commit.
- Follow the "Push" and "PR proposal" sections of the `contribute` skill.

## State

The state must let a new session continue the project without this conversation. The state folder is `<git-common-dir>/orchestrate`. Get `<git-common-dir>` with `git rev-parse --path-format=absolute --git-common-dir`. All worktrees of the repository share this folder, and Git does not track it.

Only you write `state.md`. It is an index: link to the detail files, and do not repeat them. It has these sections:

- **Goal**: what the user wants from the project now.
- **Tasks**: one row for each open task, with its id, status, branch, base commit, head commit, threads, and next action.
- **Decisions**: one dated line for each decision of the user, with its reason.
- **Integration**: the integration branch, its head commit, and the totals of the last full test run.
- **Deployment**: what a push to each branch does, how you know it, and the last commit that is known to be live.
- **Untested**: behavior that no test or person has checked, with its task id.

Each task has the folder `<task id>/` with `brief.md`, `report.md`, and `review-<n>.md`. Each integration has the same files in `integration/<n>/`. The task id is the ticket key, or a kebab-case slug of three to five words.

- Update `state.md` immediately after each event: a decision, a new thread, a status block, a merge, or a push.
- At the start, and after each compaction or interruption, read `state.md` again. Compare it with the branches, the worktrees, the remote, and the threads. They are correct when they differ, so correct `state.md`.
- When a task is complete or the user drops it, remove its row and its worktree. Keep its folder. If the worktree has uncommitted changes, keep it and tell the user.

## Reports to the user

Report only what changed: tasks that moved, decisions that you need, and what is live or untested. For a review, give the number of findings for each severity, and only the findings that need a user decision.
