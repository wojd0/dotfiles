# Spec sources

Keep one research inventory in `sources.json`. Generate `research-index.md` from it. The spec explains the requirements. The index lets the user inspect the research. Keep credentials, raw responses, and unrelated personal data out of both.

## Inventory format

```json
{
  "version": 2,
  "title": "UP-12 · Upload limits",
  "ticket": "E1",
  "checkedAt": "2026-12-29T09:00:00Z",
  "attention": ["The approved rule supersedes the original exception."],
  "blockers": [],
  "decisions": [
    {"text": "Deny uploads at the limit", "authority": "Product owner approved", "source": "E1"}
  ],
  "changes": [],
  "scope": ["Client repository and linked upload tickets. No date filter."],
  "queries": ["Project UP, related tickets for UP-12 and upload eligibility"],
  "sources": [
    {
      "id": "E1",
      "kind": "Jira ticket",
      "title": "UP-12 · Upload eligibility",
      "identity": "example.atlassian.net/issue/104857",
      "location": "https://example.atlassian.net/browse/UP-12",
      "revision": "2026-12-20T10:15:00Z",
      "verifiedAt": "2026-12-29T09:00:00Z",
      "status": "evidence",
      "read": "full",
      "note": "The approved rule covers all accounts.",
      "authority": "Approved product decision",
      "supports": ["Upload eligibility at equality"]
    }
  ]
}
```

- Record every distinct resource discovered in scope, including leads you could not open. Exclude unrelated search noise. Merge duplicate hits by identity or canonical location. Count each file or page once across sections. Use distinct permalinks for separate comments, attachments, and design frames. Combine line references to a single file.
- Give each row a stable unique ID. Preserve evidence IDs and use them beside the claims in the spec. When merging duplicates, retain one ID and update its citations and decision references. Record a precise link or a path relative to the state folder. Use `null` for an unknown location only when blocked or excluded. Never fabricate a link.
- For Jira, use the site and issue ID. For Confluence, use the site and page ID. For code, identify the repository, path, and revision. Cite symbols or lines in the spec. Record revisions as strings, including page versions and comment edit times. Use `null` for an unavailable identity or revision.
- Set `read` to `full`, `partial`, or `none`. Only `full` counts as read. A search snippet does not count as a full read. Keep a previous full read only for the same verified revision. Record the last successful verification in UTC. Keep the prior timestamp on failed access or use `null` if never verified.
- Use one consistent `kind` per source type. Give each resource a short `note` about its relevance. For a gap, include its cause and impact. For a superseded source, name its successor.

| Status | Meaning |
|---|---|
| `evidence` | Read in full and cited. Supply `authority` and a nonempty `supports` list of claims or criteria. |
| `context` | Useful background. Explain the question it helps answer. |
| `reviewed` | Fully inspected without a relevant finding. |
| `excluded` | Deliberately outside the research scope. Give the reason. |
| `blocked` | Access failed or content was incomplete. Never count as a full read. |
| `superseded` | Replaced by a more authoritative source. Keep for history only. |

Use an empty or absent `supports` for all other statuses. A source that still establishes a current claim remains evidence. Explain any superseded part in its note.

## Report fields

- Use the task title and the root ticket's source ID, or `null` without a ticket. Set `checkedAt` to the research check time in UTC.
- Highlight surprises, contradictions, consequential exclusions, and uncertain conclusions in `attention`. List only unresolved implementation blockers in `blockers`. Include accepted gaps and review limitations in `scope`.
- For each decision, give its source ID and authority. Distinguish approved, proposed, rejected, and superseded choices. A proposal remains optional.
- Describe the repositories, systems, filters, time ranges, and deliberate limits in `scope`. Keep repeatable discovery searches in `queries`. Treat them as descriptions. Repeat them within current source limits.
- On refresh, compare with the saved inventory before replacement. Summarize additions, modifications, removals, unchanged resources, and effects on requirements in `changes`. Ignore timestamp-only differences. Use an empty list for the first handoff. For an older partial inventory, state what cannot be compared.

Migrate version 1 during a successful refresh. Retain known identities, evidence IDs, queries, and revisions. Recover missing fields from sources. Never infer that every historical discovery was read. Report limits on historical coverage.
