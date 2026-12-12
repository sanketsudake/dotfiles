# Go CI Health

Start with a failing GitHub Actions check in a Go repository.
Use `gh auth status` to check access and have Go on your path.

## Diagnose a failure

> Find the first failing step on this PR.
> Compare it with the last successful run and show the evidence for the cause.

If the failure looks like a resource regression,
compare the same job across two runs.
The profiling skills need pprof files or a Prometheus snapshot from CI.
For a coverage investigation, the repository must already report to Codecov.

After a fix, ask the agent to watch the checks.
Keep dependency and CI tool upgrades in separate commits
so failures are easy to trace.

<!-- suite-skills:begin -->
## Skills in this suite

| Skill | Purpose |
|-------|---------|
| [`debug-ci`](../../skills/debug-ci/SKILL.md) | Triages and root-causes a failing GitHub Actions CI run on a PR by separating real regressions from pre-existing noise and escalating log fetches... |
| [`watch-ci`](../../skills/watch-ci/SKILL.md) | Watches a PR's CI checks to terminal state in the background and turns each transition into a notification, instead of a foreground polling loop. |
| [`analyze-go-pprof`](../../skills/analyze-go-pprof/SKILL.md) | Pulls the heap/goroutine pprof profiles a CI job captured, separates a real leak from baseline cost, and quantifies a fix's before/after delta. |
| [`analyze-prometheus-tsdb`](../../skills/analyze-prometheus-tsdb/SKILL.md) | Runs a Prometheus TSDB snapshot that a CI job uploaded inside a local Prometheus container and queries it, for before/after performance comparisons across... |
| [`improve-codecov-coverage`](../../skills/improve-codecov-coverage/SKILL.md) | Raises test coverage on a Go project that reports to Codecov: fetches totals, ranks low-covered packages, writes targeted tests, and verifies the delta. |
| [`go-deps-security-sweep`](../../skills/go-deps-security-sweep/SKILL.md) | Runs a grouped, bisectable Go dependency security sweep. |
| [`bump-ci-tool-versions`](../../skills/bump-ci-tool-versions/SKILL.md) | Bumps the pinned CLI tool versions that GitHub Actions workflows download at runtime (helm, kind, skaffold, cosign, golangci-lint, goreleaser, etc.) — the... |

## Install

Run the following in your project with Node.js and Git available.
Choose the target agent and scope when prompted.

```sh
npx skills add sanketsudake/dotfiles \
  --skill debug-ci \
  --skill watch-ci \
  --skill analyze-go-pprof \
  --skill analyze-prometheus-tsdb \
  --skill improve-codecov-coverage \
  --skill go-deps-security-sweep \
  --skill bump-ci-tool-versions
```
<!-- suite-skills:end -->

[All suites](../README.md) · [Skill catalog](../../skills/README.md)
