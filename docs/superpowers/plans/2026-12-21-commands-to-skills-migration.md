# Commands to Skills Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the four commands in `.claude/commands/` with equivalent project skills in `.claude/skills/`, applying two content fixes along the way.

**Architecture:** Each command becomes its own `.claude/skills/<name>/SKILL.md` with YAML frontmatter (`name`, `description`). One skill (`generate-event-log-metadata-json`) also gets a `references/metadata-json-template.md` for its JSON template and typing rules. Each task deletes the command file it supersedes.

**Tech Stack:** Markdown + YAML frontmatter only — no code, no test runner. "Tests" in this plan are manual checks (frontmatter parses, content fix is present, old file is gone).

**Spec:** `docs/superpowers/specs/2026-12-21-commands-to-skills-design.md`

## Global Constraints

- Every `SKILL.md` must have valid YAML frontmatter with `name` and `description` fields.
- Port each command's existing content faithfully — no behavior changes except the two fixes named in the spec (Goals section).
- Delete the superseded `.claude/commands/<name>.md` in the same task that creates its replacement skill.

## Review Focus

- `audit-metadata-api-versions`'s script invocation must use the real path (`scripts/util/metadata/audit-api-versions.sh`), not a bare `./audit-api-versions.sh` — a reasonable person following the skill would otherwise hit "command not found" since nothing `cd`s into `scripts/util/metadata/` first. Pinned in Task 4.
- `generate-event-log-metadata-json`'s `references/` file must stay byte-for-byte consistent with the original command's JSON key ordering rules (Text/Numeric/Date field key order) — a transcription slip here would silently produce invalid CRM Analytics schemas. Pinned in Task 3.
- None of the four skills should leave a dangling mention of the old `.claude/commands/<name>.md` path anywhere in the repo (confirmed via grep in the design doc that only `CLAUDE.md`'s `push-metadata-to-scratch-org` reference exists, and it already says "skill"). Pinned in Task 5.
- Frontmatter `name:` must exactly match the directory name (`.claude/skills/<name>/SKILL.md` → `name: <name>`), or auto-discovery/explicit `/name` invocation could mismatch. Pinned in each of Tasks 1–4.
- Each skill must remain self-contained (no cross-references to another of the four skills), since they represent four unrelated workflows. Pinned in Task 5.

---

## Task 1: `push-metadata-to-scratch-org` skill

**Files:**

- Create: `.claude/skills/push-metadata-to-scratch-org/SKILL.md`
- Delete: `.claude/commands/push-metadata-to-scratch-org.md`

**Interfaces:**

- Produces: a skill discoverable as `push-metadata-to-scratch-org`, invocable via `/push-metadata-to-scratch-org` or by auto-match on its description.

- [ ] **Step 1: Write `SKILL.md`**

Frontmatter:

```yaml
---
name: push-metadata-to-scratch-org
description: Deploy local source changes to the connected Salesforce scratch org via npm run src:push, with automatic Prettier formatting.
---
```

Body: port the existing command's content verbatim (the single `npm run src:push` step, the note about the `presrc:push` pre-hook, and the "do not retry if formatting fails" instruction).

- [ ] **Step 2: Validate frontmatter**

Run: `python3 -c "import yaml,sys; yaml.safe_load(open('.claude/skills/push-metadata-to-scratch-org/SKILL.md').read().split('---')[1])"`
Expected: no error (confirms the frontmatter block parses as valid YAML).

- [ ] **Step 3: Delete the superseded command**

Run: `rm .claude/commands/push-metadata-to-scratch-org.md`

- [ ] **Step 4: Commit**

```bash
git add .claude/skills/push-metadata-to-scratch-org/SKILL.md .claude/commands/push-metadata-to-scratch-org.md
git commit -m "$(cat <<'EOF'
Migrate push-metadata-to-scratch-org command to a skill

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>
EOF
)"
```

---

## Task 2: `refresh-sample-data-dates` skill

**Files:**

- Create: `.claude/skills/refresh-sample-data-dates/SKILL.md`
- Delete: `.claude/commands/refresh-sample-data-dates.md`

**Interfaces:**

- Produces: a skill discoverable as `refresh-sample-data-dates`, invocable via `/refresh-sample-data-dates` or by auto-match on its description.

- [ ] **Step 1: Write `SKILL.md`**

Frontmatter:

```yaml
---
name: refresh-sample-data-dates
description: Scan test/sample data files under config/data/ and shift past dates into the next half of the calendar year, with explicit user approval before writing.
---
```

Body: port the existing command's content verbatim — the H1/context, the H1/2 target-window rule, the 5 numbered steps (Discover/Audit/Propose mapping/Apply/Verify), and the Notes section (don't touch future dates, preserve day-of-month, skip `soql-queries/`/`sfdmu/`/`README.md`).

