# Writing workflow skills

A workflow defines the required steps, how their results fit together and how to check completion. Each helper owns how it produces its result.

- Check what already took effect before acting or resuming. Reuse current results and recheck what changed.
- State what passes between steps, such as a job ID for monitoring. Carry the caller’s limits forward.
- When a skill owns a step, name it and the result you need. Don’t copy its procedure or repeat its work.
- Assume bundled skills are available. For optional helpers, explain how to meet the same requirements without them or when to report a blocker.
- For repeated work, say what to wait for and when to retry. Define when to stop if progress stalls, a limit is reached or the user must decide.

Test success, a partial start and a blocked case.
