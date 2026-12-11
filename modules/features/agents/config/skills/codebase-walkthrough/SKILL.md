---
name: codebase-walkthrough
description: Map a codebase or run a resumable, dependency-first guided tour.
disable-model-invocation: true
---

# Codebase walkthrough

Clarify the goal, familiarity, depth and scope if needed. Choose one route:

- **Map only:** present the map, offer a tour and stop. Create no files.
- **Fresh tour:** map, propose a plan and wait for approval before saving
  progress or teaching Part 1.
- **Resume:** load progress and check for drift before continuing.

For tours, look for `WALKTHROUGH.md` at the repo root and in `docs/`.
Ask which to use if both exist. Ask before replacing existing progress.
Create new files only at the root.

## Map and plan

Cite files you read. Cover what the project produces, how to build, run
and test it, and the entry point for each mode. Give each important
package one line and flag generated or vendored areas to skip. Trace the
main flow and dependency direction across 3–7 core subsystems. Add a small
ASCII diagram if useful.

For a fresh tour, order foundations before consumers. For each part, name
one package or subsystem, its purpose, scope paths, why it comes next and
rough size (small, medium or large).

## Teach one part per response

1. Explain its purpose and the 1–3 ideas that make the code predictable.
2. Give a reading order with symbols and current `path:line` pointers.
3. Trace one input through the core logic. Summarize glue; highlight callers,
   contracts, dependencies, invariants and surprises.
4. Ask 2–3 questions to check understanding. Save progress and stop.

Address follow-ups and misunderstandings before advancing. After the last
check, mark resolved questions and replace handoff notes with a one-page
system summary.

## Save progress

Keep a compact record, not a transcript. Update it on plan approval, after
each part or drift briefing, and whenever feedback changes the plan or lesson.

- **State:** date, full HEAD SHA and dirty paths.
- **Tour contract and map:** goal, familiarity, depth, scope, exclusions and current map.
- **Plan:** ordered checklist with the next part marked current.
- **Part logs:** baseline SHA when taught, scope paths, key files, core ideas,
  corrections, decisions and open questions.
- **Handoff:** preferences, pending checks, plan changes and dirty paths to revisit.

## Check for drift

On every resume and whenever the worktree changes between parts:

1. Compare each covered part's baseline to the worktree, including renames,
   staged, unstaged and untracked files. Check scope paths and dependencies.
   Recheck recorded dirty paths until committed or reverted.
2. Re-read affected or uncertain parts. Briefly explain what moved, changed
   behavior or invalidated an earlier explanation. List unaffected parts once.
3. Update affected logs and baselines to HEAD. Refresh changed source for
   the next part before teaching it.

Without Git history, explain the limitation, ask what changed and re-read
those areas before continuing.
