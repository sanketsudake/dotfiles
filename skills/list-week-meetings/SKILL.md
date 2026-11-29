---
name: list-week-meetings
description: >-
  Lists a week's meetings from the Outlook (Microsoft 365) web calendar,
  grouped by day with time, title, organizer, online/in-person status, and
  meeting status.
  Use when the user asks for their week's meetings, "what's on my calendar
  this week", a meeting list, or invokes /list-week-meetings.
  Drives the user's real, logged-in browser via the agent-browser CLI and logs
  in through login-microsoft-sso (app outlook).
  Read-only — never creates, edits, or deletes calendar events.
disable-model-invocation: true
license: Apache-2.0
metadata:
  author: sanketsudake
  version: "1.0"
---

# List week meetings

Use `login-microsoft-sso` for Outlook in a pinned `attach-helium` session.
Reuse the calendar tab or open Calendar from the signed-in Outlook tab.
Select Week view and read the displayed date range.
Default to this week.
For another week, select the appropriate navigation control from `AB snapshot -i` and verify the new range after each click.

Read the calendar region with `AB snapshot`.
Capture timed event names and all-day banners separately.
If Outlook announces “Loaded N events”, compare the count with the distinct events you found.
Scroll the calendar grid through off-screen hours and read it again until the count matches or the grid ends.
Deduplicate virtualized entries by title, date, time, and organizer.
Report any count discrepancy and any active filter.
Leave the user's filter and events unchanged.

Group the main calendar's meetings by day and sort by start time.
Include the time range, title, organizer, location or online meeting status, and tentative or recurring status when visible.
List all-day items separately and omit birthday and holiday calendars unless requested.
Finish with the week range and total.
