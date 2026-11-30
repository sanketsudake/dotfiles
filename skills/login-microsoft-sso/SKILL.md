---
name: login-microsoft-sso
description: >-
  Find or open a signed-in Workday, Engage, or Outlook tab in Helium using
  agent-browser. Use when another workflow needs a Microsoft Entra session or
  the user invokes this skill. Stop for the user to complete sign-in.
disable-model-invocation: true
license: Apache-2.0
metadata:
  author: sanketsudake
  version: "1.2"
---

# Open a signed-in app

Read the requested app's home URL and optional SSO button label from `~/.config/harness-configs/login-microsoft-sso/config`.
The supported keys start with `WORKDAY_`, `ENGAGE_`, or `OUTLOOK_` and end in `HOME_URL` or `SSO_BUTTON`.
Quote values containing spaces in the shell config.
Outlook uses the shared Microsoft session and has no SSO button.

1. Follow `attach-helium` or continue in the caller's pinned session, including its selected browser for expense uploads.
   Reuse the intended app tab or open the configured URL with `AB tab new "$url"`.
   Preserve a caller's deep link.
2. Check `AB get url` and `AB snapshot -i`.
   Engage can render a login view at the activity URL or redirect to `/account/login` after the first render.
   Wait for a known app control such as its navigation menu or activity form before declaring success.
3. If the app shows its configured SSO entry, verify its label and click its current ref once.
   At a credential, account-selection, or passkey prompt, wait for the user to sign in.
4. Read the final URL and app controls again.
   Return the signed-in tab ID and session to the caller.
   If sign-in cannot be confirmed, stop and report the page state.
