# AGENTS.md

Use a matching skill when the task needs its workflow.

## Never publish sensitive data

These rules are absolute:

- Never commit or publish passwords, API keys, or tokens.
- Never commit a `.env` file.
- Before each commit, examine the staged files and make sure that no secret is included.

## Git hygiene

- Never run `git add -A` or `git add .`; stage each path explicitly,
so that unrelated or generated files do not go in with the change.
- Keep each commit small and limited to one logical change.
- Do not add AI attribution lines to commit messages or pull request descriptions.
- Do not force-push or rewrite published history unless the user asks for it.
- Push the branch and let the user open the pull request,
unless the project instructions permit you to open it.

## Communication

- Write in ASD-STE100 Simplified Technical English.
- Lead with the result, and keep the answer short.
- Report outcomes correctly:
if a test fails, show the output;
if you skipped a step, say so.

## Markdown style

Write all markdown with semantic line breaks (<https://sembr.org/>).
Break the line after each sentence,
and after an independent clause when this makes the structure more clear.
CommonMark renders a single newline as a space,
thus the rendered output does not change,
but each `git diff` shows one thought per line.
Do not rewrap a full paragraph only to change one sentence.

## Browser sessions

Use the `attach-helium` skill for browser interaction with agent-browser.
Attach to the running Helium session and wait for consent after one probe.
Stop at login and passkey prompts so the user can sign in.

## Plannotator

In Devin and Antigravity, use `plannotator review` when the user requests a visual code review.
For plan approval, save the plan as Markdown and run `plannotator annotate "$plan" --gate --json --require-approval`.
Wait for the reviewer.
Exit 0 means approved, including any notes for implementation.
On exit 1, revise and resubmit if the reviewer requested changes, or stop if they dismissed the review.
Exit 2 means the command failed.
To annotate the last reply in these harnesses, pass that reply to `plannotator last --stdin`.
