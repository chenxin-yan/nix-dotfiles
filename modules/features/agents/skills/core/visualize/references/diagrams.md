# Diagrams

## Choose the relationship

- **Structure:** Group related parts inside named boundaries. Use a tree only when each child has one parent.
- **Dependencies:** Say what the direction means. A dependency can point against the flow of data.
- **Process:** Use a flowchart for choices. Label branches with conditions and show where loops end. Use a sequence diagram when message order matters.
- **State:** Show states as nodes and transitions as arrows labeled with the triggering events.

## Make the path easy to follow

Give the reader a starting point. Label the handoff rather than describing entire components. For example, `Shop → Bank: request payment` and `Bank → Shop: approval` tell the reader more than `Shop uses Bank`.

Separate the overview from a detailed path if lines keep crossing. Keep unchanged elements in place across comparisons. Trace one case through the result to check direction and outcome. Mark unverified links as uncertain.
