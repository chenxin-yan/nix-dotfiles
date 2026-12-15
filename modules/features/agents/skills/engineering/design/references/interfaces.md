# Designing interfaces

Read the example from the perspective of a first-time caller. What would they have to look up, repeat or remember?

## Try the ordinary case, then combine features

Suppose a client offers `clientWithRetries()` and `clientWithLogging()`. What should someone call when they need both?

```ts
const plain = client();
const resilient = client({ retry: retryTwice });
const traced = client({ retry: retryTwice, onAttempt: logAttempt });
```

This sketch keeps one way to create a client. Callers supply the behavior they need. Now test the name: if the first attempt times out and the second succeeds, `onAttempt` should run twice. If it runs once per request, the name promises the wrong thing.

## Check the fit

- **Names and defaults:** Compare related calls side by side. Do the same words, argument shapes and defaults mean the same thing? Question a convention that makes the call confusing. Keep distinct operations separate when their effects or permissions differ.
- **Mistakes:** Derive what you can from the caller’s existing declarations. Use types or validation to rule out invalid combinations. Could mutating an input or result accidentally change stored state? Show where bad input is caught and how callers recover.
- **Composition:** Can each part work alone? If order matters, who controls it? Keep rules that only one integration needs in that integration.
- **Cost:** What must callers install, load or run for features they don’t use? Check type inference, compatibility and performance claims in a real project that uses the API.
