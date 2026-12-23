# Writing workflow skills

A workflow defines the required steps, how their results fit together and how to check completion. Each helper owns how it produces its result.

- Check what’s already happened before acting. When you resume, check what’s changed so you don’t repeat an action that already took effect.
- Name the input each step needs from the last one, such as a job ID for monitoring. Carry the caller’s limits forward. Reuse current results and recheck what changed.
- When another skill owns a step, name it and the result you need. Don’t copy its procedure, repeat its work or grant extra permissions.
- Assume bundled skills are present. For an optional helper, say how to meet the same requirements without it or when to report a blocker.
- For repeated work, say what to wait for and when to retry. Define when to stop if progress stalls, a limit is reached or the user must decide.

Test success, a partial start and a blocked case.
