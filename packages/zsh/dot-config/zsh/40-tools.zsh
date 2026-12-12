# atuin — shell history sync/search (binds Ctrl-R after fzf in 35-fzf.zsh).
command -v atuin >/dev/null && eval "$(atuin init zsh)"

# zoxide — frecency-ranked cd (z <dir>, zi interactive).
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# zsh-autosuggestions — ghost-text next-command suggestion, accept with right arrow.
_zsh_autosuggest="${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
[ -r "$_zsh_autosuggest" ] && source "$_zsh_autosuggest"
unset _zsh_autosuggest

# Preserve global Ctrl-R. Ctrl-X Ctrl-R limits search to this Git workspace.
if (( $+functions[_atuin_search] )); then
  dotfiles-workspace-history() { _atuin_search --filter-mode=workspace; }
  zle -N dotfiles-workspace-history
  bindkey '^X^R' dotfiles-workspace-history
fi

if [[ -o interactive && ${TERM:-} != dumb ]]; then
  command -v direnv >/dev/null && eval "$(direnv hook zsh)"
  if command -v starship >/dev/null; then
    export STARSHIP_CONFIG="${STARSHIP_CONFIG:-$HOME/.config/starship/dotfiles.toml}"
    eval "$(starship init zsh)"
  fi
fi
