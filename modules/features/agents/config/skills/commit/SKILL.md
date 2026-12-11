---
name: commit
description: Create local Conventional Commits when the user asks to commit changes or save progress in Git.
---

# Commit

1. Check `git status` and `git diff HEAD`. Inspect relevant untracked files too.
   Use any text after the skill name as a scope hint; base the message on
   the diff. If nothing applies, say so and stop.
2. Group the session's changes by purpose. Ask if scope or grouping is
   unclear. Leave unrelated work untouched, including staged changes.
   Exclude suspected credentials and warn the user.
3. For each group, stage only its changes and review `git diff --cached`.
   If the index includes unrelated work or secrets, stop before committing.
4. Run `git commit` with the message below. If a hook fails, read its output,
   fix the cause and recheck the diff before retrying. Never bypass hooks,
   amend, force or push.
5. Check `git status` and report the commits and anything left over.

## Message

Match scope and phrasing to `git log --oneline -10`. Use `type(scope): subject`
with `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `chore`, `build`, `ci` or `style`.

After a blank line, explain what changed and why. Omit the body only for
obvious edits like typos. Add applicable footers: `Fixes #N`, `Closes #N`,
`BREAKING CHANGE: <description>` or `Co-authored-by: Name <email>`.
