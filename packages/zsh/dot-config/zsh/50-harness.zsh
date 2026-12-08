# AI-harness shell functions (pclaude/wclaude/claude wrappers) from this
# repo's scripts/; skipped silently until the repo is cloned.
_harness_sh="${DOTFILES_DIR:-$HOME/personal/dotfiles}/scripts/claude-multi-account.sh"
[ -r "$_harness_sh" ] && source "$_harness_sh"
unset _harness_sh

pcodex() {
  local provider="${DOTFILES_DIR:-$HOME/personal/dotfiles}/scripts/pcodex-statusline.py"
  local -a footer
  footer=(-c 'tui.status_line=["model-with-reasoning","estimated-thread-cost","project-name","git-branch","context-used","five-hour-limit","weekly-limit"]')
  if (( $+commands[ccusage] )) && [[ -x $provider ]]; then
    footer+=(
      -c 'features.tui_extensions_statusline=true'
      -c "mcp_servers.pcodex_usage.command=$provider"
      -c 'mcp_servers.pcodex_usage.env_vars=["CODEX_HOME"]'
      -c 'tui.status_line_provider={server="pcodex_usage",tool="ccusage_codex_statusline"}'
    )
  fi
  command codex --disable tui_workspace --approve-for-me "${footer[@]}" "$@"
}
