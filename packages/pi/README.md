# Pi harness

Run `make npm-install` to install the Pi CLI version used by the local extensions.
Run `make home-switch` to link the shared instructions at `~/.pi/agent/AGENTS.md`,
the skills at `~/.pi/skills`, and the extensions at `~/.pi/extensions`.

Pi loads the same Helium attach procedure as the other harnesses.
Use `/skill:attach-helium` to invoke it explicitly.
The permission gate asks before running shell commands that match its configured patterns.
Rejecting or dismissing the prompt blocks the command.
When no interactive UI is available, the gate blocks a matching command.
Browser workflows also require the user confirmations described in each skill before saving or submitting.
