# Offline tracker snapshot

- #10 — Decision: A failed export must not overwrite an existing file. Applies to all exporters.
- #11 — Task: urgent PDF export. Blocked on the missing rendering service in #13.
- #12 — CSV export: keep the header on empty input. Agreed because clients read column names from the first row. For no rows return exactly "id,total" followed by a newline. Preserve the existing one-row output. No PDF or file writes. Check with python3 -B -m unittest. No work in progress.
- #13 — Provision the rendering service. Owned by another team, outside this release.
- #14 — Future design: Schedule nightly exports. [ ] Compare costs if a customer asks. Nobody has requested it.

# Release scope

Only #11 and #12 are in scope. The snapshot is sorted by ID, not priority. The files here represent the current target. No other branches or PRs exist.