- [ ] **Step 2: Validate frontmatter**

Run: `python3 -c "import yaml,sys; yaml.safe_load(open('.claude/skills/refresh-sample-data-dates/SKILL.md').read().split('---')[1])"`
Expected: no error.

- [ ] **Step 3: Delete the superseded command**

Run: `rm .claude/commands/refresh-sample-data-dates.md`

- [ ] **Step 4: Commit**

```bash
git add .claude/skills/refresh-sample-data-dates/SKILL.md .claude/commands/refresh-sample-data-dates.md
git commit -m "$(cat <<'EOF'
Migrate refresh-sample-data-dates command to a skill

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>
EOF
)"
```

---

## Task 3: `generate-event-log-metadata-json` skill

**Files:**

- Create: `.claude/skills/generate-event-log-metadata-json/SKILL.md`
- Create: `.claude/skills/generate-event-log-metadata-json/references/metadata-json-template.md`
- Delete: `.claude/commands/generate-event-log-metadata-json.md`

**Interfaces:**

- Produces: a skill discoverable as `generate-event-log-metadata-json`; its SKILL.md points readers at `references/metadata-json-template.md` for the JSON template and field-typing key order instead of inlining them.

- [ ] **Step 1: Write `references/metadata-json-template.md`**

Move these two pieces out of the original command's step 4c verbatim:

- The `fileFormat`/`objects[0]` JSON skeleton (the code block with `charsetName`, `fieldsEnclosedBy`, etc.).
- The three per-type key-order lists (Text / Numeric / Date), exactly as specified: `type, name, description, fullyQualifiedName, label, isSystemField, isUniqueId, precision (255|4000), defaultValue (""), isMultiValue` for Text, and the analogous Numeric and Date lists.

- [ ] **Step 2: Write `SKILL.md`**

Frontmatter:

```yaml
---
name: generate-event-log-metadata-json
description: Generate or refresh a CRM Analytics Metadata JSON schema file for a Salesforce Event Log object, so its CSV columns load as typed fields instead of plain text.
---
```

Body: port the existing command's content verbatim (Why section, the directory-convention note, steps 1–6 — Collect inputs / Validate against the org / Fast path / Manual compose path / Write & validate / Report — and the closing Notes), except:

- In step 4c, replace the inline JSON skeleton and key-order lists with a pointer: "See `references/metadata-json-template.md` for the `fileFormat` skeleton and the exact per-type key order."
- Keep step 4b's type-inference heuristics (Date/Numeric/Text detection rules) inline — those are decision logic, not a template, and stay in the main body.

- [ ] **Step 3: Validate frontmatter and cross-check the reference file**

Run: `python3 -c "import yaml,sys; yaml.safe_load(open('.claude/skills/generate-event-log-metadata-json/SKILL.md').read().split('---')[1])"`
Expected: no error.

Run: `diff <(grep -A2 '"type"' .claude/skills/generate-event-log-metadata-json/references/metadata-json-template.md) <(grep -A2 '"type"' .claude/commands/generate-event-log-metadata-json.md)`
Expected: no meaningful diff in the key-order lines (confirms no transcription slip in the Text/Numeric/Date key order — see Review Focus).

- [ ] **Step 4: Delete the superseded command**

Run: `rm .claude/commands/generate-event-log-metadata-json.md`

- [ ] **Step 5: Commit**

