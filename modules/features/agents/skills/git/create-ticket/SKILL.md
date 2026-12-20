---
name: create-ticket
description: Use when the user wants to draft or file a ticket, issue, bug report or work item.
---

# Create a ticket

Make the ticket understandable without this conversation. Drafting doesn’t authorize filing.

## 1. Check existing work

Reuse drafts, specifications and agreed decisions. Keep unrelated concerns separate. If asked to file, search the destination for existing reports or fixes first. If there’s a match, suggest what to add there instead. If you can’t check, draft only.

When recording a design or turning it into work, use [Tickets from a design](references/design-tickets.md) to decide what belongs together and what to defer.

## 2. Define missing requirements

Skip this step if the supplied spec is sufficient or the user only wants to record a bug or idea.

Use `specify` to define missing requirements or acceptance criteria. Keep proposals and open decisions separate from agreed requirements.

## 3. Draft one ticket

Put a short attribution first in the description, not the title. If there’s no description, use the main narrative field.

@attribution@

Use the requested format or tracker template. Otherwise give a title naming the problem and impact, then `##` headings in order: **Expected outcome**, **Scope**, **Evidence**. Skip empty sections. When criteria are supplied or needed, put **Acceptance criteria** after **Scope**, not in a separate spec.

Reference the parent ticket and any work that must finish first, if known. For bugs, give the affected version, minimal steps and actual result. Don’t repeat expected behavior as criteria. Separate facts from suspected causes. Remove sensitive details. Keep private notes, missing details and submission status outside the ticket.

## 4. File only with approval

Stop at the draft unless asked to file. Confirm the tracker and final text before filing. Check for an existing submission before retrying. Return the confirmed ticket link or ID and any unresolved questions.
