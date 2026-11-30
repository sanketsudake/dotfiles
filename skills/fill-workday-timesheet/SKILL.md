---
name: fill-workday-timesheet
description: >-
  Fills in the user's Workday timesheet: hours per weekday against a
  project for one week or every unfilled week up to a date, review-first,
  showing the planned hours and waiting for confirmation before saving;
  submits for approval only when asked.
  Use when the user wants to fill in their Workday timesheet ("fill my
  timesheet", "make sure time is entered through the 15th"), invoked as
  /fill-workday-timesheet.
  Drives the user's real browser via the agent-browser CLI, logging in through
  login-microsoft-sso.
disable-model-invocation: true
license: Apache-2.0
metadata:
  author: sanketsudake
  version: "1.2"
---

# Fill Workday timesheets

Read `WORKDAY_TIMESHEET_TIMETYPE`, `WORKDAY_TIMESHEET_PROJECT` and `WORKDAY_TIMESHEET_DEFAULT_HOURS` from `~/.config/harness-configs/fill-workday-timesheet/config`.
Apply any overrides supplied for this run.
Use the signed-in Workday tab from `login-microsoft-sso`.

## Plan the weeks

Open **MENU → Time → Enter Time**.
Read the week heading after every navigation with `AB snapshot`.
Workday sometimes drops a Previous Week or Next Week click.
For a distant week, use **Select Week** and fill its Month, Day and Year spinbuttons.
Read Sunday through Saturday, the daily hours, project rows and lockout date ranges.
For a catch-up, walk back from the last requested date to the preceding populated week.
Keep existing entries and exclude dates beyond the cutoff.

Read **Time → My Time Off → My Absence** and match approved absence dates and hours.
Exclude locked dates and approved leave from proposed project hours.
Show one row per week with each day's proposed hours, the total, project and time type.
Accept day-specific adjustments and confirm the revised plan.
Save only after the user accepts.
Include Engage entries only when requested and eligible.

## Enter and verify one week

1. Verify the week heading, then open **Actions → Enter Time by Type**.
   These Workday popups animate. Wait for the visible option, take a fresh snapshot and click its current ref.
2. Reuse the matching project row if present.
   For a new row open **Time Type**, then select each level in order from the rendered options:
   time type, project, **Project**, **Time Entry**.
   Verify the selected leaf in the row.
   Skip Auto-fill from Prior Week.
3. Match each editable input to both the project row and the dated column header.
   Use `AB fill @ref "$hours"` for the confirmed changes.
   If the snapshot omits the association, inspect the dialog's table headers and input IDs and scope the selector to that row and day.
   Stop if a field cannot be identified.
   Read back every changed value before saving.
   If the weekly dialog is unavailable, the individual day dialog also supports time type and hours.
4. Click **Save and Close** once.
   Verify the reloaded week heading, daily hours and project total even if the saved toast is absent.
   Resolve a discrepancy before advancing.
   If abandoning a partially filled dialog, discard only this run's uncommitted edits.
   Report saved weeks and totals.

## Submit when requested

For each explicitly requested week, verify the heading and click **Review**.
Read the **Submit Time** period and hours and compare them to the saved plan.
Click **Submit** once and verify **You have submitted**.
If Review is absent, check the existing status and report it.
Keep saved and submitted outcomes distinct.
