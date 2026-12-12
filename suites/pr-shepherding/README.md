# PR Shepherding

Use this suite after opening a pull request.
Check `gh auth status`
and confirm that your account can read the PR and its checks.
Resolving review threads also requires write access.

## Get a PR ready for review

> Review this branch for unrelated changes.
> Suggest a clearer PR summary and list the files to review first.

After pushing, ask the agent to watch CI and explain the first failure.
For a bot comment, ask it to verify the finding against the current commit
and explain the fix before resolving the thread.
Review the final diff before merging.

<!-- suite-skills:begin -->
## Skills in this suite

| Skill | Purpose |
|-------|---------|
| [`make-pr-easy-to-review`](https://github.com/cursor/plugins/tree/c6a1d764ee9eb0308ee099e17c04e566c76128b9/cursor-team-kit/skills/make-pr-easy-to-review) | Prepare PRs for review by cleaning noisy history, improving PR descriptions, and adding reviewer guidance without changing code behavior. |
| [`deslop`](https://github.com/cursor/plugins/tree/c6a1d764ee9eb0308ee099e17c04e566c76128b9/cursor-team-kit/skills/deslop) | Remove AI-generated code slop and clean up code style |
| [`resolve-bot-review-threads`](../../skills/resolve-bot-review-threads/SKILL.md) | Clears bot/Copilot review threads on a PR — fixes the issues, marks threads resolved via GraphQL, and re-requests the bot until the PR is clean. |
| [`watch-ci`](../../skills/watch-ci/SKILL.md) | Watches a PR's CI checks to terminal state in the background and turns each transition into a notification, instead of a foreground polling loop. |
| [`debug-ci`](../../skills/debug-ci/SKILL.md) | Triages and root-causes a failing GitHub Actions CI run on a PR by separating real regressions from pre-existing noise and escalating log fetches... |

## Install

Run the following in your project with Node.js and Git available.
Choose the target agent and scope when prompted.

```sh
npx skills add https://github.com/cursor/plugins/tree/c6a1d764ee9eb0308ee099e17c04e566c76128b9/cursor-team-kit/skills \
  --skill make-pr-easy-to-review \
  --skill deslop
npx skills add sanketsudake/dotfiles \
  --skill resolve-bot-review-threads \
  --skill watch-ci \
  --skill debug-ci
```
<!-- suite-skills:end -->

[All suites](../README.md) · [Skill catalog](../../skills/README.md)
