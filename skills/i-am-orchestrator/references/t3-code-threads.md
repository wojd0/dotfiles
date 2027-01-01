# Threads in T3 Code

Use the T3 Code tools for each thread operation. Load their definitions first if the session loads tools on demand.

| Operation | Tool and settings |
|---|---|
| Start a task or integration thread | `t3_thread_launch` with `workspaceStrategy.type: "worktree"`, the branch name, and the base. T3 Code makes the worktree and the branch. |
| Start a review thread | `t3_thread_launch` with `workspaceStrategy.type: "existing_worktree"` and the worktree path of the task. |
| Start a research thread | `t3_thread_launch` with the default workspace. Its prompt says that it must not change files. |
| Send fixes, answers, or a new review round | `t3_thread_send` to the recorded thread. |
| Read a status block that did not arrive | `t3_thread_read` with a `limit` of 1. |
| Find this thread or a lost thread | `t3_thread_list`. |
| Close the threads of a finished task | `t3_thread_organize` with `settle`. |

- **Base**: for the remote default branch, set `baseRef` to `<remote>/<branch>` and `startFromOrigin` to `true`. For the local integration branch, set `baseRef` to its name and `startFromOrigin` to `false`.
- **First run**: set `notifyOnCompletion` to `true`. The end of the run wakes the orchestrator.
- **Later runs**: that notification works one time only. In each `t3_thread_send` message, tell the thread to send its status block to the orchestrator thread with `t3_thread_send`. Give the id of the orchestrator thread.
- **Retry**: set a `clientRequestId` for each launch. Use the same value in a retry, so that a task does not get two threads.
- **Record**: write the thread id and the link that the launch returns to `state.md`.
- `delegate_task` and sub-agents make child tasks, not threads. Do not use them for the work of this skill.
