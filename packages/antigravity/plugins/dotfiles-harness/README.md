# Antigravity plugin

The default Home Manager profile links this plugin to
`~/.gemini/config/plugins/dotfiles-harness`.
The lean profile omits it.
With the Antigravity CLI installed, check that the plugin loads.

```sh
agy plugin list
agy plugin validate ~/.gemini/config/plugins/dotfiles-harness --strict
```

## Change the plugin

- Edit the shared rules in `packages/agents/AGENTS.md`.
  The plugin reads them through a symbolic link.
- Edit the definitions in `agents/` for Antigravity.
  Check tool names and frontmatter when porting a Claude agent.
- The `PreToolUse` hook checks commands and writes to protected paths.
  After a hook change,
  run `python3 scripts/test-antigravity-safety-guard-hook.py`
  from the dotfiles checkout.

Home Manager generates `~/.gemini/config/skills.json`.
Change the skill paths in `nix/home/harness.nix` and reapply the home profile.
