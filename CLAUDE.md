# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Minlopro DX is an educational Salesforce DX project — a playground/sandbox for learning Salesforce clouds (Sales, Service, Experience Sites, CRM Analytics), building and testing proof-of-concepts (POCs), and trying out managed/unmanaged package solutions. Built on a Free Developer Org.

## Project Structure

Metadata lives under `src/`, organized into semantic package directories declared in `sfdx-project.json` (deployed in the order listed there). Each package directory under `src/` should have its own `README.md` with a high-level overview of the metadata it contains — read it before working in that package, and add one if it's missing.

## Code Conventions

Conventions for Apex, LWC, and Aura are defined in `CODECONVENTIONS.md` — always follow them.

- Always prefer standard/base Lightning components (`lightning-*`) over custom-built ones; reach for a custom implementation only when the task's complexity genuinely requires it.
- When creating new metadata (Apex classes, LWCs, etc.), always set `apiVersion` to match `sourceApiVersion` in `sfdx-project.json` — don't copy a stale version from an older file being used as a reference/template.

## UI / Visual Design

- Follow SLDS (Salesforce Lightning Design System) v1 for all UI work.
- For component look and feel, reference the [SLDS Starter Kit for LWC](https://salesforce-ux.github.io/slds-starter-kit-lwc/#/app) — it shows styled UI representations of common SLDS elements.

## Documentation Style

When generating documentation content (READMEs, package `README.md` files, etc.), make it engaging by adding relevant emojis on headers and key terms — but don't bloat the text with them; use sparingly, not on every line.

## npm Scripts

Scripts are defined in `package.json`. Key ones:

- Deploying metadata to a scratch/target org: use the `push-metadata-to-scratch-org` skill (don't call `sf project deploy` manually). Prettier formatting of changed files runs automatically before the push via an npm pre-hook (`presrc:push`, running `pretty-quick` directly) — no separate manual format step.
- Other npm scripts (formatting, tests, manifests, code analysis) — see `package.json` directly for the full, current list.

The `scripts/` directory (`scripts/util/`, `scripts/deploy/`, `scripts/automations/`) contains the bash/CI scripts backing these npm scripts — treat it as the knowledge base for how a given script actually works.

## Claude Skills

Repeatable Claude workflows for this repo live as project skills in `.claude/skills/<name>/SKILL.md` — not as slash commands in `.claude/commands/` (that directory no longer exists; the commands that used to live there were migrated to skills). A skill is invocable explicitly via `/<name>` and is also auto-discovered when a task matches its description, so no need to remember exact names.

Current skills:

- `push-metadata-to-scratch-org` — deploy local source to the scratch org (wraps `npm run src:push`).
- `refresh-sample-data-dates` — shift stale past dates in `config/data/` sample files into the next half-year window.
- `generate-event-log-metadata-json` — generate/refresh a CRM Analytics Metadata JSON schema for an Event Log object.
- `audit-metadata-api-versions` — audit `src/` metadata for API version distribution and technical debt.

When adding a new repeatable recipe, prefer a new skill under `.claude/skills/` over a one-off command.

## Workflow

When a new feature request arrives, always suggest switching to plan mode and ask clarifying questions before implementing.

Never run `git commit` unless the user explicitly asks for a commit in that specific instance. This holds even when a plan, skill, or script you're following has commit steps baked in — pause and get explicit go-ahead before running them rather than executing them as written.

## Other Notes

- Git: `develop` is the main integration branch; feature branches target it via PR. PR validation gates formatting, Jest tests, shell linting, and a dry-run deploy.
- Claude in CI: `.github/workflows/claude.yml` is the only Claude automation — it responds to `@claude` mentions in PR/issue comments, review comments, or review bodies, grounding answers and review requests in CLAUDE.md/CODECONVENTIONS.md plus a Salesforce-specific checklist, and may push adjustments to the PR branch. There is no automatic-review workflow; Claude only acts when tagged. Authenticates with the `CLAUDE_CODE_OAUTH_TOKEN` repository secret and never touches a Salesforce org. Not a merge gate.
- Environment variables: `.env` supplies values substituted into metadata at deploy time via the `replacements` block in `sfdx-project.json` (e.g. `${SF_ADMIN_EMAIL}`, `${SF_INSTANCE_URL}`, `${SF_SITE_DOMAIN_NAME}`). `src:push` loads `.env` automatically via `dotenv-cli`.
