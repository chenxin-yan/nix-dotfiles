# Stage a private review

Check the reviewer’s identity, head revision, diff lines, threads and pending drafts. Reassess changes. Never mix in or overwrite unrelated drafts.

For each PR with new feedback, use a private draft operation tied to the reviewed revision. If the tool can only publish, keep the review local.

For GitHub’s create-review API, send `commit_id`, `body` and `comments` together. Omit `event`: supplying it submits the review. For summary-only feedback, omit inline comments rather than inventing a location.

Confirm the review is pending. Check the saved summary and each comment separately. A blank submission form doesn’t prove the summary is missing. After a timeout, inspect the saved review before retrying.
