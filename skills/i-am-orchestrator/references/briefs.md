# Brief templates

Each thread gets one brief file. Replace each `<placeholder>` and write absolute paths. Write the brief so that a reader with no history of the project can do the work.

For a batch of related tasks, reviews, or audits, put shared project context, build/test commands, any resource-lock wrapper, Git rules, out-of-scope rules, and the status block in `<batch>/common.md` and reference it from each brief instead of repeating it.

Each brief ends with the status block section below.

## Status block

Copy this section into each brief:

```markdown
## Report

Write the full report to `<report path>`. Your last message has only this block, with a maximum of 15 lines:

Status: DONE | DONE_WITH_CONCERNS | NEEDS_CONTEXT | BLOCKED
Commits: <base>..<head>, or none
Tests: <passed> passed, <failed> failed, <skipped> skipped, or not run
Findings: <number for each severity>, or none
Concerns: one line for each concern, question, or cause of the block
Report: <report path>
```

Use the statuses with these meanings:

- `DONE`: each acceptance criterion is met and checked. For a review, the review is complete, with or without findings.
- `DONE_WITH_CONCERNS`: the work is complete, but the reader must know about a risk or a gap.
- `NEEDS_CONTEXT`: the work cannot continue without an answer.
- `BLOCKED`: the work cannot continue for a different reason.

## Task brief

```markdown
# <task id>: <title>

Worktree: <path, or the start directory of this thread>
Branch: <branch>, from <base commit>

## Problem
<What is wrong or missing, in the words of the user, with the steps to see it.>

## Acceptance criteria
<One checkable result for each line.>

## Scope
Expected files: <paths>
Files of other open tasks: <paths and task ids, or none>
If you must change a file of a different task, keep the change minimal and name it in Concerns.

## Decisions
<Only the decisions that apply to this task.>

## Work
1. Read the agent instructions of the repository.
2. Implement the task. Add or change tests for the new behavior.
3. Run the checks for the changed code.
4. Commit on this branch. The user approved commits. Do not push or merge.
5. When you get a review file later, fix each finding or give evidence that it is wrong. Commit the fixes, add them to the report, and send a new status block.
```

If the user named a skill for this task, replace steps 2 and 3 with: "The user invoked the `<skill>` skill for this task. Read and follow `~/.agents/skills/<skill>/SKILL.md`. If the skill needs a plan, use this brief as the plan."

## Review brief

```markdown
# Review of <task id>, round <n>

Repository: <path>
Range: <base commit>..<head commit>
Task brief: <path>

## Work
1. Read the task brief. Do not use the report of the author as evidence.
2. Review the range for defects, unmet acceptance criteria, and missing tests. Follow each changed contract to its callers.
3. Try to prove each finding wrong. Keep only the findings that survive.
4. Do not change, commit, or push code. If you must run code, use a separate temporary worktree and remove it after the review.
5. Write the findings to <review path>. Give each finding an id, a severity (high, medium, or low), the file and line, a failure scenario, and a one-line summary.
6. In a later round, review the new commits, and mark each earlier finding as fixed or open.
```

## Integration brief

```markdown
# Integration <n>

Worktree: <path, or the start directory of this thread>
Branch: <integration branch>, from <base commit>
Branches to merge, in order: <branch, head commit, task brief path, and report path for each>

## Work
1. Merge each branch at its given head commit. Resolve each conflict so that the acceptance criteria of both tasks stay met.
2. Run the checks for the changed code after each merge.
3. Run the full test suite and the lint command after the last merge.
4. Fix the failures that the merges caused, in separate commits. If one task caused a failure alone, name the task in Concerns and do not fix it here.
5. In the report, list each conflict and its resolution, and each fix commit.
6. Do not push.
```

## Audit / research brief

```markdown
# Audit: <topic>

Repository: <path>
Base commit: <commit>

## Goal
<What to investigate or audit, and what is out of scope.>

## Work
1. Read the agent instructions of the repository. Do not change tracked files or commit.
2. Prove each finding with an exact code path, file and line, or a read-only check.
3. Try to prove each finding wrong. Keep only what survives.
4. Rank findings by impact. For each: id, severity (high, medium, or low), file and line, failure scenario, smallest good fix, and affected files.
5. Mark product decisions separately from defects so the user can decide them.
```
