# OSS Maintainer Copilot

Triage issues, review code scanning alerts and draft advisories.
Check repository access with `gh auth status`.
The backlog workflow uses a local gitcrawl mirror.
Run `gitcrawl init` before the first triage.

## Review a backlog

> Group open issues by duplicate, already fixed or needs investigation.
> Link each recommendation to a commit or discussion
> and wait before closing anything.

For security work, check that your account can read the relevant alerts.
Keep unpublished advisory details in the private advisory workflow.
The dependency checks require a Go toolchain.

<!-- suite-skills:begin -->
## Skills in this suite

| Skill | Purpose |
|-------|---------|
| [`triage-gh-backlog`](../../skills/triage-gh-backlog/SKILL.md) | Scrubs and triages a GitHub repo's open issue/PR backlog: closes stale/duplicate/already-shipped/EOL items and categorizes the rest by type, area, and... |
| [`remediate-codeql-alerts`](../../skills/remediate-codeql-alerts/SKILL.md) | Triages and remediates GitHub code-scanning / CodeQL alerts: lists alerts, traces the taint source, fixes real findings, dismisses won't-fix alerts, and... |
| [`go-deps-security-sweep`](../../skills/go-deps-security-sweep/SKILL.md) | Runs a grouped, bisectable Go dependency security sweep. |
| [`source-code-for-gh-advisory`](../../skills/source-code-for-gh-advisory/SKILL.md) | Fetches the exact vulnerable source tree referenced by a GitHub Security Advisory (GHSA-xxxx / CVE), at the last tag before the fix. |
| [`author-security-advisory`](../../skills/author-security-advisory/SKILL.md) | Triages GitHub security advisories and prepares paste-ready GHSA content for a maintainer. |

## Install

Run the following in your project with Node.js and Git available.
Choose the target agent and scope when prompted.

```sh
npx skills add sanketsudake/dotfiles \
  --skill triage-gh-backlog \
  --skill remediate-codeql-alerts \
  --skill go-deps-security-sweep \
  --skill source-code-for-gh-advisory \
  --skill author-security-advisory
```
<!-- suite-skills:end -->

[All suites](../README.md) · [Skill catalog](../../skills/README.md)
