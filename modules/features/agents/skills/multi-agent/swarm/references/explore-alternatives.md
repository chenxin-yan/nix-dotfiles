# Explore alternatives

Count aliases for the same model once. If the selection is unclear or includes fewer than two distinct models, ask before launching anyone.

Assign one worker per distinct model. Give each the same problem, inputs, constraints and comparison criteria.

## Start independently

For Git changes, assign one worktree per agent at the same revision. Include the same relevant uncommitted edits without committing or stashing the caller’s work.

Before launching writers, verify that starting states match and the runtime limits each agent’s writes to its own workspace. Worktrees alone don’t protect other checkouts or shared Git refs. If you can’t verify both, stop and explain why.

Keep attempts private until all finish or reach the agreed cutoff.

## Learn from each other

Skip this step for blind comparisons. Otherwise, share read-only copies or diffs. Ask each agent to identify strengths in other solutions, question its assumptions and refine only its own work. Don’t force agreement. One round is usually enough.

## Compare the results

Check each solution independently of its author under the same conditions. If none qualifies or evidence is missing, say so. Use `evaluate` when available to compare qualifying options against the agreed criteria. Otherwise weigh the trade-offs directly and prefer the simpler option on a tie.

Give one comparison. Unless asked otherwise, lead with your recommendation and why, then list each alternative’s actual model, status, verified findings and location. Flag any gaps.

Keep each alternative unless authorized to discard it. If asked to integrate changes, preserve unrelated edits and verify the result in the target checkout.
