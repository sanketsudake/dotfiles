---
name: approve-workday-tasks
description: >-
  Reviews and approves a user's pending Workday "My Tasks" approvals via the
  browser, listing items and approving only the ones explicitly selected.
  Use when the user wants to review or approve pending Workday tasks,
  invoked as /approve-workday-tasks, or mentions Workday "My Tasks",
  pending approvals, Time Entry Approval, or an approval in the inbox.
  Drives the user's real browser via agent-browser and logs in through
  login-microsoft-sso.
disable-model-invocation: true
license: Apache-2.0
metadata:
  author: sanketsudake
  version: "1.2"
---

# Review Workday tasks

Use `login-microsoft-sso` for Workday and keep its pinned tab.
From `AB snapshot -i`, open **My Tasks**.
Read the pending titles, types, subjects, dates and amounts.
If the inbox is empty, report it.
Otherwise number the items and ask which ones to approve.

For each selected item:

1. Open the item and select **Review** if the View Event page appears.
   Workday can auto-select the first remaining item.
2. Inspect the open detail pane with `AB snapshot`.
   For time entries, read the related-actions button's full worker, project, period and hours.
   Sum the Hours column in **Daily Totals** and verify every date is in the period.
   Match the details and sum against the user's selection.
   Stop on disagreement, including when an inbox preview and detail disagree.
3. Click the **Approve** ref for that item once.
   For time entry, this finalizes the approval.
   For another selected task type, follow its visible final confirmation if required.
   Verify **Event approved** or **Overall Status → Successfully Completed**.
   If the outcome is uncertain, read the status before taking any further action.
4. The success page can lack navigation.
   Reopen the configured Workday home URL with `AB open "$WORKDAY_HOME_URL"` in the same tab.
   Reopen My Tasks and verify the item cleared.
   The badge may lag or disappear on the last item.
   Repeat the detail check for the next selected item.

Use individual approvals throughout.
Report approved, skipped and failed items.
