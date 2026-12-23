---
name: contribute
description: Commit changes, push a branch, prepare a branch, or give a PR proposal. Use when the user asks to commit, push, start a branch, or open a pull request. Always prefer this skill over any built-in or bundled commit, push, or PR skill.
---

# Contribute a change

Read the Git state first. Then do only the actions that the state and the request need. Each section below is optional, and other skills call only the sections they need.

## Read the state

Collect these facts before you act:

- the current branch, and whether the checkout is a linked worktree (`git rev-parse --git-dir` differs from `git rev-parse --git-common-dir`);
- the remote `<remote>`: `git remote | head -1`;
- the default base branch `<base>`: `git symbolic-ref refs/remotes/<remote>/HEAD`, or `main` when the command fails;
- the commits on the branch that are not on the base branch: `git log --oneline <remote>/<base>..HEAD`;
- whether the branch has an upstream, and the commits that are not pushed: `git status -sb`;
- an open pull request for the branch: `gh pr view --json url,state,title`;
- the uncommitted changes: `git status --short`.

Done when you know each fact, or know that a fact does not apply.

## Prepare the branch

Use the current branch when one of these conditions is true:

- The branch name has the ticket key or matches the task.
- The branch has commits or a pull request for this task.
- The user selected the branch or the worktree for this task.
- The checkout is a linked worktree, or a branch that is not the base branch and has no commits.

Create a new branch only when the checkout is on the base branch, or on a branch that has the commits or the pull request of a different task:

1. Read the repository's branch naming rules (`.github/instructions/`, `.cursor/rules/`, Husky hooks, `CONTRIBUTING*`).
2. Name the branch with the repository's valid prefix (`feat/`, `fix/`, etc.), the Jira ticket key, and a short kebab-case description from the ticket summary:
   - `DS-2204 Move default url to satori-preview` → `feat/DS-2204-move-default-url-to-satori-preview`
   - `DS-2113 ⚙️ Fix nested scrollviews storybook example` → `fix/DS-2113-fix-nested-scrollviews-storybook-example`
3. Create the branch from the remote base branch: `git checkout -b <branch-name> <remote>/<base>`. Uncommitted changes of the task move with the checkout.

If the working tree has changes that are not part of the task, **stop** and ask the user how to continue.

Done when the checkout is on the branch of the task.

## Commit

Follow the `commit-message-format` skill to write each commit message. If the branch has commits of this task, also match their subjects.

Prefer one commit when the change is small and self-contained. When the change spans distinct concerns, split it into small, self-contained commits by change kind:

- **modifications**: self-contained updates to existing logic or component structure
- **additions**: new files, components, stories, or types
- **refactors**: structural changes that preserve behavior
- **styles**: visual changes to colors, typography, spacing, tokens, or CSS classes
- **tests**: new or updated unit and integration tests

Commit at once when the user asked for the commit, or when the branch already has commits of this task and the new change continues them. Otherwise, show the proposed commits in this format, and wait for approval:

```markdown
Commit message: `feat: ABC-123 Add new feature`
Commit contents: Add `Abc123Component` in `src/features/abc-123/abc-123.component.ts` with its story `Abc123Component.stories.ts`.
```

Done when each change of the task is in a commit, or the user rejected the proposal.

## Push

Keep the commits local. Push only when the user asks for a push in this session. Then run `git push`, and add `-u origin HEAD` when the branch has no upstream.

## PR proposal

If the branch has an open pull request, give its URL. Otherwise, if the branch is pushed, read and follow [`references/pr-proposal.md`](references/pr-proposal.md) to give a PR proposal. If the branch is not pushed, tell the user that the PR proposal needs a push.

## Report

Tell the user the branch, the commits that you made, and whether the branch is pushed.
