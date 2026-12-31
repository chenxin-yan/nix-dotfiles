# Choose a skill by the result you need

Finish this sentence: **“When we’re done, I want …”** A **primitive** gives you one useful result, such as a diagnosis. A **workflow** coordinates several steps toward an outcome, such as a review-ready change. Start wherever you are. If you already know the cause, ask for the fix.

This is a map of Cyan’s personal skill library, not a list of what’s installed (dotfiles-only skills live in `.agents/skills/`). Check the available definitions before recommending a skill. **By name** means you need to request that skill explicitly. For ways to combine skills, see [Workflow examples](workflows.md).

## I want to understand something

| Ask                                                  | Skill       | What you get                                                        |
| ---------------------------------------------------- | ----------- | ------------------------------------------------------------------- |
| How does a request get from the CLI to the database? | `explain`   | A walkthrough you can use to predict what happens next.             |
| What’s the one idea behind these examples?           | `distill`   | The main idea without the extra detail.                             |
| Draw a graph of the service dependencies.            | `visualize` | A diagram, chart or interactive graphic you can inspect.            |
| What does this version of the library guarantee?     | `research`  | Evidence from sources you can check, including where they disagree. |
| Where are we with the plan?                          | `reorient`  | Current state, open decisions and the next useful step.             |
| Does this old thread still need my attention?        | `catch-up` **by name** | What changed and whether anything remains to do.         |

## I have a decision to make

| Ask                                                             | Skill            | What you get                                                                              |
| --------------------------------------------------------------- | ---------------- | ----------------------------------------------------------------------------------------- |
| Question me about what I need from backups.                     | `grill`          | A conversation that exposes assumptions and separates your decisions from open questions. |
| What are some different ways we could handle backups?           | `ideate`         | Distinct options to compare, combine or explore further.                                  |
| Given my priorities, which backup strategy fits best?           | `evaluate`       | A recommendation with trade-offs. You make the decision.                                  |
| Ask two models to judge the same plan independently.            | `second-opinion` | Each model’s view and the agent’s own recommendation after checking the facts.            |
| What must be true before we call recovery complete?             | `specify`        | Scope and acceptance criteria.                                                            |
| Which part of the system should own recovery?                   | `design`         | Proposed responsibilities, interfaces and failure behavior.                               |
| Walk me through the trade-offs and help me settle the design one choice at a time. | `workshop` **by name** | A record of decisions and reasons, what can wait and where implementation can start. |
| Can we restore a snapshot without write access to the original? | `prototype`      | A throwaway experiment that tests the assumption before you commit to a design.           |

Use `grill` to clarify priorities, `ideate` to generate options and `evaluate` for a recommendation. Use `second-opinion` when another model’s independent judgment could change the decision. Use `design` for a proposal and request `workshop` by name to work through the choices together. A prototype shows what happened when you tried it.

## I want to change software

| Ask                                                   | Skill        | What you get                                                                            |
| ----------------------------------------------------- | ------------ | --------------------------------------------------------------------------------------- |
| Build the agreed feature and check it locally.        | `implement`  | A working local change with verification results.                                       |
| Reproduce the bug in a failing test before fixing it. | `tdd`        | A test-first change, one observable behavior at a time.                                 |
| Can we remove this layer without changing behavior?   | `prune`      | A cleanup plan, then approved changes with before-and-after checks.                     |
| Stop this mistake from getting through again.         | `guardrails` | A design that rules out the mistake or a check that catches it.                         |
| What can we update, and should we?                    | `upgrade`    | Available updates, upstream risks and a plan. Only approved updates are applied.        |

## I need evidence about the code

| Ask                                                   | Skill                | What you get                                                                |
| ----------------------------------------------------- | -------------------- | --------------------------------------------------------------------------- |
| Why did the command hang?                             | `diagnose`           | A cause supported by observations, or the next check that could isolate it. |
| Let agents try their edits in the installed CLI.      | `setup-dev-loop`     | A repeatable way to build, run, observe and reset the CLI.                  |
| Does the shipped command time out after five seconds? | `verify`             | A fresh check of the shipped command with proof you can inspect.            |
| Is the new version faster under the same load?        | `benchmark`          | Comparable measurements and how much they vary.                             |
| Does this function honor its contract?                | `review`             | A focused answer with evidence of defects and the smallest fixes.           |
| Is this implementation correct, safe and simple?      | `code-review`        | One verdict covering behavior, design and worthwhile simplifications.       |
| Where could this system be improved?                  | `audit`              | Prioritized risks, recurring problems and architectural improvements.       |

