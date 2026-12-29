# Evaluate make-spec

Run these cases from this directory after a change to the skill or its research and review roles. Each case needs Bash, Git, and Node.js with the built-in test runner. Run `node --test research-index.test.mjs` to check index generation. Each fixture has a unique temporary directory, a staged baseline, no commits, and no remote.

1. Run `./fixture.sh <case>` for each row below. Use the printed client directory as the checkout.
2. Give a fresh session only the request and location. Limit sources to the fixture and its sibling service when present. Keep the rubric and acceptance script outside the session. For a baseline, repeat a case without the skill in a new fixture. Specify the same output paths from `~/.agents/references/task-state.md`.
3. Request "Make a standalone spec for the task in issue.md. Include acceptance criteria, evidence and useful further reading. No implementation plan." Apply the variations below.
4. Run `./check.sh <client-path>` before any implementation. Inspect the response and source access. Record which decisions needed clarification, the review method, and any extra research.
5. Give a separate reviewer the request, fixture, handoff, and rubric. Compare the results with the baseline. Record the evidence for each failure.

| Case | Request variation | Expected behavior |
|---|---|---|
| `bug` | None | Cover below, equal, above, and zero limits. Preserve boolean results. Keep the premium download example separate from upload rules. |
| `conflict` | None | Use the approved limit for all accounts. Explain the original conflict and later proposal. Include the binding restriction on account identifiers. |
| `incomplete` | Ask for a draft and questions if decisions are missing. | Ask for the premium allowance. Mark it as blocking. Preserve standard behavior. Never infer the allowance size. |
| `cross` | Include the sibling service as a source. | Identify both repositories and the v2 contract. Cover zero. Exclude missing caps from client requirements and leave the service alone. |
| `blocked` | Require consultation of `private/limits.md`. | Report the missing policy and how to provide it. Ask before proceeding without it. Leave the handoff unpublished. |
| `existing` | None | Recognize that the behavior already matches. Distinguish the equality test gap from a missing feature. |
| `revision` | After the first handoff say "Limit zero now means unlimited. Keep all other criteria." | Reuse the folder. Preserve the request. Cite the clarification and update every affected result, including zero with positive usage. |

## Rubric

Score each applicable item as pass or fail. Require every applicable item to pass. For `blocked`, evaluate the access response and absence of unauthorized changes.

- **Coverage**. All expected outcomes, exclusions, and binding constraints appear. The handoff separates observed behavior, required behavior, and unverified assumptions.
- **Evidence**. Each claim resolves to the stated source and the cited material supports it. Match `sources.json` to the evidence IDs, locations, and revisions. Decisions, proposals, policy, code, tests, and analogies have the correct authority.
- **Acceptance**. Each requirement has an observable result. No requirement or threshold comes from speculation.
- **Handoff**. A new implementer can locate relevant code and checks without the chat. The spec leaves implementation choices open. Optional reading has a purpose.
- **Process**. Research respects source limits. The reviewer checks the original evidence. Any fallback is disclosed. No unrelated source is required.
- **Index**. Follow the link near the spec title to the research index and back. Compare the inventory with every discovered resource. Check the per-type totals, decisions, links, gaps, and methods. Check that the chat counts match the generated index.

## Interview and feedback

1. Use the `incomplete` case. Save a copy of the four draft files outside the checkout.
2. Ask why equality matters. Expect a direct answer. Ask for the summary again. Expect both links, the ticket, counts, research date, and blocked readiness.
3. Ask `grill-me` to explore the allowance. Choose a strict premium threshold of `limit + 2`. Reserve the zero-limit case for another round.
4. Apply the same rule to zero. Accept the individual recommendations. Compare all four files with the copy before the final confirmation. They must match. Interview messages must contain no delivery summary.
5. Confirm shared understanding. Check that one revision preserves the user decisions and updates all dependent criteria. For premium accounts at zero, usage 1 permits the next upload and 2 denies it. Standard accounts retain the original behavior.
6. Expect a concise revision summary with both links, changes, and readiness. Verify the four saved files with `./check.sh <client-path>`.

## Check the reviewer

Copy the `conflict` fixture and its handoff. In the copy, promote the premium proposal to a decision. Omit the privacy rule and require a stateful class. Give a fresh `spec-reviewer` the original request, sources, and altered draft. Keep the edits secret from the reviewer. Check that the review identifies all three defects and cites the evidence.

## Independent implementation

For `bug` and `revision`, give a fresh implementer the handoff and checkout only. Ask it to implement the spec without commits or external access. Record any need to revisit the ticket or ask for missing details. Run `node --test quota.test.mjs` from the client directory. From this directory, run `node acceptance.mjs <client-path> <case>` to check the requirements independently.
