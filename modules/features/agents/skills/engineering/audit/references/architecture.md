# Architecture audit

Find where the design makes the system harder to understand, use, test or change.

Start with the area the user named. Otherwise, recent changes and recurring bugs can help you decide where to look first. Frequent edits or many small files are clues, not findings.

## Trace the design

Follow a real use case or a likely change through the system. Where do you have to jump between files to understand one rule?

- **Hidden dependencies:** Which parts must change together but have no visible link? Look for duplicated decisions, shared state, repeated setup and assumptions about call order.
- **Unnecessary dependencies:** Could parts that change for different reasons work independently? Trace what a caller would have to update after a private implementation change.
- **Abstraction:** What must callers know about the implementation? If you removed a layer, would the complexity disappear or spread to callers?
- **Consistency:** Can someone familiar with one operation predict how a related one works?
- **Testability:** Can a test through the caller’s interface catch mistakes in how the parts work together?

Trace related special cases back to the requirements they serve. Could one design change remove several exceptions? Check which ones still protect real constraints.

## Show what would improve

For example, if a new shipping zone requires edits in three clients, show which rule they repeat. If only one policy file changes and the clients already use it, leave that boundary alone.

For each recommendation, show how the same task would become easier, what must still work and what the change would cost. Use a short before-and-after example when helpful. Prioritize recurring costs over cosmetic cleanup.
