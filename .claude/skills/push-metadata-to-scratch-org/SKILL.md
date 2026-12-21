---
name: push-metadata-to-scratch-org
description: Deploy local source changes to the connected Salesforce scratch org via npm run src:push, with automatic Prettier formatting.
---

# Push Metadata to Scratch Org

Deploy local source changes to the connected Salesforce scratch org.

## Steps

1. **Push** — Run `npm run src:push` to deploy the source to the default scratch org. This automatically formats changed files with Prettier first, via the `presrc:push` npm pre-hook (which runs `pretty-quick` directly) — no separate format step is needed.

Do not retry the push if the automatic formatting step fails.
