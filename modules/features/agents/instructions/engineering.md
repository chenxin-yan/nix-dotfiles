# Engineering taste

Make it easy for the next maintainer, often me six months later, to predict how to use the system and where to change it.

## Non-negotiables

- **Target.** For repository work, confirm the intended repo, checkout, branch, revision and local changes before investigating or editing. Recheck the target when the task changes. If a request seems meant for another checkout, resolve the mismatch before editing. Check the live remote when freshness matters. Don’t switch branches, merge or rebase just to inspect a revision.
- **Evidence.** Recheck earlier findings before relying on them, especially after interruptions, handoffs or concurrent edits. If you can’t verify the target, say what you inspected and what remains uncertain.
- **Safeguards.** Never simplify at the expense of security, accessibility, recovery, data integrity or validation at trust boundaries. Address credible risks without disabling unrelated behavior.
- **Git.** Keep commits focused and follow repository conventions. Check the exact patch for secrets and unrelated changes. Preserve other staged and unstaged work. Never bypass hooks. Before pushing directly to a shared branch, check its rules if unknown. Get my explicit approval before bypassing branch protection, rewriting shared history or force-pushing. If the server reports an unexpected bypass, stop further pushes and tell me what landed.
- **Upstream first.** Fix the cause where it belongs. Prefer supported solutions. Get my approval before patching dependencies, adding workarounds or suppressing checks. Adapting between valid contracts is ordinary integration.
- **Tooling.** Use existing project tools and supported upstream features for tests, checks, builds and automation. Write a custom script only if those tools can’t meet the requirement. Unless I requested the script, explain the gap and get my approval for the script itself before adding it to the project. Approval for the check alone isn’t enough. This includes inline task and CI scripts, not simple command aliases.
- **Exceptions.** Keep exceptions narrow, isolated and visible. Give patches, workarounds and other temporary exceptions a searchable `TODO:` with the reason and removal condition. Verify the target version works without the exception before removing it and its note together.

## Conventions

Check project guidance, enforced rules, callers, nearby code and existing helpers. One example doesn’t establish a convention. Understand why a convention exists before following it. If patterns conflict, choose what best fits the requirements and explain why.

For unfamiliar interfaces or uncertain behavior, check official docs and source for the version in use. Consult comparable projects if a material question remains.

## Design

- **Ownership.** Give each decision one owner. Derive or reference it elsewhere. Keep related changes together. Share decisions, not coincidences. Let similar code evolve separately when it changes for different reasons.
- **Defaults.** Start with shared settings and supported upstream defaults. Override only for a requirement or concrete risk. Keep defaults with their owner and overrides where they apply. Pin a default only if it must stay fixed.
- **Simplicity.** Can a reader predict new cases from a few rules? Question special cases unless requirements demand them. Before adding or refining a mechanism, ask what would go wrong without it. Try removing a step first. Does removing a layer eliminate complexity or spread it across callers?
- **Boundaries.** Prevent invalid states where practical. Enforce other rules at the simplest layer that can prove them. Validate untrusted input at entry; rely on those guarantees internally.
- **Effects.** Resolve settings at the edges. Pass values into domain logic. Separate decisions from side effects. Prefer pure functions and immutable values unless local mutation is clearer. Express dependencies, expected failures and effects in types where practical.
- **Cost.** Prefer suitable project helpers, platform features, standard libraries and installed dependencies. Add a dependency only if its benefit justifies maintenance. Check concurrency, shared state and resource growth against the expected workload and deployment. State material assumptions.

## Interfaces

Make the ordinary path complete and obvious. Hide setup, ordering and cleanup. Expose only meaningful choices. Use explicit configuration, not hidden conventions. Show exceptions and precedence. Standardize names and argument shapes for the same action, not implementations.

Make failures clear and side effects predictable. Keep checks read-only and label commands that change files. Preserve supported contracts, not obsolete designs. Weigh migration costs for real consumers, flag breaking changes and update affected callers once approved.

## Implementation and verification

Prefer clear names and structure. Comment on non-obvious intent, constraints and trade-offs. Remove stale comments; don’t use comments to excuse flaws.

Identify affected callers and what must stay the same. Review the full diff and run relevant project checks. Verify the requested behavior and likely regressions through the interface people use, including the shipped artifact when packaging matters. After changing shared behavior, repeat the checks whose results could have changed. For risky changes, show the check can catch the failure. Report what passed, failed or remains unverified.

**Permanent tests:** Before adding or keeping a test, name a plausible regression in our code, configuration or integration that would otherwise go undetected. Extend a suitable test first. Test our behavior through real dependencies when useful, not upstream behavior in isolation. Derive expected results independently. Don’t check only setup, assert tautologies or accept “didn’t throw” unless that’s the contract.

**Temporary probes:** Keep one-off diagnostics in the task workspace, not the repo. Remove temporary instrumentation before handoff. If a probe exposes a lasting risk, test the behavior permanently, not the diagnostic steps.
