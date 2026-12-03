# Model tiers

A skill names a **tier** for each role, not a model. This file is the single source of truth for the tiers and their models. A skill sets the effort level of each role. The `effort` key in an agent definition in `~/.agents/agents/` is only a default, which the skill overrides.

## Tiers

| Tier | Use it for |
|---|---|
| `light` | Mechanical work: collect files, summarize a log, count lines, run a fixed command. |
| `standard` | Most work: research, implementation, review on one axis, orchestration of a loop. |
| `deep` | Work that failed on `standard`, or adversarial checks that need judgement. |
| `top` | Escalation only: diagnose a dead end, or settle a conflict between two agents. |

Use the lowest tier that can do the job. Move one tier up only when a role fails on its tier, such as when a loop stalls. The effort level of a role comes from the skill. Do not use the highest effort level of a runtime. It costs more time than it gives back.

## Models

| Tier | Claude | GPT | Gemini |
|---|---|---|---|
| `light` | `haiku` | `luna` | `gemini-4-hydrogen` |
| `standard` | `sonnet` | `sol` | `gemini-4-hydrogen` |
| `deep` | `opus` | `sol` | `gemini-4-neon` |
| `top` | `fable` | `astra` | `gemini-4-carbon` |

The Claude and GPT cells are model names without a version. Use the latest version of the model, so a new release needs no change here. The Gemini cells are model IDs. Update them when a new model family replaces them. For GPT, the `standard` and `deep` tiers use the same model. For Gemini, the `light` and `standard` tiers use the same model.

## Rules for a skill

1. Write the tier of each role in the skill, such as "start the `loop-implementer` sub-agent (`standard` tier)".
2. If a role has no agent definition, and the runtime lets you select the model of a new sub-agent, select the model of the tier from the models table. Use the column of the model family that the runtime runs.
3. If the runtime cannot select a model or an effort level, start the sub-agent with the parent settings and continue.
4. To move a role one tier up for one run, select the model of the higher tier and the effort that the skill gives when you start the sub-agent. Do not change the agent definition.
