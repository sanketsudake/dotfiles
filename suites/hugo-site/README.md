# Agent-Maintained Hugo Site

Use this suite to take a Hugo post from draft to a verified local build.
Check out the site and match the Hugo version in its deployment configuration.
The module update workflow needs Go and a Hugo Modules project.

## Prepare a post

> Draft a post using this site's front matter and image conventions.
> Build it with the deployment settings and check the rendered links and images.

Review the preview before publishing.
Use Node.js and `npx` for SVG optimization.
For an analytics report, configure Application Default Credentials,
`GA4_PROPERTY_ID` and `GSC_SITE_URL` outside the repository.

<!-- suite-skills:begin -->
## Skills in this suite

| Skill | Purpose |
|-------|---------|
| [`write-hugo-blog-post`](../../skills/write-hugo-blog-post/SKILL.md) | Authors or edits a blog post in a Hugo site, any theme. |
| [`author-mermaid-diagram`](../../skills/author-mermaid-diagram/SKILL.md) | Fixes a mermaid diagram that renders too wide or unreadable in a narrow content column on a static-site page. |
| [`generate-og-images`](../../skills/generate-og-images/SKILL.md) | Generates branded 1200x630 social-share (OG/Twitter) card images for a site's pages, overlaying title, tags, and brand via Pillow onto an AI, image, or... |
| [`optimize-svg`](../../skills/optimize-svg/SKILL.md) | Runs svgo on an SVG asset and keeps the result only if it actually shrank. |
| [`add-llms-txt`](../../skills/add-llms-txt/SKILL.md) | Adds LLM-friendly outputs to a Hugo site: /llms.txt and /llms-full.txt indexes plus a per-page markdown twin at <url>/index.md, generated from content so... |
| [`verify-hugo-build`](../../skills/verify-hugo-build/SKILL.md) | Verifies a Hugo site builds the way the deploy host runs it, not just a local shortcut. |
| [`audit-static-site`](../../skills/audit-static-site/SKILL.md) | Crawls a built static-site output directory and flags SEO/UX issues — titles, meta descriptions, alt text, thin/orphan/duplicate pages — before publishing. |
| [`report-site-analytics`](../../skills/report-site-analytics/SKILL.md) | Pulls a GA4 + Google Search Console report (top pages, queries, CTR, near-miss positions) into a dated markdown/JSON summary for an SEO/reachability pass. |
| [`bump-hugo-versions`](../../skills/bump-hugo-versions/SKILL.md) | Bumps pinned Hugo, Go, and Hugo Module theme versions across go.mod and a deploy config together, so the three stay in sync. |

## Install

Run the following in your project with Node.js and Git available.
Choose the target agent and scope when prompted.

```sh
npx skills add sanketsudake/dotfiles \
  --skill write-hugo-blog-post \
  --skill author-mermaid-diagram \
  --skill generate-og-images \
  --skill optimize-svg \
  --skill add-llms-txt \
  --skill verify-hugo-build \
  --skill audit-static-site \
  --skill report-site-analytics \
  --skill bump-hugo-versions
```
<!-- suite-skills:end -->

[All suites](../README.md) · [Skill catalog](../../skills/README.md)
