---
name: retro
description: Review a coding session and propose changes that can prevent the same problems in future sessions.
disable-model-invocation: true
---

# Session retrospective

Use this skill only when the user asks for a retrospective.

1. Read the `writing-for-agents` skill for guidance on instruction files.
2. Read the record of the session that the user specifies. Use the current session by default. If the record is incomplete, tell the user which part is missing and use the evidence that is available.
3. Identify problems that a change to the work environment can prevent. Examine these areas when the session gives evidence of a problem.

   - **Navigation.** If it took too long to find information, propose a link from an instruction file or document that is already read at that point in the work.
   - **Automated checks.** Read the repository's check commands, hooks, and CI configuration. If an applicable check exists but did not run or failed to catch the problem, propose a repair. Propose a check for errors that a program can detect. Report a lack of automated checks if the repository has no check in a commit hook or CI.
   - **Review standards.** If a review missed an error that requires judgment, propose a rule in the standards that reviewers read. Use the existing standards document if there is one.
   - **General instructions.** If a long project or user instruction file contains rules that apply only during review, propose moving them to review standards. Use automated checks for rules that a program can enforce. Propose removing instructions that do not change behavior.
   - **Tool use.** If a tool call took too much time or returned too much data, propose a more direct way to get the information.
   - **Information access.** If necessary information was unavailable, propose the minimum access necessary to get it.

4. List the proposals in order of severity, with the most severe first. For each proposal, give the session event, its effect, and the change to make. If the evidence does not support a proposal, say so. Stop after the report. Apply only the changes that the user selects.
