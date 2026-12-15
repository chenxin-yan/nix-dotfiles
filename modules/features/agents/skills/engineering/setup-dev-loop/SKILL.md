---
name: setup-dev-loop
description: Use when the user wants to set up or improve a repeatable way for agents to run their changes, observe real behavior and try again.
---

# Set up the development loop

Leave a way for a fresh session to change the software and see the result end to end. For a plan only, describe the gaps and how to prove the loop works, then stop.

## 1. Find what’s missing

Pick a real user action and the outcome to observe. Inspect existing instructions, commands, fixtures and tests. Reuse what works. If the loop is just hard to find, add a pointer instead of new tooling.

## 2. Fill the gaps

Find the shortest way to get edits into the running software, whether that takes a reload, rebuild or reinstall. Before reusing a service, confirm it’s ready and serving the right revision.

Exercise the real interface and inspect the outcome. For example, after saving a preference in a browser, reload and check its value. Don’t stop at a “Saved” message.

Isolate each run’s data, accounts, ports and sessions as needed. Clean up only what the run created, even on failure. Stop if testing would put shared state at risk. Keep credentials and private evidence out of version control.

Document the prerequisites and the shortest way to try an edit, inspect the evidence and reset. Use the project’s usual docs.

## 3. Prove it works

Use `verify` when available to test the documented loop from a clean start. Otherwise test it directly.

Show that the running software picks up a change. Reproduce a known failure or introduce a reversible fault in a disposable copy. Restore the working version, rebuild or reload as needed, reset test state and repeat the same action. Confirm the outcome changed for the right reason.

Report how to run it, what changed, what the runs proved and any remaining limits. If blocked, name the missing prerequisite.
