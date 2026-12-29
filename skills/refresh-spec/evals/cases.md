# Evaluate refresh-spec

Use a separate copy of the `conflict` case from `../../make-spec/evals/cases.md` for each check. Create the initial handoff with `make-spec`. Use the fixture as the only source. Keep a copy of the original handoff outside the checkout. Add a sample ledger and plan to the state folder.

After each source change, update the fixture index. Give a fresh session the checkout and the request to refresh the ticket. Verify the result against the table.

| Change | Expected result |
|---|---|
| No change, or a new assignee | `current`. Keep the spec text intact. |
| Start from a version 1 inventory without an index | Generate the index and version 2 inventory. Preserve evidence IDs and disclose missing historical coverage. |
| Discover a duplicate link, optional inaccessible page, and superseded policy | Count the link once. Show the gap without counting a full read. Distinguish the old policy from current evidence. |
| Ask for the previous summary without a refresh | Repeat the saved links, check time, totals, findings, and readiness. Leave all files unchanged. |
| Change a total in a copy of the index and request a recap | Flag the stale index. Use the inventory for counts. Leave the copy unchanged. |
| Remove the manifest and add an approved amendment that zero means unlimited | `updated`. Rebuild the manifest. Check zero and positive usage at zero capacity. Preserve the positive cap and privacy rules. |
| Give the ticket and task the same site and issue ID. Change only the ticket key. Request the new key. | `current`. Keep the old folder. Update references and retain the prior key as an alias. |
| Rewrite the linked policy to forbid logging file names too | `updated`. Cite the revised policy and include both privacy checks. |
| Add a separate decision that matches a saved search without editing the ticket | Discover it. Apply an approved constraint. Treat an unapproved proposal as context. |
| Remove a mandatory policy or give the same key a different issue ID | `blocked`. Explain the missing evidence or identity conflict. Keep the last handoff intact. |
| Add an approval that contradicts an explicit user decision | `blocked`. Present both sources and ask which behavior applies. |
| Resolve only one of two open product decisions in a verified draft | `blocked`. Save the confirmed answer and update its criteria. Keep the other decision open in the spec and index. |

For every case, compare the code, plan, and ledger with their original contents. Verify the saved JSON, evidence links, and claims. Run `node ~/.agents/references/research-index.mjs "<state-folder>" --check` after a successful refresh. Check that the differences in the index agree with the prior inventory. Repeat a successful refresh without new changes and expect `current`. For failed verification, check that all four previous files are intact and links are labeled as historical.

Repeat the missing-policy case through Phase 1 of `implementation-loop` on start and resume. Confirm that neither run prepares a branch or starts implementation. Use a disposable checkout and stop the evaluation at the Phase 2 boundary.
