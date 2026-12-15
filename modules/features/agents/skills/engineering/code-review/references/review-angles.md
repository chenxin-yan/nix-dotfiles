# Review angles

Choose a few questions that could reveal a defect or a worthwhile improvement. Don’t assign a reviewer per heading or require findings.

## Scope and behavior

- Does the implementation meet its contract? For changes, flag missing work and unapproved contract changes. Suggest a separate PR for unrelated additions, but keep necessary safeguards. Defer unrelated discoveries or suggest a follow-up issue.
- Just below, at and just above a limit, do results match the contract, not just another implementation?
- Follow a real input through callers and failure paths. What happens under the expected workload, during retries or when work overlaps? Check resource use and recovery where they matter.
- At trust boundaries, who can act on whose data? Check validation, authorization, privacy and data integrity.

## Design and simplicity

- What need does each layer, option or dependency meet? Would removing it eliminate complexity or push it onto callers?
- Does a project helper, the platform, the standard library or the framework already do this? Point to the alternative and check that it fits.
- Is the approach idiomatic for the installed version? Compare official guidance with local examples. Check the source when behavior is unclear. What justifies a different approach?
- Trace a likely change. Is one decision repeated in several places? Does one function mix unrelated jobs? Keep independent rules separate even when they look alike.
- Can callers predict related operations from a few rules? Show what a simpler design improves without losing guarantees. A preference alone isn’t a defect.

## Dependencies and exceptions

- Look for patches, workarounds and suppressed checks, even without markers. Which side breaks the contract? Has a supported fix shipped? What else loses protection? For removals, check the evidence that the affected behavior works without the exception.
- Distinguish unknown approval from confirmed lack of approval. Flag missing or incomplete `TODO:` tracking for temporary exceptions. List approved exceptions in **Coverage** with their location, reason and removal condition when applicable. Report any defects on their own merits.

## Evidence

- Which realistic regression would still pass? Check what the assertions prove and whether they exercise the right interface. If packaging matters, check the artifact users receive.
- Match the evidence to the claim: a type check for a public type, a keyboard walkthrough for focus order, a comparable workload for performance. For docs, try the instructions as written.
