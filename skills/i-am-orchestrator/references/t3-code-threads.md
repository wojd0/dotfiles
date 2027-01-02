# Threads in T3 Code

Use the T3 Code tools for each thread operation. Load their definitions first with `tool_search` if the session loads tools on demand.

## Choosing between top-level threads and delegated tasks

- **`t3_thread_launch` (top-level threads)**: use when the user wants separate visible sidebar threads or explicitly asks for top-level threads.
- **`delegate_task` (child tasks)**: use when running in T3 Code Captain mode, when the user asks for subagents or delegates, or when you want automatic completion wakeups and cross-provider/model targeting (`target.providerInstanceId`, `target.model`, `target.options`). Use `isolation: "worktree"` for tasks and integration.

## Operations

| Operation | Tool and settings |
|---|---|
| Discover enabled providers, models, and options | `orchestrator_capabilities` once per session. |
| Start a top-level task or integration thread | `t3_thread_launch` with `workspaceStrategy.type: "worktree"`, the branch name, and the base. T3 Code makes the worktree and the branch. |
| Start a top-level review thread | `t3_thread_launch` with `workspaceStrategy.type: "existing_worktree"` and the worktree path of the task. |
| Start a top-level research or audit thread | `t3_thread_launch` with the default workspace. Its prompt says that it must not change files. |
| Start a delegated task, review, or audit | `delegate_task` with `role`, `isolation` (`"worktree"` for edits, `"shared"` for read-only when appropriate), and `target` from `orchestrator_capabilities`. |
| Change a thread's provider, model, or options in place | `t3_thread_configure` with `threadId` (omit for this thread) and `modelSelection`. Keeps the thread's context without restarting from scratch. |
| Send fixes, answers, or a new review round | `t3_thread_send` to the recorded thread. |
| Read a status block that did not arrive | `t3_thread_read` with a `limit` of 1. |
| Find this thread or a lost thread | `t3_thread_list`. |
| Close the threads of a finished task | `t3_thread_organize` with `settle`. |

## Details

- **Base**: for the remote default branch, set `baseRef` to `<remote>/<branch>` and `startFromOrigin` to `true`. For the local integration branch, set `baseRef` to its name and `startFromOrigin` to `false`.
- **First run (`t3_thread_launch`)**: set `notifyOnCompletion` to `true`. The end of the run wakes the orchestrator.
- **Later runs (`t3_thread_launch`)**: that notification works one time only. In each `t3_thread_send` message, tell the thread to send its status block to the orchestrator thread with `t3_thread_send`. Give the id of the orchestrator thread.
- **Retry**: set a `clientRequestId` for each launch or delegation. Use the same value in a retry, so that a task does not get two threads.
- **Record**: write the thread id and the link that the launch or delegation returns to `state.md`.
- **Captain mode**: when `message_user` and `user_status_update` are available, keep the sidebar card current with `user_status_update`. When you send an update via `message_user`, do not repeat the same update in your final assistant reply.
