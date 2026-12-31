# Diagrams

- Use a tree only when each child has one parent. Group related parts inside named boundaries.
- State what arrow direction means; a dependency can point against the flow of data.
- Give the reader a starting point and label the handoff rather than generic relationships (e.g., `Shop → Bank: request payment` and `Bank → Shop: approval` instead of `Shop uses Bank`).
- Separate an overview from a detailed path if lines keep crossing. Trace one case through the result to verify direction and outcome.
