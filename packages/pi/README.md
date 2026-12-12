# Pi

## Install and check

Run these commands from the dotfiles checkout.
If you still use the old npm scope,
run `npm uninstall -g @mariozechner/pi-coding-agent`
first to release the `pi` name.

```sh
make npm-install
make skills-materialize
make home-switch
bash scripts/test-pi-approval.sh
```

Use `make home-switch PROFILE=lean` if you use the lean profile.
Home Manager links the shared rules to `~/.pi/agent/AGENTS.md`,
skills to `~/.pi/skills` and extensions to `~/.pi/extensions`.

## Review actions

- Use `/skill:attach-helium` to connect to an existing Helium session.
  Follow the skill's confirmation steps before saving or submitting.
- Check the permission prompt before running a matching shell command.
  Pi blocks the command
  if you reject or dismiss the prompt or have no interactive UI.
- Start `pi --plan` or use `/plannotator-plan-mode` for a visual plan review.
  Submission requires an interactive session and the review page.

## Upgrade

1. Update `@earendil-works/pi-coding-agent` in `manifests/npm-globals.txt`.
2. Run `make npm-install` and `make extensions-sync`.
   Check the copied extensions before committing.
3. Use `pi update --extensions` for packages listed in the Pi settings.
4. Reapply the home profile if file names changed.
   Run `bash scripts/test-pi-approval.sh` again.
