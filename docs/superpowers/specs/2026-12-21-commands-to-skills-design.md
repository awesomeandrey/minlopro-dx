# Commands to Skills Migration — Design

## Intent / Why

Replace the four existing slash commands in `.claude/commands/` with equivalent
project skills in `.claude/skills/`. Skills support the same explicit `/name`
invocation commands offer, plus automatic discovery by description, and can
bundle supporting reference files — a better fit than commands for this
repo's repeatable, non-trivial internal automations (Salesforce metadata
audits, CRM Analytics schema generation, sample-data maintenance, org
deploys).

## Goals

- Port each command's full behavior into a `SKILL.md`, faithfully.
- Apply two fixes identified during review:
    - `audit-metadata-api-versions`: the command currently runs
      `./audit-api-versions.sh` assuming the script is in the cwd; the real
      script lives at `scripts/util/metadata/audit-api-versions.sh`. Fix the
      invocation to use the real path. Also trim the generic emoji-box
      success-criteria/output-format boilerplate, which doesn't match this
      repo's actual terse documentation style.
    - `generate-event-log-metadata-json`: extract the `fileFormat` JSON
      template and the column-typing rules (currently inline prose) into a
      `references/metadata-json-template.md` file alongside the skill, loaded
      on demand rather than always in context.
- Remove each superseded command file once its skill replaces it.

## Non-Goals

- No plugin wrapper. Plain project skills were chosen over a plugin (see
  Approaches) because all four are single-repo internal tooling, not
  something being distributed or reused across other projects today.
- No change to the underlying scripts/behaviors these commands invoke
  (`npm run src:push`, `scripts/util/event-monitoring/elf.sh`,
  `scripts/util/metadata/audit-api-versions.sh`, the sample-data refresh
  logic) — only the Claude-facing recipe layer changes.

## Constraints

- Each skill needs valid SKILL.md YAML frontmatter (`name`, `description`)
  so it is auto-discoverable, matching the format already used by this
  session's other project skills.
- `CLAUDE.md` already refers to `push-metadata-to-scratch-org` as a "skill"
  (line 33) — no doc update needed there; confirmed (via repo-wide grep)
  that none of the other three command names are referenced anywhere
  outside `.claude/commands/` itself.

## Approaches Considered

1. **Plugin bundling all four** — rejected: overkill for single-repo
   internal tooling with no current reuse case across other projects.
2. **Plain project skills, 1:1 with existing commands** — chosen. Simplest
   option; matches how the other project-level skills already present in
   this session are structured; can be promoted to a plugin later if these
   are ever reused elsewhere.
3. **One combined skill with four "modes"** — rejected: a vague combined
   description would under- or over-trigger auto-discovery, and it mixes
   four unrelated workflows (org deploy, CRMA schema gen, API-version audit,
   sample-data refresh) into one file.

## What's Left to the Builder

- Exact SKILL.md wording for each ported command — content is already fully
  specified by the existing command files plus the two fixes above.
- Verifying each SKILL.md's frontmatter is valid.
