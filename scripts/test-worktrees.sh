#!/usr/bin/env bash
set -euo pipefail
wt="$(cd "$(dirname "$0")/.." && pwd)/packages/bin/dot-local/bin/wt"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export WT_ROOT="$tmp/work trees" HOME="$tmp"
git init -q -b trunk "$tmp/repo"
cd "$tmp/repo"
git config user.name Test
git config user.email test@example.invalid
echo ignored > .gitignore
git add -- .gitignore
git commit -qm base
git clone -q --bare . "$tmp/remote"
git remote add origin "$tmp/remote"
git push -q origin HEAD:refs/pull/12/head
touch local
path="$("$wt" new topic/one --path)"
[[ "$(git branch --show-current)" == trunk && -f local ]]
[[ "$(git -C "$path" branch --show-current)" == topic/one ]]
[[ "$("$wt" switch topic/one --path)" == "$path" ]]
review="$("$wt" review 12 --path)"
[[ "$("$wt" review 12 --path)" == "$review" ]]
[[ -z "$(git -C "$review" branch --show-current)" ]]
"$wt" list | grep -F 'topic/one'
touch "$path/ignored"
if "$wt" clean "${path##*/}" --apply; then exit 1; fi
rm "$path/ignored"
touch "$path/untracked"
if "$wt" clean "${path##*/}" --apply; then exit 1; fi
rm "$path/untracked"
"$wt" clean | grep -F "${path##*/}"
[[ -d "$path" ]]
"$wt" clean "${path##*/}" --apply
[[ ! -e "$path" ]]
git show-ref --verify --quiet refs/heads/topic/one
