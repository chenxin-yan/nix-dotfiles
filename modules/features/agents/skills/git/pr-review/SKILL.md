---
name: pr-review
description: Use when the user wants reviewer feedback on a pull request or stack, in chat or as pending review comments. Skip when a PR only sets the scope of another task.
---

# Review a pull request

Prepare an editable review. For read-only or draft-only requests, stop after reporting.

## Review the requested PRs

Inspect the full stack bottom-up: each PR’s purpose, base, head, diff and discussion. Check each layer against its base, then check the combined result. Report only on the requested PRs.

Use `code-review` for each requested PR with its own independent reviewers. Pass the stack context, requirements and revisions. Run one parallel batch where supported. Reviewers never post. If required reviewers are missing, mark that PR blocked.

## Write comments

Check all pages of threads. Raise each issue once on the PR that needs the fix. Flag inherited risks without commenting elsewhere. Suggest splitting unrelated additions; don’t block on unrelated discoveries.

- **Location:** Choose the correct file, diff side and lines. Use the summary if no line fits.
- **Content:** Give the trigger, impact and fix for one issue. Distinguish blockers, questions and suggestions. Discuss the code, not the author.
- **Proof:** Reuse the review’s evidence. Use `verify` for remaining gaps.
- **Suggestions:** Put only exact replacement lines for verified, standalone edits in a `suggestion` fence. Explain why outside it. Use prose for coordinated changes or open questions.

Start each formal review summary with a short attribution. Omit it from inline comments and replies.

@attribution@

## Prepare the draft

For read-only requests, report findings only. Keep all drafts local unless authorized to stage them as the intended reviewer.

Read [Stage a private review](references/staging.md) before staging or checking a pending review, including plans and dry runs. Staging never authorizes submission.

@media-evidence@

## Report

Assume the user hasn’t read the diff or worked with the affected code. Briefly explain what each PR changes and how it works. Make each finding understandable without opening the diff or draft: explain what the code should do, what triggers the problem, why it matters and how to fix it. Use a small example when it helps. Keep inline comments concise.

By default, use `## PR #<number>` for each requested PR. Link the heading when possible. Combine reviewer results under these bold labels in order:

- **Recommendation:** Say what you recommend and why. Note coverage gaps, including missing reviewers.
- **Findings:** Show all verified findings, highest impact first, or say none were found in what you checked.
- **Pending comments:** Distinguish staged feedback from local drafts. Show or link the exact summary and inline comments so the user can edit them. Don’t repeat findings. Omit if neither exists.
- **Status:** Reviewed revisions and what was staged, skipped or blocked.

## Ask before posting

End with one question naming each ready PR, the draft and the proposed verdict. For example: “Post the summary and six inline comments on #42 as **Request changes**, or would you like edits first?”

Wait for explicit approval. “Post it” authorizes the stated verdict. Edits alone don’t authorize submission. Show revisions and ask again unless the user authorized posting those exact edits.

Before posting, reread the draft with the user’s edits and recheck the head, threads and pending reviews. If the head moved since review or the draft changed after approval, reassess and ask again. Submit once as the intended reviewer, reusing the matching pending review. Verify the verdict, summary and comments before linking the review or retrying.
