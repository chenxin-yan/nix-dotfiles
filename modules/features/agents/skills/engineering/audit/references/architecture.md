# Architecture audit

Find where the design makes the system harder to understand, use, test or change.

Start with the area the user named. Otherwise, recent changes and recurring bugs can help you decide where to look first. Frequent edits or many small files are clues, not findings.

## Trace the design

Follow a real use case or a likely change through the system using the design, interface and verification principles in `engineering.md`. Where do you have to jump between files to understand one rule, or what would a caller have to update after a private change?

Trace related special cases back to the requirements they serve. Could one design change remove several exceptions while keeping real constraints protected?

## Show what would improve

For example, if a new shipping zone requires edits in three clients, show which rule they repeat. If only one policy file changes and the clients already use it, leave that boundary alone.

For each recommendation, show how the same task would become easier, what must still work and what the change would cost. Use a short before-and-after example when helpful. Prioritize recurring costs over cosmetic cleanup.
