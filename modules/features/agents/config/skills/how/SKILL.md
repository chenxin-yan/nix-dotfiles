---
name: how
description: Explain how a subsystem works, trace a runtime flow, identify which layer owns a change, or critique its architecture.
---

# Explain a subsystem

State your interpretation if scope is ambiguous. Explain first. Add a
critique only when the user asks for issues or improvements.

## Choose the path

Use fresh, read-only agents with configured models when delegation is
allowed. Pass the original question and the relevant sections below.
Otherwise follow the same steps directly.

- **Narrow question** (default): one `scout` traces and explains in one pass.
- **Cross-cutting question**: split the work into 2–4 distinct traces
  (e.g. state, request handling, configuration). Run one `scout` per trace
  in parallel. Give all findings to one `delegate` to explain.

## Trace

Start at the trigger and follow real calls and type definitions to the
observable effect. For each step, identify what runs, what data changes
and which boundary it crosses. Return the key components and their roles,
ordered flow, files read, surprises and gaps. Cite symbols and `path:line`.
Mark any link you couldn't trace.

## Explain

Merge overlaps and check conflicting claims against source. Write for an
engineer new to this area. Keep only sections that answer the question:

- **Overview:** answer directly and explain the purpose. For placement
  questions, name the owning layer and the contract that puts it there.
- **Flow:** define key concepts as they appear. Name the functions, data
  and decisions in order. Use prose; add ASCII or Mermaid if it clarifies
  interactions across components.
- **Where to look:** point to the few files needed to start working here.
- **Gotchas:** explain surprising constraints and flag remaining unknowns.

Verify the explanation and present it with light edits for clarity.

## Critique on request

Check the code through three lenses. When delegating, give three parallel
`reviewer` agents the explanation, relevant paths and one lens each:

1. **Boundaries and data:** do types match runtime values and access patterns?
   Where do validation and errors belong? Can the parts be tested in isolation?
2. **Abstraction and complexity:** what changes together? Which layers hide
   real complexity, and which add coupling or mix policy with wiring?
3. **Evolution and consistency:** what would a likely next change touch?
   Are legacy paths or departures from local patterns still justified?

For each architectural finding, name the components, cite the dependency
or code and show a concrete cost. Rate it structural (blocks change),
concern (adds friction) or observation (a trade-off to watch). An empty
review is fine.

Weigh the evidence yourself. After the explanation, group findings by
**Act on** (worth fixing now), **Consider** (uncertain payoff), **Noted**
(low priority) or **Dismissed** (unsupported or stylistic). Explain why.
