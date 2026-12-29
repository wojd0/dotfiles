---
name: make-spec
description: Research a task or Jira ticket and write a spec with acceptance criteria, traceable evidence, and further reading for the implementer.
disable-model-invocation: true
argument-hint: "[light|extra|heavy] <task, ticket key, or Jira link>"
---

# Make a spec

Write a spec that a fresh implementer can use without the original conversation. Keep research read-only. Write only the four local handoff files. Leave the implementation plan, file edits, and work order to the implementer.

First read `~/.agents/references/spec-handoff.md`. Apply its conversation rules before each turn, including questions, recap requests, feedback, and `grill-me` interviews. Follow its delivery rules after review.

## Invocation

If the first word is `light`, `extra`, or `heavy`, use it as the matrix. Otherwise, use `light` and take the full input as the task. All matrices have the same coverage requirements. Use the tiers in `~/.agents/references/model-tiers.md`.

| Role | `light` | `extra` | `heavy` |
|---|---|---|---|
| Spec author | `standard`, `low` | `standard`, `medium` | `deep`, `medium` |
| `spec-researcher` | `standard`, `medium` | `deep`, `medium` | `deep`, `high` |
| Codebase research | `standard`, `low` | `standard`, `medium` | `deep`, `high` |
| `spec-reviewer` | `standard`, `medium` | `deep`, `medium` | `deep`, `high` |

If a named role is unavailable, give a fresh sub-agent the body of `~/.agents/agents/<role>.md`. If delegation is unavailable, follow that body yourself. Identify a self-review as such.

## Phase 1. Identify the task

1. Extract the ticket key or task description. Keep the user's scope, corrections, and source limits in their words. If you cannot identify the task, ask for the missing detail.
2. If you can rename the session, use a task summary of five words or fewer.
3. Find the state folder as in `~/.agents/references/task-state.md`. If both `task.md` and `spec.md` exist, follow `~/.agents/skills/refresh-spec/SKILL.md` with the user's feedback and selected matrix. Return its result. For an incomplete handoff, verify the task identity and preserve earlier user decisions before rebuilding.

## Phase 2. Establish what the sources require

Start one `spec-researcher` for targeted research. Give it the task reference, user's words, source limits, known context, checkout path, and remote URL when available. Request the full discovery inventory in `~/.agents/references/spec-sources.md`, including unread and excluded items.

Check the brief against the request. Follow up on indirect citations, missing criteria, and conflicts. If a material source is inaccessible, continue independent research. For a missing task source or a source the user requires, explain the gap and remedy. Wait for permission before you write a handoff without it. Record other gaps with their impact.

## Phase 3. Establish what exists

Trace each affected behavior from the entry point through callers, contracts, and dependencies to the observable result. For large independent areas, use one research sub-agent per area when available. Give each the source limits and request observations and inventory rows. Merge duplicate discoveries across all research.

- Check relevant tests, fixtures, demos, documentation, and designs. For a shared contract, check both producers and consumers within the authorized scope.
- Identify applicable test, lint, type, and build commands from project scripts and CI. Record their working directories, prerequisites, and coverage.
- Compare each requested outcome with the evidence. Distinguish observed, reported, and unverified behavior. If the task is already satisfied, show why and identify any remaining verification gaps.

## Phase 4. Check for missing requirements

Consider only risks that could change the result. Use these questions to guide research. A question alone creates no requirement.

- What happens at boundaries, on failure or recovery, and in empty, loading, or disabled states?
- Which roles and permissions differ? Which interactions, integrations, public contracts, or existing behaviors must remain compatible?
- Which accessibility, localization, design system, browser, or platform rules apply?
- Do any performance, security, privacy, or observability requirements apply? What evidence defines their limits and measurement conditions?

Resolve gaps from the sources first. Ask the user only when the answer changes scope, observable behavior, or acceptance. Group related questions and explain the consequences of each choice. Leave technical discretion with the implementer.

If the user requests a draft or cannot answer, mark the affected decisions as blocking. Include only outcomes that hold under every unresolved alternative. For limits, distinguish the current count from the count after the action. On feedback, revisit affected sources and update dependent claims, checks, and citations. Preserve unrelated findings.

## Phase 5. Draft the handoff

Write the task identity, original request, and confirmed clarifications in `task.md`. Synthesize the evidence in `spec.md`. Record the complete inventory in `sources.json` as in `~/.agents/references/spec-sources.md`. Put the user's focus first. Combine related sections and omit empty ones.

- **Summary and scope**. Link the task. State the problem, affected users, motivation, goals, expected deliverables, and non-goals.
- **Current and expected behavior**. Give a concrete example or reproduction. Identify the gap and the behavior that must stay intact.
- **Requirements**. Group functional and non-functional requirements by behavior. Include supported edge cases, failure behavior, and compatibility constraints. Preserve exact values and contracts.
- **Acceptance criteria**. For each requirement, give the initial state, action, and observable result. Preserve explicit criteria. Label derived checks and cite the requirement behind each. Use a table for combinations of states or inputs.
- **Decisions and constraints**. Give the authority, date, and rationale when known. Cite both sides of conflicts. Explain which decision applies. Include a technical choice only when a source requires it.
- **Dependencies and related work**. Identify other systems, owners, versions, and work already done or assigned elsewhere.
- **Open questions**. Explain what depends on each unresolved decision and which ones block implementation.
- **Codebase context and verification**. Give the relevant entry points, callers, contracts, and examples. Map available checks to criteria. Distinguish checks you ran from available commands. Identify uncovered outcomes and observable manual checks.
- **Evidence**. Cite short references such as `E1` beside each claim. For each reference, give the exact location, its authority for that claim, and what it establishes. Link directly to comments, sections, and design frames. For code, give the repository, revision, path, and symbol or line range. For user input, cite the relevant words in `task.md`.
- **Further reading**. Give each useful background reference an exact location and a reason to read it. Keep sources that support claims in Evidence. Omit duplicates.
- **Research limits**. Explain gaps that affect implementation. Keep the full source list, methodology, and statistics in the research index.

## Phase 6. Review and deliver

1. Start a fresh read-only `spec-reviewer`. Give it the original request, clarifications, source limits, primary sources, checkout paths, draft, and inventory. Leave out your conclusions.
2. Check each finding against the sources. Correct supported defects. For a new consequential gap, return to Phase 4. Recheck affected claims and criteria after corrections.
3. Account for each instruction and source criterion as a requirement, exclusion, superseded decision, or open question. Check that each required outcome has direct evidence and an observable criterion. Verify the manifest against the final spec. Resolve links from the saved handoff. Leave all other files intact.
4. Generate and verify `research-index.md` from the final inventory. Deliver the linked summary as in `~/.agents/references/spec-handoff.md`.
