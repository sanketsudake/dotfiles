#!/usr/bin/env bash
# Smoke test for scripts/resource-manager.sh: fetch → materialize → doctor →
# delete round-trip for one small vendored skill. Runs in a throwaway clone
# of this repo so it never mutates the working tree. Needs network + jq.
set -euo pipefail

# Prefer the nix per-user profile python (hooks and CI invoke these scripts
# without the interactive shell's PATH); no-op where the profile is absent.
[ -d "/etc/profiles/per-user/$USER/bin" ] && PATH="/etc/profiles/per-user/$USER/bin:$PATH"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git clone --quiet "$REPO_ROOT" "$tmp/repo"
# Test the tooling as it is on disk (uncommitted edits included), not the last commit.
cp "$REPO_ROOT"/scripts/*.sh "$REPO_ROOT"/scripts/*.py "$tmp/repo/scripts/"
cp "$REPO_ROOT/Makefile" "$tmp/repo/Makefile"
cp "$REPO_ROOT/sources.toml" "$tmp/repo/sources.toml"
cp "$REPO_ROOT/suites/README.md" "$tmp/repo/suites/README.md"
for suite in "$REPO_ROOT"/suites/*/suite.json; do
  dir="$(dirname "$suite")"
  mkdir -p "$tmp/repo/suites/$(basename "$dir")"
  cp "$suite" "$dir/README.md" "$tmp/repo/suites/$(basename "$dir")/"
