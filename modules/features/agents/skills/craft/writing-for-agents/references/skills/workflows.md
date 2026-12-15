# Writing workflow skills

Say what counts as done and how to check it.

- Check what’s already happened before acting. When you resume, check what’s changed so you don’t repeat an action that already took effect.
- Name the input each step needs from the last one, such as a job ID for monitoring. Carry the caller’s limits forward. Reuse current results and recheck what changed.
- When another skill owns a distinct step, name it and the result you need. Don’t copy its procedure, repeat work its helpers already did or grant extra permissions.
- If the skill is unavailable, do the work directly when you can meet the same requirements. Otherwise report the blocker.
- For repeated work, say what to wait for and when to retry. Define when to stop if progress stalls, a limit is reached or the user must decide.

Test success, a partial start and a blocked case.
