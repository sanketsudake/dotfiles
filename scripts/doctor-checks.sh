# Classify only known diagnostics. Unknown failures must remain visible.
apps_present() {
  local line app
  [[ -n "$1" ]] || return 1
  while IFS= read -r line; do
    [[ "$line" == "→ App "*" needs to be installed or updated." ]] || return 1
    app="${line#→ App }"
    app="${app% needs to be installed or updated.}"
    [[ -n "$app" && "$app" != */* && -d "$2/$app.app" ]] || return 1
  done <<< "$1"
}

legacy_channel() {
  local profiles="${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles"
  case "$1" in
    "$HOME/.nix-defexpr/channels") [[ "$(readlink "$1")" == "$profiles/channels" ]] ;;
    "$HOME/.nix-defexpr/channels_root") [[ "$(readlink "$1")" == /nix/var/nix/profiles/per-user/root/channels ]] ;;
    *) return 1 ;;
  esac
}
