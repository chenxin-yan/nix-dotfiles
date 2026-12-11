---
name: explore-repo
description: Check installed dependency source before using an unfamiliar API, explaining library internals, or debugging dependency behavior.
---

# Explore a dependency

## Match the installed version

Identify the package and check its repository metadata. If a fork, rename
or monorepo makes the source ambiguous, ask before cloning.

For JS/TS, run [setup-source.sh](scripts/setup-source.sh) from the project
root. Brackets mark optional arguments:

```text
bash <skill-dir>/scripts/setup-source.sh <package-name> [repo-url] [--ref <git-ref>]
```

The helper matches tags against `node_modules` and caches the checkout in
Git-excluded `.agent-sources/`. Look for the status after any warnings or
clone output:

- `READY`: use the reported path and ref.
- `ASK_REPO`: ask for the URL and rerun with it as the second argument.
- `ASK_REF`: show nearby tags and ask which `--ref` to use. Never assume main.
- `CONFLICT`: report the mismatched origin or local edits. Leave the cache intact.

If source is unavailable, use version-matched official docs or web search
and say what you couldn't verify.

## Trace one fact at a time

Delegate focused, read-only traces to scouts when authorized. Give each the
checkout path and one question. Otherwise trace directly. Follow the actual
implementation through the relevant signatures, defaults, returns, errors
and edge cases. Never edit the checkout.

Verify findings against the code. Cite the version or chosen ref and
`file:line` for each answer. Flag version mismatches and unresolved gaps.
