---
name: pr-review
description: Use when the user wants reviewer feedback on a pull request or stack, in chat or as pending review comments. Skip when a PR only sets the scope of another task.
---

# Review a pull request

Prepare a **pending review** for the user to edit and submit. Never publish comments, approve, request changes or submit.

## Review the requested PRs

Inspect the full stack bottom-up: each PR’s purpose, base, head, diff and discussion. Check each layer against its base, then check the combined result. Report only on the requested PRs.

Use `code-review` to coordinate independent reviewers and consolidate findings per requested PR. Pass the stack context, requirements and revisions. Run one parallel batch where supported. Reviewers never edit, delegate or post. If required reviewers are missing, mark that PR blocked. Don’t substitute a solo verdict.

## Write comments

Check all pages of threads. Raise each issue once on the PR that needs the fix. Flag inherited risks without commenting elsewhere. Suggest splitting unrelated additions; don’t block on unrelated discoveries.

- **Location:** Choose the correct file, diff side and lines. Use the summary if no line fits.
- **Content:** Give the trigger, impact and fix for one issue. Distinguish blockers, questions and suggestions. Discuss the code, not the author. Follow project conventions.
- **Proof:** Reuse the review’s evidence. Use `verify` for remaining gaps. Embed useful visuals beside the finding, outside code fences. In Markdown, use `![what happened](image-url)` for images. Where video URLs render inline, put each attachment URL alone in its own paragraph.
- **Suggestions:** Put only exact replacement lines for verified, standalone edits in a `suggestion` fence. Explain why outside it. Use prose for coordinated changes or open questions.

Start each formal review summary with a short attribution: say you’re writing on the user’s behalf and name the drafting model if known. Use the first format the field supports: a native note callout, a blockquote, or plain text. Don’t repeat it in inline comments or thread replies.

## Stage and hand off

For read-only requests, report findings only. Keep drafts local unless authorized to stage as the intended reviewer.

Use only approved, redacted media reviewers can access. Uploads require separate permission and may be public immediately. If you can’t embed safely, keep the file local and describe the result.

1. Recheck revisions, lines, threads and pending drafts. Reassess changes. Never overwrite or mix in unrelated drafts. Check what’s saved before retrying.
2. Stage one review per PR with new feedback. Use a private draft operation tied to the reviewed revision. If the tool can only submit or publish, keep the review local. For APIs where `event` submits a review, send `commit_id`, `body` and `comments` without `event`. Never guess handles.
3. Confirm the review is pending, then verify the saved summary and every comment. Check the preview or rendered body for an image or player, not just a link. Flag missing or unverified embeds.

## Report

By default, use `## PR #<number>` for each requested PR. Link the heading when possible. Combine reviewer results under these bold labels in order:

- **Recommendation:** Say what you recommend and why. Note coverage gaps, including missing reviewers.
- **Findings:** Show all verified findings, highest impact first, or say none were found in what you checked.
- **Pending comments:** Distinguish staged feedback from local drafts. Give the exact summary once, ready to paste. Don’t repeat findings. Omit if neither exists.
- **Status:** Reviewed revisions and what was staged, skipped or blocked. After staging, remind the user to check the review form and paste the summary if blank. Stop there. Only the user submits the review.
