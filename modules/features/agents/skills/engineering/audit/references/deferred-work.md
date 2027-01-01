# Revisit deferred work

Check every item in scope, not just a sample.

- Look for `TODO`, `FIXME` and any markers the project defines. Respect narrower requests and ignore unrelated mentions. For a workaround audit, also inspect patch registrations, overrides and suppressions for unmarked exceptions. Distinguish temporary fixes from intentional customization and ordinary adapters.
- Check each item’s justification against current behavior and the version in use. For exceptions, check approval and removal conditions. Flag postponed work that doesn’t say when to reconsider it. A deliberate limit isn’t necessarily a workaround.
- Before recommending removal, confirm behavior without the exception. If proof is missing, load the `verify` skill to gather it. If you can’t safely test it within the user’s limits, mark it unverified.
- In **Findings**, list each item once, including those to keep. Give its location, evidence and next action: fix or retire now, upgrade first, keep, already resolved or unverified. Flag missing or incomplete `TODO:` tracking for temporary exceptions, even if another marker exists.
- Use **Recommendations** for proposed changes, not a second inventory.