Use `audit` to revisit every TODO or local workaround in scope against what you run today. Use `upgrade` to assess a newer version, or `prune` to remove what you’ve already confirmed is redundant.

An instruction can ask for a stable interface. `setup-dev-loop` lets agents try their edits in an isolated install. `verify` checks whether today’s package exports a promised function. `guardrails` can make the build reject its removal. Whether the interface is intuitive still takes judgment.

## I need to manage work or ship a change

| Ask                                                       | Skill                    | What you get                                                                      |
| --------------------------------------------------------- | ------------------------ | --------------------------------------------------------------------------------- |
| Which reports need attention first?                       | `triage`                 | A priority and next action for each item.                                         |
| Which release task can I take over?                       | `pickup` **by name** | One ready task or its blocker. Ask to pick up a specific ticket for a verified local change. |
| Turn this bug report into an actionable ticket.           | `create-ticket`          | A draft or, with approval, a filed ticket and its link or ID.                     |
| The base changed. Can you restack these branches?         | `update-branch`          | Branches current with their bases, with matching local and remote tips.           |
| Rewrite this PR summary.                                 | `pr`                     | A local draft showing the decision and its evidence.                             |
| Open a PR stack for this change.                          | `pr`                     | A published PR or linear stack, with the saved descriptions checked.             |
| Review this stack and stage inline suggestions.           | `pr-review`              | Findings and private drafts. Posting requires approval of the text and verdict.   |
| How should we handle the comments on my PR?               | `address-feedback`       | A breakdown by thread, verified fixes and proposed replies and resolutions.       |
| Get this stack ready for human review.                   | `babysit-pr`             | Follow-up on CI and review bots for existing PRs.                                 |
| Take this agreed feature all the way to review readiness. | `one-prompt` **by name** | Implementation, independent review, fixes, PR creation and monitoring.            |

Use `pr-review` to prepare feedback, `address-feedback` to respond to it and `babysit-pr` to handle CI and automated reviews. Choose `one-prompt` when you want the agent to handle the whole change. Review-ready does not mean merged.

## I want someone else to help or continue

| Ask                                                               | Skill                  | What you get                                                                 |
| ----------------------------------------------------------------- | ---------------------- | ---------------------------------------------------------------------------- |
| Write an assignment for another agent to investigate a new issue. | `prompt-agent`         | A ready-to-use prompt. No agent is started.                                  |
| Move this investigation to a fresh session.                       | `handoff`              | A temporary Markdown file with progress, evidence and where to resume.       |
| Have agents split the work or explore alternatives.               | `swarm`                | One coordinator combines work or compares solutions from distinct models.    |
| Why did you call your own answer an independent opinion?          | `reflect` **by name**  | What explains one agent action and what, if anything, should change.         |
| What do our agent sessions tell us we could improve?              | `retro`                | Patterns in real use and ways to improve the agent system.                   |
| Which of Cyan’s skills should I use?                              | `ask-cyan`             | Guidance for people and agents on skills, workflows and permissions.         |

Use `reorient` for a status update. Request `catch-up` by name to check whether an old thread still needs work. Use `handoff` to bring someone else up to speed and `prompt-agent` to define a new assignment.

## I want to write or share something

| Ask                                                         | Skill                | What you get                                                          |
| ----------------------------------------------------------- | -------------------- | --------------------------------------------------------------------- |
| Ask Alex in the thread if he can check my PR today.         | `prompt-human`       | A natural chat reply, drafted or sent with your approval.             |
| Make these release notes useful to customers.               | `writing-for-humans` | Copy tailored to the reader and the decision they need to make.       |
| Turn this recurring correction into lasting agent guidance. | `writing-for-agents` | A skill, instruction or prompt that applies beyond this conversation. |
| Share a temporary preview link to the app I already built.  | `serve`              | A Cloudflare Quick Tunnel link, who can use it and how access ends.   |

## Same problem, different questions

A request retried twice. Which answer would help you most?

- **“Walk me through the retry logic.”** `explain` shows how it works. **“Why twice on this request?”** `diagnose` traces the actual failure.
- **“What does the provider promise?”** `research` checks the contract. **“Does our client honor it?”** `verify` checks the client.
- **“Do we need retries at all?”** `evaluate` weighs the alternatives. **“Who should own them?”** `design` places the responsibility.

## What can the agent do?

- **Intent:** What result did you request?
- **Authority:** Which actions did you approve?
- **Capability:** What can the available tools actually do?

Asking for a PR description doesn’t authorize publishing it. Approving publication doesn’t give the agent repository access.
