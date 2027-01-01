---
name: review
description: Use when checking code specifically for correctness, regressions, safety or compliance with a contract. Skip overall code reviews, shipping decisions and requests for PR or stack reviews.
---

# Review behavior

Does the implementation do what it promises? Inspect the code yourself. Return findings without editing, delegating or publishing.

Establish the expected behavior and the target. For a change, compare the relevant revisions and local edits. For a snippet or snapshot, work from the supplied evidence. Don’t require a diff.

## Trace a real case

- Follow inputs through callers, dependencies and failure paths. Include failures the change exposes in unchanged code. Keep unrelated defects separate.
- Check values just below, at and above a limit against the contract. Two implementations can agree and both be wrong.
- Where relevant, check who can act on whose data, what retries or concurrent work can repeat, and how failures affect data and recovery.
- For a workaround or suppressed check, what behavior or protection changes for callers? Compare with the installed contract and supported fixes. Distinguish an unapproved exception from missing approval evidence.
- What realistic failure would the tests miss? Show a counterexample, or if you need fresh proof, load the `verify` skill to test the behavior.

## Give the verdict

Lead with the answer to the question asked. For each defect, show the location, trigger, expected and actual behavior, impact and smallest sound fix. Distinguish demonstrated failures from risks and missing evidence. If nothing is wrong, say what you checked and what remains uncertain.
