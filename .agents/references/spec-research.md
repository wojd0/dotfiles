# Spec research and review

Skills that write or update a spec share these roles, research steps, and review steps.

## Roles

All matrices have the same coverage requirements. Use the tiers in `~/.agents/references/model-tiers.md`.

| Role | `light` | `extra` | `heavy` |
|---|---|---|---|
| Spec author | `standard`, `low` | `standard`, `medium` | `deep`, `medium` |
| `spec-researcher` | `standard`, `medium` | `deep`, `medium` | `deep`, `high` |
| Codebase research | `standard`, `low` | `standard`, `medium` | `deep`, `high` |
| `spec-reviewer` | `standard`, `medium` | `deep`, `medium` | `deep`, `high` |

If a named role is unavailable, give a fresh sub-agent the body of `~/.agents/agents/<role>.md`. If delegation is unavailable, follow that body yourself. Identify a self-review as such.

## Establish what the sources require

Start one `spec-researcher` for targeted research. Give it the task reference, user's words, source limits, known context, checkout path, and remote URL when available. Request the full discovery inventory in `~/.agents/references/spec-sources.md`, including unread and excluded items.

Check the brief against the request. Follow up on indirect citations, missing criteria, and conflicts. If a material source is inaccessible, continue independent research. For a missing task source or a source the user requires, explain the gap and remedy. Wait for permission before you write a handoff without it. Record other gaps with their impact.

## Establish what exists

Trace each affected behavior from the entry point through callers, contracts, and dependencies to the observable result. For large independent areas, use one research sub-agent per area when available. Give each the source limits and request observations and inventory rows. Merge duplicate discoveries across all research.

- Check relevant tests, fixtures, demos, documentation, and designs. For a shared contract, check both producers and consumers within the authorized scope.
- Identify applicable test, lint, type, and build commands from project scripts and CI. Record their working directories, prerequisites, and coverage.
- Compare each requested outcome with the evidence. Distinguish observed, reported, and unverified behavior. If the task is already satisfied, show why and identify any remaining verification gaps.

## Check for missing requirements

Consider only risks that could change the result. Use these questions to guide research. A question alone creates no requirement.

- What happens at boundaries, on failure or recovery, and in empty, loading, or disabled states?
- Which roles and permissions differ? Which interactions, integrations, public contracts, or existing behaviors must remain compatible?
- Which accessibility, localization, design system, browser, or platform rules apply?
- Do any performance, security, privacy, or observability requirements apply? What evidence defines their limits and measurement conditions?

Resolve gaps from the sources first. Ask the user only when the answer changes scope, observable behavior, or acceptance. Group related questions and explain the consequences of each choice. Leave technical discretion with the implementer.

If the user requests a draft or cannot answer, mark the affected decisions as blocking. Include only outcomes that hold under every unresolved alternative. For limits, distinguish the current count from the count after the action. On feedback, revisit affected sources and update dependent claims, checks, and citations. Preserve unrelated findings.

## Review the draft

1. Start a fresh read-only `spec-reviewer`. Give it the original request, clarifications, source limits, primary sources, checkout paths, draft, and inventory. Leave out your conclusions.
2. Check each finding against the sources. Correct supported defects. For a new consequential gap, return to "Check for missing requirements". Recheck affected claims and criteria after corrections.
3. Account for each instruction and source criterion as a requirement, exclusion, superseded decision, or open question. Check that each required outcome has direct evidence and an observable criterion. Verify the manifest against the final spec. Resolve links from the saved handoff. Leave all other files intact.
