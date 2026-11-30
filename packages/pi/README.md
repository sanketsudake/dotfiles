# Pi harness

Run `make npm-install` to install the Pi CLI version used by the local extensions.
When migrating from the old npm scope, first run `npm uninstall -g @mariozechner/pi-coding-agent` to release the `pi` executable name.
For a Pi upgrade, update the version of `@earendil-works/pi-coding-agent` in `manifests/npm-globals.txt`, run `make npm-install`, then run `make extensions-sync` and `bash scripts/test-pi-approval.sh`.
Use `pi update --extensions` to update the packages listed in the Pi settings.
Run `make home-switch` to link the shared instructions at `~/.pi/agent/AGENTS.md`,
the skills at `~/.pi/skills`, and the extensions at `~/.pi/extensions`.

Pi loads the same Helium attach procedure as the other harnesses.
Use `/skill:attach-helium` to invoke it explicitly.
The permission gate asks before running shell commands that match its configured patterns.
Rejecting or dismissing the prompt blocks the command.
When no interactive UI is available, the gate blocks a matching command.
Start `pi --plan` or use `/plannotator-plan-mode` for visual plan review.
The permission gate blocks plan submission if the session lacks a UI or the extension lacks its review page.
Browser workflows also require the user confirmations described in each skill before saving or submitting.
