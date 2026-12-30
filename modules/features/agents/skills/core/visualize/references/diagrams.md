# Diagrams

## Choose the relationship

- **Structure:** Group related parts inside named boundaries. Use a tree only when each child has one parent.
- **Dependencies:** Say what the direction means. A dependency can point against the flow of data.
- **Process:** Use a flowchart for choices. Label branches with conditions and show where loops end. Use a sequence diagram when message order matters.
- **State:** Show states as nodes and transitions as arrows labeled with the triggering events.

## Make the path easy to follow

Give the reader a starting point. Label the handoff rather than describing entire components. For example, `Shop → Bank: request payment` and `Bank → Shop: approval` tell the reader more than `Shop uses Bank`.

Separate the overview from a detailed path if lines keep crossing. Trace one case through the result to check direction and outcome. Mark unverified links as uncertain.

## Markdown diagrams

When the destination renders Mermaid, use a fenced `mermaid` block. Check the syntax against the supported version. A local preview verifies the layout, not that the host rendered it.

These illustrations answer different questions about the same export. Choose the one the reader needs.

**Why didn’t the file appear?** A sequence shows that cancellation reached the service before the result.

```mermaid
sequenceDiagram
    Client->>Service: Cancel export
    Service-->>Client: Canceled
    Worker->>Service: Deliver file
    Note over Service: Discard late result
```

**When can I cancel?** A state diagram shows the alternatives. A completed export cannot transition to canceled.

```mermaid
stateDiagram-v2
    Queued --> Running: Start
    Queued --> Canceled: Cancel
    Running --> Canceled: Cancel
    Running --> Complete: Publish
```
