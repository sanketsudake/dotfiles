---
name: record-engage-activity
description: >-
  Fills and submits the Engage Add Activity form (category, type, date,
  quantity, notes) via the agent-browser CLI, showing the entry and points
  before submitting.
  Use when the user wants to record an activity in Engage (the org's
  activity/points platform) — e.g. a billed work week, a phone interview,
  or an attended course/class (e.g. ImprovingU) — invoked as
  /record-engage-activity, with or without an Engage activity URL.
  Also handles an Engage share link (an activity URL carrying a
  `?guid=…`) that arrives prefilled, where the job is to cross-verify and
  submit, not to fill.
  Can derive a class's date/hours from Outlook.
  Logs in via login-microsoft-sso.
disable-model-invocation: true
license: Apache-2.0
metadata:
  author: sanketsudake
  version: "1.2"
---

# Record Engage activity

Use `login-microsoft-sso` for Engage and keep the pinned tab.
Read `ENGAGE_ACTIVITY_URL` and the named `ENGAGE_PRESET_*` category/type pairs from `~/.config/harness-configs/record-engage-activity/config`.
Open the requested activity link and verify the form loaded.
Engage can display its login control at the activity URL.

## Check eligibility and duplicates

Read **Current Activities** and check for the same type, date or period, and notes.
For a billed-week catch-up, compare missing entries to the saved Workday totals and approved absences.
Propose only eligible 40-billable-hour weeks.
Use the week's Friday and the date range in the notes.
For course attendance, use the session title, instructor and date, and use Outlook to confirm duration if necessary.
Check the selected activity type's quantity guidance.

## Fill and read back

An Engage share URL containing `?guid=` can prefill all fields.
Read those fields and preserve them when they match the requested entry.
For an ordinary entry, resolve the requested preset or ask for the category and type.
Use the requested date and quantity, defaulting to today and one, and obtain the required notes.

1. Match the native category select within Add Activity using `[name=QuickAddActivityCategory]`.
   Inspect its options and use `AB select` with the value for the exact label.
   After its type options repopulate, do the same for `[name=QuickAddActivityDefinition]`.
   “40 Billable Hour Week” and “OVER 40 Billable Hour Week” are distinct.
2. Fill the form's date, quantity and notes controls.
   The observed selectors are `#Activity_OccuranceDate`, `#Activity_Quantity` and `#Activity_Notes`.
   Close the picker and read back every field and the **Add N points** button.
   Typed dates have previously been stored one day early. Explain this before submitting and use the requested date unless the user chooses otherwise.
3. Present category, type, date, quantity, notes and points.
   Wait for explicit confirmation and click the verified **Add N points** button once.
   Inspect `AB network requests` for the **Activities/CreateOrEdit** POST and verify the new Current Activities row, including its stored date.
   If the outcome is uncertain, check the list before any retry.
   Report any date shift and use the matching row's Edit control for an authorized correction.

For an explicitly requested deletion, identify the exact row from its full details, select its own Delete control and verify the in-page confirmation before accepting.
Check that only the intended row disappeared.