done
cd "$tmp/repo"
git add -- scripts/*.sh scripts/*.py Makefile sources.toml suites/README.md suites/*/suite.json suites/*/README.md
git -c user.email=ci@example.invalid -c user.name=ci commit -qm "working-tree tooling" || true
# Absorb catalog-wording drift the working-tree tooling may carry, so the
# final clean-tree assertion checks only the round-trip's own effects.
make -s skills-catalog >/dev/null 2>&1 || true
git -c user.email=ci@example.invalid -c user.name=ci commit -qam "working-tree catalog" || true

# Hermetic upstream: a local git repo holding one small skill, so the test
# never depends on a third party's default branch (a rename there must not red CI).
UPSTREAM="$tmp/upstream"
mkdir -p "$UPSTREAM/skills/ci-smoke"
cat > "$UPSTREAM/skills/ci-smoke/SKILL.md" <<'SKILL'
---
name: ci-smoke
description: Smoke-test fixture for resource-manager.sh; does nothing. Use never.
license: Apache-2.0
metadata:
  author: ci
  version: "1.0"
---

# ci-smoke

A fixture. It has no behaviour.
SKILL
git -C "$UPSTREAM" init -q -b main
git -C "$UPSTREAM" -c user.email=ci@example.invalid -c user.name=ci add -- skills/ci-smoke/SKILL.md
git -C "$UPSTREAM" -c user.email=ci@example.invalid -c user.name=ci commit -qm "fixture"
REPO="file://$UPSTREAM" SUBPATH=skills/ci-smoke NAME=ci-smoke
fail() { echo "FAIL: $*" >&2; exit 1; }

echo "== fetch"
make -s skills-fetch REPO=$REPO SUBPATH=$SUBPATH NAME=$NAME CATEGORY=ci-smoke
manifest_json() { python3 scripts/toml-manifest.py to-json sources.toml; }
commit=$(manifest_json | jq -re --arg n "$NAME" '.skill[]|select(.name==$n)|.commit') || fail "no manifest entry"
[[ "$commit" =~ ^[0-9a-f]{40}$ ]] || fail "manifest commit is not a sha: $commit"
grep -qx "/skills/$NAME/" .gitignore || fail ".gitignore line missing"
[[ -f skills/$NAME/SKILL.md ]] || fail "SKILL.md not fetched"
[[ "$(jq -r .commit skills/$NAME/.source.json)" == "$commit" ]] || fail "sidecar commit != manifest commit"
[[ -z "$(git status --porcelain -- skills/$NAME)" ]] || fail "fetched dir is not gitignored"
manifest_json | jq -e --arg n "$NAME" '[.skill[]|select(.name==$n)]|length==1' >/dev/null || fail "duplicate manifest entries"

echo "== materialize (fresh-clone path)"
rm -rf "skills/$NAME"
mkdir "$tmp/bin"
printf '#!/bin/sh\nexit 1\n' > "$tmp/bin/skillspector"
chmod +x "$tmp/bin/skillspector"
if PATH="$tmp/bin:$PATH" REQUIRE_SKILLSPECTOR=1 make -s skills-materialize NAME=$NAME 2>"$tmp/scan"; then
  fail "materialize installed a skill after a failed scan"
fi
grep -q 'security scan FAILED' "$tmp/scan" || { cat "$tmp/scan"; fail "scan gate did not run"; }
[[ ! -e skills/$NAME ]] || fail "failed scan wrote files"
make -s skills-materialize NAME=$NAME
[[ "$(jq -r .commit skills/$NAME/.source.json)" == "$commit" ]] || fail "materialize did not restore the pinned commit"

echo "== GitHub skill downloads before SSH setup"
# Deny both network transports and check which one Git attempted.
cp sources.toml "$tmp/local-sources"
sed "s|$REPO|https://github.com/example/ci-smoke|g" "$tmp/local-sources" > sources.toml
git config --file "$tmp/gitconfig" url.ssh://git@github.com/.insteadOf https://github.com/
if LC_ALL=C GIT_CONFIG_GLOBAL="$tmp/gitconfig" GIT_ALLOW_PROTOCOL=file \
    make -s skills-materialize NAME="$NAME" FORCE=1 2>"$tmp/transport"; then
  fail "materialize ignored a blocked fetch"
fi
grep -q "transport 'https' not allowed" "$tmp/transport" \
  || { cat "$tmp/transport"; fail "expected Git to use HTTPS and report its error"; }
cp "$tmp/local-sources" sources.toml

echo "== catalog + doctor"
make -s skills-catalog
make -s skills-doctor
make -s skills-catalog CHECK=1

echo "== runtime artifact dirs under skills/ are not skills"
# skills/bin (a binary a skill downloads) and skills/synced (Claude Code's
# synced first-party skills, dropped in through the profile symlink) have no
# SKILL.md and must not be reported as broken skills.
mkdir -p skills/bin skills/synced/pdf
touch skills/bin/some-binary skills/synced/pdf/SKILL.md
make -s skills-doctor || fail "doctor flags a runtime artifact dir"
make -s skills-list | grep -qE '^ *(bin|synced) ' && fail "list shows a runtime artifact dir"
rm -rf skills/bin skills/synced

echo "== delete (also drops the skill's scan baseline)"
mkdir -p skills/.security/skillspector && echo '{"version":2,"rules":[]}' > "skills/.security/skillspector/$NAME.json"
make -s skills-delete NAME=$NAME YES=1
[[ ! -e "skills/.security/skillspector/$NAME.json" ]] || fail "scan baseline survived delete"
make -s skills-catalog
manifest_json | jq -e --arg n "$NAME" '[.skill[]|select(.name==$n)]|length==0' >/dev/null || fail "manifest entry survived delete"
grep -qx "/skills/$NAME/" .gitignore && fail ".gitignore line survived delete"
[[ ! -e skills/$NAME ]] || fail "dir survived delete"
[[ -z "$(git status --porcelain)" ]] || { git status --porcelain; fail "tree not clean after round-trip"; }

echo "== suite index"
cp README.md "$tmp/root-readme"
cp suites/README.md "$tmp/suite-index"
awk '{ print } /^<!-- suites:begin -->$/ { print "stale" }' "$tmp/suite-index" > suites/README.md
if make -s suites-catalog CHECK=1 >"$tmp/check" 2>&1; then
  fail "check accepted a stale suite index"
fi
make -s suites-catalog
make -s suites-catalog CHECK=1
cmp "$tmp/suite-index" suites/README.md || fail "suite index did not round-trip"
cmp "$tmp/root-readme" README.md || fail "catalog changed the project README"

# Two entries at one upstream ref must share a single clone. A missing
# subpath must make the batch fail without preventing the healthy update.
mkdir -p "$UPSTREAM/skills/second"
sed 's/ci-smoke/second/g' "$UPSTREAM/skills/ci-smoke/SKILL.md" > "$UPSTREAM/skills/second/SKILL.md"
git -C "$UPSTREAM" add -- skills/second/SKILL.md
git -C "$UPSTREAM" -c user.email=ci@example.invalid -c user.name=ci commit -qm second
printf '' > sources.toml
for name in ci-smoke second; do
  make -s skills-fetch REPO="$REPO" SUBPATH="skills/$name" NAME="$name" CATEGORY=fixture
done
git -C "$UPSTREAM" rm -q -- skills/ci-smoke/SKILL.md
git -C "$UPSTREAM" -c user.email=ci@example.invalid -c user.name=ci commit -qm retire
if GIT_TRACE="$tmp/trace" make -s skills-update-all 2>"$tmp/log"; then
  fail "batch ignored a missing skill"
fi
grep -q 'ci-smoke: update failed' "$tmp/log" || { cat "$tmp/log"; fail "no error summary"; }
[[ "$(grep -c 'built-in: git clone ' "$tmp/trace")" == 1 ]] || fail "expected one clone"
[[ "$(jq -r .commit skills/second/.source.json)" == "$(git -C "$UPSTREAM" rev-parse HEAD)" ]] || fail "healthy update skipped"
echo "resource-manager smoke test: pass"
