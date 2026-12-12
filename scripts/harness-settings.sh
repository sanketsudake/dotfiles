# Shared by doctor and the optional Rex skill installer. Read the active
# generation, since the checked-out flake may describe a different profile.
inventory="$HOME/.config/dotfiles/harnesses.json"
if [[ ! -f "$inventory" ]]; then
  echo "Missing $inventory. Run make home-switch for the selected profile." >&2
  return 1
fi
if ! jq -e '
  .enabled as $flags |
  (["claude","codex","pi","copilot","devin","antigravity"] |
    all(.[]; ($flags[.] | type) == "boolean")) and
  (.claudeProfiles | type == "array") and (.managedSkillRoots | type == "array")
' "$inventory" >/dev/null; then
  echo "Invalid $inventory. Run make home-switch for the selected profile." >&2
  return 1
fi
harness_enabled() {
  jq -e --arg name "$1" '.enabled[$name]' "$inventory" >/dev/null
}
