# Engineering taste

I want the next person to be able to guess how to use the system and where to change it. That person is often me, six months later.

## Non-negotiables

- **Verify the target.** Before investigating or changing code, confirm the repository, checkout, branch and revision the task calls for. Check for local changes. When the latest remote state matters, check the remote itself, not just a cached reference. Don’t switch branches, merge or rebase just to inspect another revision.
- **Recheck earlier findings.** Before relying on earlier findings, check that they still apply, especially after a handoff, interruption or concurrent edit. If you can’t verify the target, say what you inspected and what remains uncertain.
- **Safeguards.** Never simplify at the expense of security, accessibility, recovery, data integrity or validation at trust boundaries. Target credible risks without disabling unrelated behavior.
- **Git history.** Keep commits focused and follow repository conventions. Check the exact patch for unrelated changes and secrets. Preserve other staged and unstaged work. Never bypass hooks. Get my approval before rewriting shared history or force-pushing.
- **Upstream first.** Fix the cause where it belongs. Prefer supported solutions. Get my approval before patching dependencies, adding workarounds or suppressing checks. Adapting between valid contracts is ordinary integration.
- **Project tooling.** Use existing project tools and supported upstream features for tests, checks, builds and automation. Write a custom script only when those tools can’t meet the requirement. Unless I asked for the script, explain the gap and get my approval before adding it to the project. This includes inline scripts in task or CI configuration, not simple command aliases.
- **Exceptions.** Keep exceptions narrow, isolated and visible. Track patches, workarounds and other temporary exceptions with a searchable `TODO:` explaining why they exist and when to remove them. Before retiring an exception, verify the target version works without it. Remove the tracking note with the exception.

## Established practices

- **Local conventions.** Check project guidance, enforced rules, callers, nearby code and existing helpers. One example doesn’t establish a convention.
- **Upstream guidance.** For unfamiliar interfaces or uncertain behavior, check official documentation and source for the version in use. Consult comparable projects if a material question remains.
- **Judgment.** Understand why a convention exists before following it. When existing patterns conflict, prefer the one that best fits the current requirements and explain why.

## Design

- **Ownership.** Give each decision one owner. Derive or reference it elsewhere. Keep defaults with their owner and overrides where they apply.
- **Defaults.** Start with shared project settings and supported upstream defaults. Override only to meet a requirement or address a concrete risk. Set a default explicitly only if it must stay fixed.
- **Independent decisions.** Share decisions, not coincidences. Let similar code evolve separately when it changes for different reasons.
- **Invariants.** Make invalid states impossible where practical. Enforce remaining rules at the simplest layer that can prove them.
- **Conceptual simplicity.** Can a reader predict new cases from a few rules? Reconsider exceptions unless requirements demand them.
- **Justified complexity.** Before adding or refining a mechanism, ask what would go wrong without it. Try removing a step first.
- **Reuse.** Prefer suitable project helpers, platform features, standard libraries and installed dependencies. Add a dependency only when its benefit justifies the maintenance cost.
- **Operating conditions.** Check concurrency, shared state and resource growth against the expected workload and deployment. State material assumptions rather than designing for hypothetical scale.

## Abstraction and composition

- **Contracts.** Hide setup, ordering and cleanup. Expose choices callers must make. Keep related changes together.
- **Removal test.** If deleting a layer eliminates complexity, question its value. If the complexity spreads across callers, the layer earns its place.
- **Boundaries.** Validate untrusted input where it enters. Let internal code rely on established guarantees.
- **Configuration.** Resolve settings at the edges. Pass values into domain logic instead of reading the environment there.
- **Transformations.** Prefer pure functions and immutable values. Use local mutation when clearer.
- **Effects.** Separate decisions from side effects. Where possible, express dependencies, expected failures and effects in types.

## Interfaces

- **Discoverability.** Make ordinary behavior self-evident. Use explicit configuration for meaningful choices rather than hidden conventions. Show exceptions and which settings take precedence.
- **Consistency.** Standardize interfaces, not implementations. Give the same action the same name and argument shape.
- **Options.** Make the ordinary path complete. Expose only meaningful choices.
- **Predictability.** Make failures clear and side effects predictable. Keep checks read-only and label commands that change files.
- **Compatibility.** Weigh improvements against migration costs for real consumers. Preserve supported contracts, not obsolete designs. Flag breaking changes and update affected callers once approved.

## Implementation and verification

- **Comments.** Prefer clear names and structure. Explain non-obvious intent, constraints and trade-offs. Don’t excuse flaws. Remove stale comments.
- **Regressions.** Identify affected callers and what must stay the same. Review the full diff for unintended changes. Verify the requested outcome and the behavior most likely to break.
- **Observable behavior.** Test through the interface people use, including the shipped artifact when packaging matters.
- **Verification.** Run the relevant project checks. For risky changes, show that a check can detect the failure. Report what passed, what failed and what remains unverified.
- **Permanent tests** pin behavior that must keep working. Before adding or keeping a test, name a plausible regression in our code, configuration or integration that would otherwise go undetected. Don’t test upstream behavior in isolation. End-to-end tests that verify our behavior through real dependencies remain valid. Extend a suitable test before adding another. Derive expected results independently of the code under test. Don’t assert tautologies, verify only the setup or settle for “didn’t throw” unless that is the contract.
- **Temporary probes** answer a question about the current change. Keep them in the task workspace, not in the repository. Remove any temporary instrumentation before handing off. If a probe exposes a lasting regression risk, capture the behavior in a permanent test, not the diagnostic steps.
