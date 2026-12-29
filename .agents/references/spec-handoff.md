# Spec conversation and delivery

## Decide when to write

Apply these rules before phase announcements, research, or writes.

- **Question or discussion**. Answer naturally. Leave the handoff intact. A suggestion or a question about an option does not approve it.
- **Summary request**. Read the saved handoff and repeat the initial summary below. Give the saved check time. Use the renderer's read-only `--check` mode for a version 2 inventory. If the index is missing or stale, flag it and use only verified inventory totals. Leave all files intact. Never infer counts from a partial inventory.
- **Interview**. During `grill-me` or `grilling`, follow the interview's question format and pauses. Keep tentative answers in the conversation. Suppress spec phase messages, delivery summaries, and file updates throughout the interview. A yes to one recommendation settles only that question. Wait for the user's confirmation of shared understanding after the final round. If the interview ends without confirmation, leave all files intact.
- **Revision**. Combine settled feedback into one revision when the discussion concludes or the user requests the update. For an interview, apply only the confirmed decisions. Preserve the user's words in `task.md` and cite them. Use `refresh-spec` for an existing handoff. Resume creation for a new one. Do not ask for a second approval.

The user decides product tradeoffs, acceptance of consequential evidence gaps, and whether to start implementation. Correct clear factual errors directly. Show material scope changes for a decision before implementation. Readiness alone never starts work.

## Generate and check the index

Follow `~/.agents/references/spec-sources.md`. When creating or revising the spec, put `[Research index](research-index.md)` near the title so readers can find it without the chat. Build the four candidate files together. Run the renderer on the candidate folder before replacing a saved handoff.

```sh
node ~/.agents/references/research-index.mjs "<state-folder>"
node ~/.agents/references/research-index.mjs "<state-folder>" --check
```

Bun can run the same script. If neither runtime is available, use the same fields, sections, and counts manually. Verify the totals against unique inventory rows and disclose the fallback.

Check the links from the final folder. Check that evidence maps to the spec and that blockers agree with its open questions. Keep the last valid handoff if a required check fails. Never edit the generated index separately.

## Delivery in chat

Use direct links. Keep the complete list in the index. Use the same numbers as the index. Keep the absolute state folder available through the links.

- **Initial handoff or requested recap**. Lead with the task title. Link the specification, research index, and ticket when available. Give the counts discovered, read in full, used as evidence, and source types. Follow with short **Key findings**, **Requires your attention**, and **Readiness** sections. Omit empty sections. State whether implementation is ready or blocked and why.
- **After feedback**. Link the updated spec and research index. Summarize only the changed outcomes, resolved decisions, outstanding blockers, and readiness.
- **Explicit refresh**. Give the refresh status, both links, research differences, and readiness. If verification failed, label previous links as the last saved handoff. If verified feedback left open decisions, link the updated draft and identify the remaining blockers. Explain the gap and ask only for what is needed.
- **Inside another workflow**. Return the status and material differences to the caller. Let it handle user decisions. Avoid duplicate summaries for routine checks.

If no handoff exists yet and a decision is required, ask it directly. Never link to unpublished files.
