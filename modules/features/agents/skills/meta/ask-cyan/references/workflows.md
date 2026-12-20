# Common workflows in Cyan’s skill library

Start with the result you still need. **→** means one result can inform the next step, not that both skills must run. Check the available definitions before recommending a path.

## “I’m new to this codebase.”

- **Big picture or guided tour:** `explain` how the parts fit together, at your pace.
- **One behavior:** `explain` a real request with a call tree or before-and-after values.
- **Too much detail:** `distill` the core idea.
- **Graphical overview:** `visualize` the connections in a diagram.
- **Set up local development:** `setup-dev-loop` lets agents run their changes, observe the result and try again. For proof of one change, use `verify`.

## “Help me design this as I learn.”

- **Decide together:** Request `workshop` by name: “Use workshop to design the retry API with me. I know TypeScript but not delivery guarantees.” For a proposal alone, ask for `design`.
- **Resume:** Bring the decision record. Start with the first open choice that could change what you build.
- **Turn decisions into tickets:** Ask for drafts during the workshop or give settled decisions directly to `create-ticket`. Agreeing on the design doesn't approve publication.

## “Build this feature.”

- **Unclear requirements:** `grill` → `specify` the agreed behavior.
- **Uncertain approach:** `research` → `evaluate` the alternatives.
- **Unproven assumption:** `prototype` the smallest experiment that could settle it.
- **Clear scope:** `implement` a verified local change. For test-first work, use `tdd`.

## “This got slower.”

- **Unknown cause:** `diagnose` the bottleneck.
- **Known cause:** `implement` the fix → `verify` the affected behavior.
- **Claimed speedup:** `benchmark` both versions on the same workload and check that they did equivalent work.

## “Sort out this backlog.”

- **Mixed issues and PRs:** `triage` groups related work by urgency and recommends a next action for each item. A proposed fix doesn’t close an incident.
- **New ticket:** `create-ticket` reuses your spec. When requirements need defining, it uses `specify` and returns one ticket. Approve the destination and wording before filing.

## “Get this ready for review.”

- **Review the implementation:** `code-review` for regressions, unnecessary complexity and idiomatic use of the framework.
- **Sync a branch or stack:** `update-branch` updates parents first and checks local tips against the live remote. A direct request covers necessary rewrites protected by exact leases. Say “local only” to skip pushing. A helper call adds no permissions.
- **Draft or open PRs:** `open-pr` uses a linear stack when asked or when one PR would be hard to review. Each PR after the first targets the previous branch. It reuses current proof and calls `verify` for gaps.
- **Review an open PR or stack:** `pr-review` checks the whole stack. Each requested PR gets its own reviewers and one summary. It can stage a private draft with permission. You can edit it and submit it yourself or authorize the agent to post it with the proposed verdict.
- **Handle feedback you received:** `address-feedback` checks the whole stack, triages comments on the requested PRs and verifies clear fixes locally. One approval covers the proposed commits, branch updates, pushes, replies and resolutions.
- **Get existing PRs ready for human review:** `babysit-pr` follows CI and review bots. Unlike watching, an explicit babysitting request authorizes verified in-scope fixes, commits and ordinary pushes. Handle human comments separately with `address-feedback`.
- **Deliver a change for human review:** request `one-prompt` by name. It adds implementation, independent review and delegated PR publication at the agreed destination before babysitting. It stops before human review or merge.

## “Which kind of review do I need?”

Choose the question and scope separately. Each of these can cover a function, a PR or a whole codebase.

- **Is this ready?** `code-review` uses `swarm` for independent reviews unless you ask for a solo review. You get one read-only assessment of correctness, design and simplicity.
- **Does this work as promised?** `review` checks correctness and safety directly, without launching other reviewers.
- **Can you demonstrate it?** `verify` tests a specific claim through the real interface.
- **Which risks matter most?** `audit` looks for gaps, patterns and underlying causes.
- **What can we simplify?** `prune` proposes cleanup and separates optional refactors. It applies only approved changes and checks that behavior stays the same.
- **Recurring mistake:** `guardrails` to remove the cause or catch it automatically.

## “Can we drop these workarounds?”

- **Not sure what still applies:** ask `audit` to revisit all TODOs and patches against the installed versions.
- **The fix shipped in a newer version:** `upgrade` to assess that release before adopting it.
- **Already verified without the workaround:** use `prune` to propose removing the exception and its TODO together.

## “Write this up.”

- **For people:** `prompt-human` for a chat message or reply, `writing-for-humans` for a standalone piece such as an announcement or guide.
- **For an agent:** `prompt-agent` for one assignment or `writing-for-agents` for lasting instructions.
- **Destination:** Choose separately. A draft in chat isn’t permission to publish.

## “Where do we go from here?”

- **Explain where we are:** `reorient`.
- **Check whether an old thread still needs work:** request `catch-up` by name. It checks what changed before using `reorient` for a short recap. It doesn’t sync branches or resume work.
- **Someone else will continue:** `handoff`.
- **Understand one agent action:** request `reflect` by name.
- **Improve the agent system:** `retro` to learn from session history across the harnesses and machines you choose.
