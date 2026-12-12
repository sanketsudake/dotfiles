# Sourced after the system switch. Continue independent steps, then report
# every command that needs a retry. Keep this compatible with macOS Bash 3.
export PATH="$HOME/.nix-profile/bin:$HOME/.local/bin:$PATH"
failed_steps=()

run_step() {
  step "make $*"
  if ! make "$@"; then
    failed_steps+=("make $*")
  fi
}

finish_bootstrap() {
  if [ "${#failed_steps[@]}" -gt 0 ]; then
    printf '\nBootstrap incomplete. Retry these commands in order:\n' >&2
    printf '  %s\n' "${failed_steps[@]}" >&2
    return 1
  fi
  echo "Bootstrap complete."
}
