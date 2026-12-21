# Dismiss Recipes

## Long-comment workaround

Comments longer than ~400-500 chars fail silently (state stays `open`; exit code may not surface the error).
Keep dismiss comments under 280 characters or pass JSON through standard input.

```bash
gh api -X PATCH repos/{owner}/{repo}/code-scanning/alerts/{number} \
  --input - -q '{state:.state,reason:.dismissed_reason}' <<'JSON'
{
  "state": "dismissed",
  "dismissed_reason": "won't fix",
  "dismissed_comment": "Justification under ~280 chars."
}
JSON
```
