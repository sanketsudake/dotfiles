---
name: apply-workday-leave
description: >-
  Requests leave or absence in Workday for one or more days: shows the plan
  (dates, type, hours) for user confirmation before submitting, then
  reconciles the timesheet so the leave day carries no project hours.
  Use when the user wants to apply leave, absence, sick leave, casual leave,
  planned leave, or comp off in Workday, or invokes /apply-workday-leave.
  Drives the user's real browser via the agent-browser CLI and logs in through
  login-microsoft-sso.
disable-model-invocation: true
license: Apache-2.0
metadata:
  author: sanketsudake
  version: "1.0"
---

# Request Workday leave

Use the signed-in Workday tab from `login-microsoft-sso`.
Read the local defaults `WORKDAY_LEAVE_DEFAULT_TYPE` and `WORKDAY_LEAVE_DEFAULT_HOURS` from `~/.config/harness-configs/apply-workday-leave/config`.
Resolve an ambiguous leave type with the user.

1. Find the Workday search textbox with `AB snapshot -i`, fill it with **Request Absence**, and press Enter.
   Open the task link under Tasks/Reports and verify the **For … (Myself)** dialog.
2. Select the intended dates on the calendar or Date Range tab.
   Verify the month, year and highlighted days before continuing.
   Select the absence type and check each day's hours.
   For partial days use `AB fill` on the daily-hours input.
   Leave the comment empty unless requested.
3. Show the dates, type, hours and any proposed timesheet correction.
   Wait for explicit confirmation before clicking **Submit Request** once.
   Verify the absence block and balances under **Manage Absence**.
   A pending approval can appear as a clock icon.
   If no toast appears, inspect the saved calendar and network requests before considering any retry.
4. Open **Time → Enter Time** and verify the week heading and affected dates.
   Check for project hours that overlap the leave.
   For a confirmed full-day correction, open the matching project block and verify the date and hours in **Delete Time Block** before confirming.
   For partial leave, preserve worked hours and confirm the adjustment with the user.
   Skip locked dates and report them.
   Read back the absence, project hours and weekly total.
   Submit the timesheet only when separately requested.