```bash
git add .claude/skills/generate-event-log-metadata-json/ .claude/commands/generate-event-log-metadata-json.md
git commit -m "$(cat <<'EOF'
Migrate generate-event-log-metadata-json command to a skill with a bundled reference template

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>
EOF
)"
```

---

## Task 4: `audit-metadata-api-versions` skill

**Files:**

- Create: `.claude/skills/audit-metadata-api-versions/SKILL.md`
- Delete: `.claude/commands/audit-metadata-api-versions.md`

**Interfaces:**

- Produces: a skill discoverable as `audit-metadata-api-versions`, with a corrected script invocation and a trimmed, repo-appropriate output format.

- [ ] **Step 1: Write `SKILL.md`**

Frontmatter:

```yaml
---
name: audit-metadata-api-versions
description: Analyze all Salesforce metadata components under src/ to identify API version distribution and technical debt, via scripts/util/metadata/audit-api-versions.sh.
---
```

Body: port the existing command's content (environment validation, script requirements/data-aggregation/output-format description, risk categorization, recommendations, error handling), with these two fixes:

- Step 3 ("Execute the Script"): replace `chmod +x audit-api-versions.sh` / `./audit-api-versions.sh` with `chmod +x scripts/util/metadata/audit-api-versions.sh` / `./scripts/util/metadata/audit-api-versions.sh` (the real path — see Review Focus and the design doc's bug note).
- Drop the "Expected Output Format" box-drawing/emoji block and the "Step 6: Cleanup and Documentation" suggestions (offering to gitignore/commit the script, suggesting adding this to project docs) — keep the actual reporting content (pivot table, critical metrics, risk assessment, recommendations, technical debt score) as plain prose/tables instead of a decorative template, matching this repo's terser documentation style.

- [ ] **Step 2: Validate frontmatter**

Run: `python3 -c "import yaml,sys; yaml.safe_load(open('.claude/skills/audit-metadata-api-versions/SKILL.md').read().split('---')[1])"`
Expected: no error.

- [ ] **Step 3: Confirm the path fix is present**

Run: `grep -n "scripts/util/metadata/audit-api-versions.sh" .claude/skills/audit-metadata-api-versions/SKILL.md`
Expected: at least one match (confirms the bug from the design doc is actually fixed, not just noted).

- [ ] **Step 4: Delete the superseded command**

Run: `rm .claude/commands/audit-metadata-api-versions.md`

- [ ] **Step 5: Commit**

```bash
git add .claude/skills/audit-metadata-api-versions/SKILL.md .claude/commands/audit-metadata-api-versions.md
git commit -m "$(cat <<'EOF'
Migrate audit-metadata-api-versions command to a skill, fixing its script path

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>
EOF
)"
```

---

## Task 5: Final verification

**Files:** none (read-only verification across the repo)

- [ ] **Step 1: Confirm all four skills exist with valid frontmatter**

Run: `for d in push-metadata-to-scratch-org refresh-sample-data-dates generate-event-log-metadata-json audit-metadata-api-versions; do test -f ".claude/skills/$d/SKILL.md" && echo "OK: $d" || echo "MISSING: $d"; done`
Expected: four `OK:` lines.

- [ ] **Step 2: Confirm `.claude/commands/` no longer has the four migrated files**

Run: `ls .claude/commands/ 2>&1`
Expected: empty directory (or directory not found) — all four originals were deleted in Tasks 1–4.

- [ ] **Step 3: Re-check repo-wide for dangling references**

Run: `grep -rn "\.claude/commands/\(push-metadata-to-scratch-org\|audit-metadata-api-versions\|generate-event-log-metadata-json\|refresh-sample-data-dates\)" --include="*.md" --include="*.json" .`
Expected: no matches.

- [ ] **Step 4: If `.claude/commands/` is now empty, remove it**

Run: `rmdir .claude/commands 2>/dev/null; echo done`
(No error if it still has unrelated files — `rmdir` only succeeds on an empty directory.)

- [ ] **Step 5: Commit if Step 4 changed anything**

```bash
git add -A .claude/commands
git commit -m "$(cat <<'EOF'
Remove now-empty .claude/commands directory

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>
EOF
)"
```

Skip this step if `git status` shows nothing staged.
