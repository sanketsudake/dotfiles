# Second Brain

Use an Obsidian vault to turn saved articles and highlights into linked notes.
Open the agent in a new folder or a backed-up copy of your vault.
Ask it to onboard the vault and confirm the inbox and wiki paths.

## Try one article

1. Put a clipping in `raw/` and ask the agent to ingest it.
2. Ask a question about the article and request citations to the new notes.
3. Run a health check to find orphan pages or missing links.

For Readwise sync,
also install the [Readwise CLI skill](../../skills/README.md#knowledge-base).
You can use the clipping and query workflows without Readwise.

<!-- suite-skills:begin -->
## Skills in this suite

| Skill | Purpose |
|-------|---------|
| [`second-brain`](https://github.com/sanketsudake/second-brain/tree/7c503f4367c7ef08a0a74a70541672ccab0de86d/skills/second-brain) | Sets up a new Obsidian knowledge base using the LLM Wiki pattern, where the LLM acts as librarian over raw sources. |
| [`readwise-second-brain-sync`](https://github.com/sanketsudake/second-brain/tree/7c503f4367c7ef08a0a74a70541672ccab0de86d/skills/readwise-second-brain-sync) | Syncs Readwise highlights and Reader documents into the second-brain vault's raw/ folder in Obsidian-Web-Clipper format. |
| [`second-brain-ingest`](https://github.com/sanketsudake/second-brain/tree/7c503f4367c7ef08a0a74a70541672ccab0de86d/skills/second-brain-ingest) | Process raw source documents into wiki pages. |
| [`second-brain-query`](https://github.com/sanketsudake/second-brain/tree/7c503f4367c7ef08a0a74a70541672ccab0de86d/skills/second-brain-query) | Answers questions against the knowledge base wiki. |
| [`second-brain-review`](https://github.com/sanketsudake/second-brain/tree/7c503f4367c7ef08a0a74a70541672ccab0de86d/skills/second-brain-review) | Resurfaces knowledge from the second-brain wiki: a daily or periodic review of highlights, concepts, and stale pages, replacing Readwise's daily review. |
| [`second-brain-ideate`](https://github.com/sanketsudake/second-brain/tree/7c503f4367c7ef08a0a74a70541672ccab0de86d/skills/second-brain-ideate) | Mines the knowledge-base wiki for strong, defensible content ideas — blog posts, conference talks, internal sessions, threads. |
| [`second-brain-lint`](https://github.com/sanketsudake/second-brain/tree/7c503f4367c7ef08a0a74a70541672ccab0de86d/skills/second-brain-lint) | Health-checks the wiki for contradictions, orphan pages, stale claims, and missing cross-references. |

## Install

Run the following in your project with Node.js and Git available.
Choose the target agent and scope when prompted.

```sh
npx skills add https://github.com/sanketsudake/second-brain/tree/7c503f4367c7ef08a0a74a70541672ccab0de86d/skills \
  --skill second-brain \
  --skill readwise-second-brain-sync \
  --skill second-brain-ingest \
  --skill second-brain-query \
  --skill second-brain-review \
  --skill second-brain-ideate \
  --skill second-brain-lint
```
<!-- suite-skills:end -->

[All suites](../README.md) · [Skill catalog](../../skills/README.md)
