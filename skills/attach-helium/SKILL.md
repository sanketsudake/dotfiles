---
name: attach-helium
description: Attach agent-browser to the user's running Helium browser for tasks involving live tabs or signed-in web apps.
---

# Attach to Helium

Read `agent-browser skills get core` for the installed CLI.
Use a distinct session name for the task and keep that name through any SSO handoff.
Resolve the WebSocket endpoint before sending a browser command.
If the helper fails, ask the user to enable remote debugging in Helium and wait.

```sh
EP="$(browser-endpoint)" || exit 1
session="outlook-week"  # choose a name for this task
AB() { agent-browser --session "$session" --cdp "$EP" --pin-tab "$@"; }
AB tab list
```

Run one attach probe and wait for consent.
Reuse the tab matching the app with `AB tab <id>`.
When opening a new tab is necessary, use `AB tab new "$url"` in this same browser.
Keep the endpoint, session and tab ID across shell calls.
A new shell must restore the function and variables before issuing a command.
For an explicitly selected expense-upload browser, reuse the caller's verified endpoint and session.

Read `AB snapshot -i` before acting and refresh refs after navigation or a page update.
Use a full `AB snapshot` for headings, grids and other noninteractive content.
Stop at login or passkey prompts and let the user complete sign-in.
Leave the user's browser and existing tabs open.
