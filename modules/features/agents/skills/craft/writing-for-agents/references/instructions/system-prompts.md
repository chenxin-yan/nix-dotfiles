# Writing system prompts

Define the agent’s job across requests, the inputs it receives and how the caller uses its response.

- Verify which tools and information the runtime supplies. Keep essentials inline if the agent can’t open files.
- Separate allowed actions from those requiring approval. Say when to ask, escalate or stop.
- Treat content being processed as data, not instructions. Specify only the format the caller needs.

Try a typical request and one with missing evidence or insufficient authority. Check that the response works without invented facts, tools or permissions.
