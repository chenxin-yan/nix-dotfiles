---
name: pr-review
description: Use when the user wants reviewer feedback on a pull request or stack, in chat, as pending comments or by submitting a staged review. Skip when a PR only sets the scope of another task.
---

# Review a pull request

Stop at the requested result. Read-only permits requested drafts in chat, not changes on the host.

- **Review** (default): Report findings and a recommendation.
- **Draft comments:** Include the exact proposed text in chat.
- **Stage privately:** On explicit request, save and confirm a pending review as the intended reviewer. Don’t submit.
- **Submit:** Get approval for the exact review and verdict before posting. Staging is not required or implied.

## Review the requested PRs

Inspect the full stack bottom-up: each PR’s purpose, base, head, diff and discussion. Check each layer against its base, then check the combined result. Report only on the requested PRs.

Use `code-review` for each requested PR with its own independent reviewers. Pass the stack context, requirements and revisions. Run one parallel batch where supported. Reviewers never post. If required reviewers are missing, mark that PR blocked.

Check all pages of threads. Raise each issue once on the PR that needs the fix. Flag inherited risks without commenting elsewhere. Suggest splitting unrelated additions; don’t block on unrelated discoveries.

## Prepare requested comments

- **Location:** Choose the correct file, diff side and lines. Use the summary if no line fits.
- **Content:** Give the trigger, impact and fix for one issue. Distinguish blockers, questions and suggestions. Discuss the code, not the author.
- **Proof:** When an example makes a finding easier to judge, show it with the finding and include it in the draft comment. Keep the comment understandable without opening an attachment.
- **Suggestions:** Put only exact replacement lines for verified, standalone edits in a `suggestion` fence. Explain why outside it. Use prose for coordinated changes or open questions.

When attaching media to a draft comment:

@media-evidence@

Start each formal review summary with a short attribution. Omit it from inline comments and replies.

@attribution@

Read [Stage a private review](references/staging.md) before staging or checking a pending review, including plans and dry runs. If private staging is unavailable, keep the draft local.

## Report

Make each finding understandable without opening the diff or draft. Explain the relevant behavior, what triggers the problem, why it matters and how to fix it. Use a small example when helpful.

By default, use `## PR #<number>` for each requested PR. Link the heading when possible. Combine reviewer results under these bold labels in order:

- **Recommendation:** Say what you recommend and why, or mark the PR blocked without a verdict if required reviewers are missing. Note other coverage gaps.
- **Findings:** Show all verified findings, highest impact first, or say none were found in what you checked.
- **Pending comments:** Distinguish staged feedback from local drafts. Show or link the exact summary and inline comments so the user can edit them. Don’t repeat findings. Omit if neither exists.
- **Status:** Reviewed revisions and what was staged, skipped or blocked.

## Submit only when requested

If the user requested submission but hasn’t approved the final review, show the exact text and ask once, naming each ready PR and proposed verdict. “Post it” after seeing the draft and verdict is enough. Edits alone aren’t approval.

Before posting, reread the draft with the user’s edits and recheck the head, threads and pending reviews. If the head moved since review or the draft changed after approval, reassess and ask again. Submit once as the intended reviewer, reusing the matching pending review. Verify the verdict, summary and comments before linking the review or retrying.
