# Verify a skill

Adapted from Anthropic’s `skill-creator`.

## Review checklist

Check the name, trigger, references, inputs, output, permissions and stopping conditions. Could an agent tell how to apply a non-obvious rule in a new case? Flag missing files, secrets and assumptions about the author’s session. For review only, don’t edit or run trials.

## Check a change

Use a realistic request that would expose the failure you’re trying to prevent. Keep trials temporary. Use a fresh session and disposable workspace without real credentials, private history or live destinations. If you can’t enforce those limits, report the gap.

- **Selection:** With similar skills visible, try a natural request and a near-miss without preloading the skill. Allow only catalog and skill reads. Check what loaded and stop before execution. For a by-name skill, check explicit invocation instead.
- **Behavior:** Load the skill as shipped. Check the result, tool calls and side effects against the request, including where the agent should stop. For a workflow, check the handoff and what happens if a step is blocked.

When the benefit is unclear, compare with the previous version or ordinary prompting under the same conditions. Prefer the simpler option on a tie. Report what you observed and what remains unverified.
