---
name: create-ticket
description: Use when the user wants to draft or file a ticket, issue, bug report or work item.
---

# Create a ticket

Make the ticket understandable without this conversation. Drafting doesn’t authorize filing.

## 1. Check existing work

Reuse drafts, specifications and agreed decisions. Keep unrelated concerns separate. If asked to file, search the destination for existing reports or fixes first. If there’s a match, suggest what to add there instead. If you can’t check, draft only.

## 2. Define missing requirements

Skip this step if the supplied spec is sufficient or the user only wants to record a bug or idea.

Use `specify` to define missing requirements or acceptance criteria. If unavailable, write checkable criteria directly. Keep proposals and open decisions separate from agreed requirements.

## 3. Draft one ticket

Start the description, not the title, with a short attribution: say you’re writing on the user’s behalf and name the drafting model if known. Tag the user with their confirmed handle where mentions are supported. Use the first format the field supports: a native note callout, a blockquote, or plain text. If the template has no description field, put the attribution first in the main narrative field.

Use the requested format or tracker template. Otherwise give a title naming the problem and impact, then `##` headings in order: **Expected outcome**, **Scope**, **Evidence**. Skip empty sections. When criteria are supplied or needed, put **Acceptance criteria** after **Scope**, not in a separate spec.

Reference the parent ticket and any work that must finish first, if known. For bugs, give the affected version, minimal steps and actual result. Don’t repeat expected behavior as criteria. Separate facts from suspected causes. Remove sensitive details. Keep private notes, missing details and submission status outside the ticket.

## 4. File only with approval

Stop at the draft unless asked to file. Don’t assume a tracker or invent handles. Get approval for the destination and final text before submitting. Check for an existing submission before retrying. Return the confirmed ticket link or ID and any unresolved questions.
