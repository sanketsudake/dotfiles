#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
manifest=$'foo@2\n@org/tool@1\n@org/free\nplain\n# ignored'
check() {
  jq -r --arg manifest "$manifest" -f scripts/npm-drift.jq
}
inventory='{"dependencies":{"foo":{"version":"2"},"@org/tool":{"version":"1"},"@org/free":{"version":"9"},"plain":{"version":"3"},"npm":{}}}'
[[ -z "$(check <<<"$inventory")" ]]
diff -u <(printf '%s\n' '@org/tool expected 1, installed 2' 'missing foo' 'extra other') \
  <(jq 'del(.dependencies.foo) | .dependencies["@org/tool"].version="2" | .dependencies.other={}' <<<"$inventory" | check)
help="$(make -s help Q=preflight)"
[[ "$help" == *preflight* && "$help" != *nix-switch* ]]
if command -v zsh >/dev/null; then
  HOME="$(mktemp -d)"
  export HOME
  trap 'rmdir "$HOME"' EXIT
  zsh -fc '
    path=(/bin /usr/bin /bin)
    fpath=(/a /b /a)
    source packages/zsh/dot-config/zsh/10-path.zsh
    first=$PATH
    source packages/zsh/dot-config/zsh/10-path.zsh
    [[ $PATH == $first && $PATH == *:/bin:/usr/bin && $FPATH == /a:/b ]]
  '
fi
